"""Convierte un edificio sacado del generador de Veloren (tools/graba_sitios) en un mapa recorrible.
Uso: mapa_sitio.py castillo /tmp/sit/vampiro.npz -> modelos/mapa_castillo.bin (rejilla) y modelos/mapa_castillo_X_Y{b,s}.bin (mallas)"""
import numpy as np,sys,struct,zlib,os
from scipy import ndimage as nd
U=.6; TR=40            # metros por bloque y bloques por trozo (24 m)
BAJO=4; ALTO=24        # lo de abajo se ve siempre; lo de arriba, solo si no tapa
nom,f=sys.argv[1:3]; d=np.load(f); V,C,o=d['V'].astype(bool),d['C'],d['o']; rng=np.random.default_rng(7)
k=-o[2]; V=V[:,:,k:k+ALTO+2]; C=C[:,:,k:k+ALTO+2].copy()     # z=0 es el suelo
M=9; V=np.pad(V,((M,M),(M,M),(0,0))); C=np.pad(C,((M,M),(M,M),(0,0),(0,0))); X,Y,Z=V.shape
cx,cy=-o[0]+M,-o[1]+M          # el centro del sitio
PROPIO='G' in d; LIQ=np.pad(d['L'],M,mode='edge') if PROPIO else np.zeros((X,Y),np.uint8)      # mapas de compone.py: traen suelo y líquidos
def hueco(x0,x1,y0,y1,z1=9): V[cx+x0:cx+x1,cy+y0:cy+y1,1:z1]=False
if nom=='castillo':
    # salón: puertas anchas en los cuatro lados; por dentro, suelo de losas
    hueco(-32,32,-17,17,ALTO+2)
    for s in (-1,1):
        hueco(-6,7,*( (17,24) if s>0 else (-24,-16) )); hueco(*((23,32) if s>0 else (-60,-22)),-6,7)
        hueco(-6,7,*((36,42) if s>0 else (-46,-38))); hueco(-6,7,*((62,72) if s>0 else (-73,-64)))
        hueco(-13,14,*((44,64) if s>0 else (-67,-45)))
S=V[:,:,0].copy(); mur=V[:,:,1:4].any(2)
# cerca exterior con almenas
b=3; ani=np.zeros((X,Y),bool); ani[1:-1,1:-1]=True; ani[1+b:-1-b,1+b:-1-b]=False
xs,ys=np.where(ani); 
for z in range(1,8):
    q=ani if z<7 else ani&((np.add.outer(np.arange(X),np.arange(Y))//3)%2==0)
    V[q,z]=True; n=q.sum(); C[q,z]=np.clip(np.array(d['cerca'] if PROPIO else dict(castillo=[84,76,88],templo=[104,112,108])[nom])+rng.integers(-9,10,(n,1)),0,255)
mur|=ani
ADO=[]          # adornos: [modelo, x, y en bloques, giro, escala, radio en bloques (0 = se pisa)]
def pon(m,x,y,g=0.,e=1.,r=1.):
    ix,iy=int(cx+x),int(cy+y); k=int(np.ceil(r)); z=(slice(max(0,ix-k),ix+k+1),slice(max(0,iy-k),iy+k+1))
    if not(5<ix<X-6 and 5<iy<Y-6) or mur[z].any() or (r and any(np.hypot(a[1]-x,a[2]-y)<a[5]+r+1.5 for a in ADO)): return False
    ADO.append([m,x,y,g,e,r]); return True
PIE=np.zeros((X,Y),bool)
exec(open(__file__.replace('.py',f'_{nom}.py')).read())
qx,qy=np.meshgrid(np.arange(X)-cx+.5,np.arange(Y)-cy+.5,indexing='ij')
for a in ADO:
    if a[5]: PIE|=np.hypot(qx-a[1],qy-a[2])<a[5]
# celdas que se pisan: unidas al centro
li=~mur&~PIE; li[0]=li[-1]=False; li[:,0]=li[:,-1]=False
lab,_=nd.label(li); li=lab==lab[cx,cy]
print('mapa',X*U,Y*U,'m; pisable %.0f %%'%(100*li.mean()))
# suelo: losas del edificio, caminos y tierra muerta
g=nd.gaussian_filter(rng.random((X,Y)),3); g=(g-g.min())/(g.max()-g.min()); g2=nd.gaussian_filter(rng.random((X,Y)),1.2); g2=(g2-g2.min())/(g2.max()-g2.min())
xx,yy=np.meshgrid(np.arange(X)-cx,np.arange(Y)-cy,indexing='ij'); r=np.hypot(xx,yy); an=np.arctan2(yy,xx)
cam=(abs(r-72-6*np.sin(an*3))<5)|(abs(xx)<5)|(abs(yy)<5)
G=np.where((g>.5)[...,None],[58,62,52],[50,46,50]).astype(float); G=np.where((g2>.66)[...,None],[66,58,50],G)
G=np.where((cam&(g2>.3))[...,None],[96,90,98],G); piso=C[:,:,0].astype(float); piso=(piso*.55+piso.mean(2,keepdims=True)*.45)*.82; G=np.where((S&~mur)[...,None],piso,G)
if nom=='castillo':
    sal=(abs(xx)<32)&(abs(yy)<17); G[sal]=np.where(((xx//3+yy//3)%2==0)[sal][:,None],[92,84,96],[70,62,76])
    al=(abs(yy)<3)&(xx>-60)&(xx<26); G[al]=[118,26,34]; G[(abs(abs(yy)-2.5)<.6)&(xx>-60)&(xx<26)]=[150,112,46]
if nom=='templo':
    # hierba, avenidas de grava con borde de barro y losas de colores en cada sala
    G=np.where((g>.5)[...,None],[88,108,62],[104,112,66]).astype(float); G=np.where((g2>.7)[...,None],[126,110,72],G)
    dx=np.minimum(abs(abs(xx)-43),abs(abs(yy)-43)); cam=((dx<5)|(abs(xx)<5)|(abs(yy)<5)); bor=(dx>=5)&(dx<6)
    G[bor&~cam]=[150,84,52]; G[cam]=np.where((g2>.55)[...,None],[168,158,134],[154,144,122])[cam]
    qi,qj=np.round(xx/86).astype(int),np.round(yy/86).astype(int); u,w=xx-qi*86,yy-qj*86; m_=np.maximum(abs(u),abs(w)); den=S&~mur&(m_<=27)
    los=((u//3+w//3)%2==0)[...,None]; G=np.where(den[...,None],np.where(los,[150,128,98],[128,104,80]),G)
    ani_=den&((m_==22)|(m_==12)|((abs(u)==abs(w))&(m_<12))); G[ani_]=[168,86,50]; G[den&(m_==17)]=[70,128,112]
    c0=(qi==0)&(qj==0)&den; ro=np.hypot(xx,yy); G[c0&(ro<13)]=[176,150,104]; G[c0&(abs(ro-13)<.8)]=[168,86,50]; G[c0&(abs(ro-7)<.8)]=[70,128,112]
if PROPIO: G=np.pad(d['G'],((M,M),(M,M),(0,0)),mode='edge').astype(float); LIQ[mur|(np.minimum(np.minimum.outer(np.arange(X),np.arange(Y)[::-1]),np.minimum.outer(np.arange(X)[::-1],np.arange(Y)))<b+2)&(LIQ==0)]=0; G[LIQ==1]=G[LIQ==1]*.3+np.array([30,70,84])*.7; G[LIQ==2]=(60,20,12)
G=np.clip(G*(1+(rng.random((X,Y,1))-.5)*.16),0,255)
al=np.where(cam|S,0,-.12*np.floor(g*2.2))          # el camino, liso; la tierra, irregular
if nom=='templo' or PROPIO: al[:]=0
if PROPIO: al[(LIQ>0)&~mur]=-.66
MALLAS={}
def mal(P,N,Co,fi):
    if len(P)==0: return 0
    n=len(P); P=P.reshape(-1,3); Co=np.round(np.clip(Co,0,255)/10)*10; N=np.repeat(N,6,0); L=np.concatenate([(np.repeat(Co,6,0)/255)**2.2*1.2+.012,np.zeros((n*6,1))],1); T=np.tile([.5,0,0,.5],(n*6,1))
    b=b''.join(np.round(np.asarray(k,'<f4'),4).astype('<f4').tobytes() for k in (P,N,L,T[:,:2],T[:,2:])); MALLAS[fi.split(f'mapa_{nom}_')[1][:-4]]=struct.pack('<II',n*6,len(b))+zlib.compress(b,9); return n
D=[((1,0,0),(0,1,0),(0,0,1)),((-1,0,0),(0,0,1),(0,1,0)),((0,1,0),(0,0,1),(1,0,0)),((0,-1,0),(1,0,0),(0,0,1)),((0,0,1),(1,0,0),(0,1,0))]
def caras(B,z0,ox,oy,tapa=None):
    """caras vistas de un bloque de vóxeles (sin las de abajo)"""
    P=[];N=[];K=[]
    W=np.pad(V,1)
    for n,e1,e2 in D:
        s=B&~W[1+n[0]:1+n[0]+X,1+n[1]:1+n[1]+Y,1+n[2]:1+n[2]+Z]
        if tapa is not None and n==(0,0,1): s=s|(B&tapa)
        x,y,z=np.where(s); 
        if len(x)==0: continue
        a=np.stack([x,y,z],1).astype(float)+np.maximum(n,0); e1=np.array(e1,float); e2=np.array(e2,float)
        q=[a,a+e1,a+e1+e2,a+e2]
        if np.dot(np.cross(e1,e2),n)>0: q=q[::-1]
        T=np.stack([q[i] for i in (0,1,2,0,2,3)],1); T=(T-[cx,cy,1])*U; T=np.stack([T[...,0],T[...,2],-T[...,1]],-1)
        P.append(T); N.append(np.tile([n[0],n[2],-n[1]],(len(x),1)).astype(float)); K.append(C[x,y,z]*(1.0 if n[2] else .9 if n[1]<0 else .72)*(1 if tapa is None or n[2]==0 else .55 if False else 1))
    return (np.concatenate(P),np.concatenate(N),np.concatenate(K)) if P else (np.zeros((0,6,3)),)*3
# edificios: cada uno con su caja, para saber cuándo quitarle lo de arriba
lab,ne=nd.label(nd.binary_dilation(mur&~ani,iterations=9)); cajas=nd.find_objects(lab); ed=[]
for i,(a,b_) in enumerate(cajas): q=(lab[a,b_]==i+1)&mur[a,b_]; ix,iy=np.where(q); ed.append([a.start+ix.min(),a.start+ix.max()+1,b_.start+iy.min(),b_.start+iy.max()+1])
tot=0; os.makedirs('modelos',exist_ok=True)
import glob
for q in glob.glob(f'modelos/mapa_{nom}*'): os.remove(q)
zz=np.arange(Z)[None,None,:]
bajo=V&(zz>=1)&(zz<=BAJO)|(ani[...,None]&V&(zz>=1)); tp=np.zeros_like(V); tp[:,:,BAJO]=True; tp[ani]=False
nt=[(X+TR-1)//TR,(Y+TR-1)//TR]
PB,NB,CB=caras(bajo,1,0,0,tp)
# el suelo, como losetas con su altura
PL=[];NL=[];CL=[]; al=np.where(mur&~ani|ani,0,al); G=np.where(mur[...,None],C[:,:,1],G)       # el zócalo del muro baja hasta la tierra
for n,(a,b_) in (((1,0),((1,0),(1,1))),((-1,0),((0,1),(0,0))),((0,1),((1,1),(0,1))),((0,-1),((0,0),(1,0)))):
    v=np.roll(al,(-n[0],-n[1]),(0,1)); i,j=np.where(al>v+.01); t=1+al[i,j]/U; w=1+v[i,j]/U
    q=[np.stack([i+a[0],j+a[1],w],1),np.stack([i+b_[0],j+b_[1],w],1),np.stack([i+b_[0],j+b_[1],t],1),np.stack([i+a[0],j+a[1],t],1)]
    T=np.stack([q[k] for k in (2,1,0,3,2,0)],1).astype(float); T=(T-[cx,cy,1])*U; PL.append(np.stack([T[...,0],T[...,2],-T[...,1]],-1)); NL.append(np.tile([n[0],0.,-n[1]],(len(i),1))); CL.append(G[i,j]*.7)
x,y=np.where(~mur|True); keep=~(mur&~ani)[x,y]; x,y=x[keep],y[keep]; h=al[x,y]; q=[np.stack([x+i,y+j,1+h/U],1) for i,j in ((0,0),(1,0),(1,1),(0,1))]
T=np.stack([q[i] for i in (3,2,1,3,1,0)],1).astype(float); T=(T-[cx,cy,1])*U; T=np.stack([T[...,0],T[...,2],-T[...,1]],-1)
PB=np.concatenate([PB,T]+PL); NB=np.concatenate([NB,np.tile([0.,1,0],(len(x),1))]+NL); CB=np.concatenate([CB,G[x,y]]+CL)
tx=((PB[:,:,0].mean(1)/U+cx)//TR).astype(int); ty=((-PB[:,:,2].mean(1)/U+cy)//TR).astype(int); lis=[]
for i in range(nt[0]):
    for j in range(nt[1]):
        s=(tx==i)&(ty==j); n=mal(PB[s],NB[s],CB[s],f'modelos/mapa_{nom}_{i}_{j}.bin'); tot+=n; lis.append(n)
dl=np.where(LIQ>0,0,nd.distance_transform_edt(LIQ==0))*U
if LIQ.any():
    sup=(dl<=4.2)&~mur; i,j=np.where(sup); ori=np.clip(1-nd.distance_transform_edt(LIQ>0)/3.5,0,1); ori[LIQ==0]=1; n=len(i)
    for k in range((n+7999)//8000):
        a_,b2=i[k*8000:(k+1)*8000],j[k*8000:(k+1)*8000]; q=[np.stack([a_+u_,b2+v_,np.ones(len(a_))],1) for u_,v_ in ((0,0),(1,0),(1,1),(0,1))]
        T=np.stack([q[t] for t in (3,2,1,3,1,0)],1).astype(float); T=(T-[cx,cy,1])*U; T=np.stack([T[...,0],T[...,2],-T[...,1]],-1); mal(T,np.tile([0.,1,0],(len(a_),1)),np.repeat(ori[a_,b2][:,None]*200,3,1),f'modelos/mapa_{nom}_liq{k}.bin')
arr=V&(zz>BAJO)&(zz<ALTO); arr[ani]=False
# por losetas de 14 bloques: muros (se ven si quedan detrás de ti) y techos (además, si no estás en esa sala)
techo=arr.any(2)&~mur; sala,ns=nd.label(techo); print('salas',ns); ns=min(ns,250); sala[sala>ns]=0
KL=14; par=[]; na=0; VP=[]
def guarda(P,N,K,tipo,sa):
    global na
    if len(P)==0: return
    xx_=P[:,:,0].mean(1); zz_=P[:,:,2].mean(1); q=np.floor(xx_/(KL*U)).astype(int)*1000+np.floor(zz_/(KL*U)).astype(int)
    for k in np.unique(q):
        m=q==k; e=P[m]; r=[e[:,:,0].min(),e[:,:,2].min(),e[:,:,0].max(),e[:,:,2].max()]
        i=len(par); par.append((tipo,sa,*r)); na+=mal(e,N[m],K[m],f'modelos/mapa_{nom}_a{i}.bin')
if nom=='templo' or PROPIO and nom!='capilla': ns=0; sala[:]=0
P,N,K=caras(arr if nom=='templo' or PROPIO and nom!='capilla' else arr&mur[...,None],1,0,0); guarda(P,N,K,0,0)
for i in range(1,ns+1): guarda(*caras(arr&(sala==i)[...,None],1,0,0),1,i)
print('caras abajo',tot,'máx trozo',max(lis),'arriba',na,'partes',len(par))
sala_=np.where(nd.binary_erosion(techo|mur,iterations=1),sala,0).astype(np.uint8); sala_=np.where(sala>0,sala,0).astype(np.uint8)
b=struct.pack('<8i',X,Y,cx,cy,TR,nt[0],nt[1],len(ed))+b''.join(struct.pack('<4i',*map(int,e)) for e in ed)
dm=np.where(li,np.clip(nd.distance_transform_edt(li)*U*20,1,255),0).astype(np.uint8)       # 1 = 5 cm; 0 = macizo
X2,Y2=X//2,Y//2; li2=li&(LIQ!=2); gr=li2[:X2*2,:Y2*2].reshape(X2,2,Y2,2).all((1,3)).astype(np.uint8)          # celdas de 1,2 m
b+=struct.pack('<2i',X2,Y2)+dm.T.tobytes()+gr.T.tobytes()+sala_.T.tobytes()+struct.pack('<i',len(par))+b''.join(struct.pack('<2i4f',*q) for q in par)
mo=sorted({a[0] for a in ADO}); tx_=__import__('json').dumps({'m':mo,'a':[[mo.index(a[0]),round(a[1]*U,2),round(-a[2]*U,2),round(a[3],2),round(a[4],2)] for a in ADO]}).encode(); b+=struct.pack('<i',len(tx_))+tx_
if PROPIO: b+=np.where(li2,np.clip(nd.distance_transform_edt(li2)*U*20,1,255),0).astype(np.uint8).T.tobytes()+LIQ.T.tobytes()+np.clip(dl*20,0,255).astype(np.uint8).T.tobytes()
open(f'modelos/mapa_{nom}.bin','wb').write(struct.pack('<I',len(b))+zlib.compress(b,9))
ix={}; o_=0
for k,v in MALLAS.items(): ix[k]=[o_,len(v)]; o_+=len(v)
j=__import__('json').dumps(ix).encode(); open(f'modelos/mapa_{nom}_m.bin','wb').write(struct.pack('<I',len(j))+j+b''.join(MALLAS.values()))      # todas las mallas en un archivo, con su índice
import subprocess; print(subprocess.run(f'du -ch modelos/mapa_{nom}* | tail -1',shell=True,capture_output=True,text=True).stdout)
