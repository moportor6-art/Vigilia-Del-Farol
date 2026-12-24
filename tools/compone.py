"""Compone los mapas grandes a partir de las plantas del generador de Veloren (GPL 3.0) o de cero. Uso: compone.py guarida|capilla|brasa|nido -> /tmp/sit/NOMBRE.npz
Cada mapa: bloques V/C (z=0 es el suelo), color del suelo G, líquidos L (1 agua, 2 lava) y color de la cerca."""
import numpy as np,sys
from scipy import ndimage as nd
nom=sys.argv[1]; rng=np.random.default_rng(dict(guarida=5,capilla=6,brasa=7,nido=8)[nom]); H0=22
def lienzo(n):
    global N,X,Y,V,C,G,L,R,A
    N=2*n+1; e=np.arange(N)-n; X,Y=np.meshgrid(e,e,indexing='ij'); V=np.zeros((N,N,H0+4),bool); C=np.zeros((N,N,H0+4,3),np.uint8); G=np.zeros((N,N,3)); L=np.zeros((N,N),np.uint8); R=np.hypot(X,Y); A=np.arctan2(Y,X)
def ruido(s,k=1): 
    g=nd.gaussian_filter(rng.random((N,N)),s); return (g-g.min())/(g.max()-g.min())
def muro(m,h,col,franja=None,corona=None,var=.12,z0=1):
    """levanta un muro de alto h (número o rejilla) con franja (z, color) y corona de color"""
    h=np.broadcast_to(np.asarray(h),(N,N)); 
    for z in range(z0,H0+2):
        q=m&(z<=h); n=int(q.sum())
        if not n: break
        V[q,z]=True; c=np.array(col,float)*rng.uniform(1-var,1+var,(n,1))
        if franja and z in franja[0]: c=np.array(franja[1],float)*rng.uniform(.9,1.08,(n,1))
        if corona is not None: t=(h[q]==z); c[t]=np.array(corona,float)*rng.uniform(.85,1.1,(int(t.sum()),1))
        C[q,z]=np.clip(c,0,255)
def quita(m): V[m,1:]=False
def bloque(x,y,r,h,col,**k): muro((abs(X-x)<=r)&(abs(Y-y)<=r),h,col,**k)
def losa(m,a,b,p=3): G[m]=np.where((((X//p+Y//p)%2)==0)[m][:,None],a,b)
def poligono(x,y,r,n,g=0.,rr=None):       # estrella o polígono en el suelo: líneas entre vértices
    v=[(x+r*np.cos(g+2*np.pi*i/n),y+r*np.sin(g+2*np.pi*i/n)) for i in range(n)]; m=np.zeros((N,N),bool)
    for i in range(n):
        a=np.array(v[i]); b=np.array(v[(i+(rr or 1))%n]); d=b-a; t=np.clip(((X-a[0])*d[0]+(Y-a[1])*d[1])/(d@d),0,1); m|=np.hypot(X-a[0]-t*d[0],Y-a[1]-t*d[1])<.75
    return m
if nom=='guarida':
    lienzo(130); d=np.load('/tmp/sit/culto_v.npz'); W=d['V'].any(-1); lo=d['lo']; pil=W[:,:,-140-lo[2]]; are=W[:,:,-168-lo[2]]
    def cuad(m,qx,qy):          # el cuadrante de esa planta, llevado a la rejilla
        o=np.zeros((N,N),bool); x=np.arange(236)+lo[0]; o[(x[0]+130):(x[-1]+131),(x[0]+130):(x[-1]+131)]=m; return o&(np.sign(X+.5)==qx)&(np.sign(Y+.5)==qy)
    m=cuad(are,-1,1)|cuad(are,1,-1)|cuad(pil,1,1)|cuad(pil,-1,-1)
    ha=ruido(4); alt=(7+np.round(ha*5)).astype(int)
    m&=~((abs(X)<12)|(abs(Y)<12)); m&=R>34+4*np.sin(A*5)                            # avenidas en cruz y la sima del centro
    for s in (-1,1):
        m&=~((abs(Y-s*63)<6)&(abs(abs(X)-63)<56)&(abs(X)>10)); m&=~((abs(X-s*63)<6)&(abs(abs(Y)-63)<56)&(abs(Y)>10)); m&=~((abs(X-s*63)<6)&(abs(Y)>60)); m&=~((abs(Y-s*63)<6)&(abs(X)>60))
    m=nd.binary_opening(m,iterations=1)
    muro(m,alt,(98,86,112),franja=((3,),(112,52,150)),corona=(80,70,94))
    g=ruido(2); G[:]=np.where((g>.55)[...,None],(88,80,100),(76,70,88)); losa((abs(X)<12)|(abs(Y)<12),(108,98,120),(94,86,106))
    al=(abs(X)<3)|(abs(Y)<3); G[al]=(86,26,40); G[((abs(abs(X)-3)<1)|(abs(abs(Y)-3)<1))&(np.minimum(abs(X),abs(Y))<4)]=(150,104,52)
    G[R<30]=(78,68,92); 
    for r_ in (29,18): G[abs(R-r_)<.8]=(150,70,205)
    G[poligono(0,0,28,5,np.pi/2,2)]=(150,70,205)
    for x,y in ((-63,63),(63,-63)):
        q=np.hypot(X-x,Y-y); losa(q<33,(100,90,114),(86,76,100)); G[abs(q-28)<.8]=(120,54,165); G[abs(q-11)<.8]=(150,70,205); G[poligono(x,y,27,7,0,3)]=(120,54,165)
    for x,y in ((63,63),(-63,-63)): losa((abs(X-x)<38)&(abs(Y-y)<38),(96,88,108),(80,74,94),5)
    CE=(66,58,76)
elif nom=='capilla':
    lienzo(128); BL=(222,226,230); AZ=(52,104,190); OR=(224,186,74)
    g=ruido(3); G[:]=np.where((g>.5)[...,None],(206,196,164),(190,182,152))
    pat=(R<44)|((abs(X)<9)|(abs(Y)<9)); losa(pat,(214,220,224),(176,196,212))
    # estanque en anillo alrededor de la rotonda, con cuatro puentes, y canales
    ani=(R>48)&(R<62); L[ani]=1; can=((abs(abs(X)-98)<5)|(abs(abs(Y)-98)<5))&(np.maximum(abs(X),abs(Y))<104); L[can]=1
    lag=ruido(7); L[(lag>.72)&(R>66)]=1
    pu=(abs(X)<9)|(abs(Y)<9)|(abs(abs(X)-abs(Y))<5)&(R<66); L[pu]=0; G[pu&ani]=(170,190,206)
    TO=[(sx*76,sy*76,17) for sx in (-1,1) for sy in (-1,1)]; CA=[(0,82,13),(0,-82,13),(82,0,13),(-82,0,13)]
    for x,y,r in TO+CA: q=np.hypot(X-x,Y-y); L[q<r+6]=0; losa(q<r+5,(214,220,224),(150,184,214))
    def rotonda(x,y,r,h,pt,cup=True):
        q=np.hypot(X-x,Y-y); m=(q<=r)&(q>r-2.2); an=np.degrees(np.arctan2(Y-y,X-x))%360
        for a in pt: m&=~((abs((an-a+180)%360-180)<np.degrees(5.2/r)))
        muro(m,h,BL,franja=((2,3),AZ),corona=OR)
        din=(q<=r)&(q>r-2.2)&~m; 
        for z in (h-1,h): V[din,z]=True; C[din,z]=OR if z==h else BL
        if cup:                               # cúpula azul en gajos con nervios de oro; el remate, dorado
            for z in range(h+1,H0-1):
                k=z-h; rr=np.sqrt(max(0,(r-1)**2-(k*(r/(H0-3-h)))**2)); c=(q<=rr)&(q>rr-2.6); V[c,z]=True; ne=(abs(((an+22.5)%45)-22.5)<4); C[c&~ne,z]=np.array(AZ)*(.8+.02*k); C[c&ne,z]=OR
            V[q<1.6,H0-3:H0+1]=True; C[q<1.6,H0-3:H0+1]=OR
    for i,(x,y,r) in enumerate(TO): a=np.degrees(np.arctan2(-y,-x)); rotonda(x,y,r,9,(a,a+90,a+180,a+270))
    for x,y,r in CA: a=np.degrees(np.arctan2(-y,-x)); rotonda(x,y,r,8,(a,a+180))
    # la rotonda grande, a cielo abierto: columnas dobles y arquitrabe
    for i in range(24):
        a=2*np.pi*(i+.5)/24; 
        if min(abs(((np.degrees(a)+45)%90)-45),99)<13: continue
        for r_,h in ((40,11),(32,8)): bloque(round(r_*np.cos(a)),round(r_*np.sin(a)),1,h,BL,franja=((1,h-1),AZ),corona=OR)
    for r_,h in ((40,12),): 
        q=(abs(R-r_)<1.2)&(np.abs(((np.degrees(A)+45)%90)-45)>13); V[q,h]=True; C[q,h]=BL; V[q,h+1]=True; C[q,h+1]=OR
    for r_ in (26,14): G[abs(R-r_)<.9]=(52,104,190)
    G[poligono(0,0,25,8,0,3)]=(224,186,74)
    CE=(176,190,200)
elif nom=='brasa':
    lienzo(132); g=ruido(3); L[:]=2
    isl=R<30; cen=[(0,0,30)]
    for i in range(6): a=2*np.pi*i/6+.3; cen.append((68*np.cos(a),68*np.sin(a),21+rng.integers(0,5)))
    for i in range(9): a=2*np.pi*i/9; cen.append((112*np.cos(a),112*np.sin(a),17+rng.integers(0,6)))
    on=ruido(5)-.5
    for x,y,r in cen: isl|=np.hypot(X-x,Y-y)<r+on*14
    def pte(a,b,w=5.6):
        a=np.array(a[:2]);b=np.array(b[:2]); d=b-a; t=np.clip(((X-a[0])*d[0]+(Y-a[1])*d[1])/(d@d),0,1); return np.hypot(X-a[0]-t*d[0],Y-a[1]-t*d[1])<w
    P=np.zeros((N,N),bool)
    for i in range(6): P|=pte(cen[0],cen[1+i])|pte(cen[1+i],cen[1+(i+1)%6])
    for i in range(9):
        j=min(range(1,7),key=lambda k:np.hypot(cen[k][0]-cen[7+i][0],cen[k][1]-cen[7+i][1])); P|=pte(cen[7+i],cen[j])|pte(cen[7+i],cen[7+(i+1)%9],4.8)
    L[isl|P]=0; g2=ruido(1.2)
    G[:]=np.where((g>.5)[...,None],(70,58,56),(58,48,48)); G=np.where((g2>.7)[...,None],(92,62,48),G); losa(P&~isl,(104,92,88),(88,76,74),2)
    G[(nd.distance_transform_edt(L==0)<2.5)&(L==0)]=(120,58,34)                    # orilla recocida
    q=isl&~P&(nd.distance_transform_edt(L==0)>2)&(ruido(2.2)>.70)&(R>16); q=nd.binary_opening(q,iterations=1)
    muro(q,2+np.round(ruido(3)*8).astype(int),(64,54,56),corona=(110,60,40))
    for i in range(12): a=2*np.pi*i/12+.13; bloque(round(24*np.cos(a)),round(24*np.sin(a)),1,rng.integers(4,10),(50,44,48),franja=((2,),(255,120,40)),corona=(200,84,30))
    for r_ in (14,8): G[abs(R-r_)<.9]=(230,104,36)
    G[poligono(0,0,13,6,0,2)]=(230,104,36); CE=(60,50,52)
elif nom=='nido':
    lienzo(128); m=np.zeros((N,N),bool); cen=[(0,0,22)]
    for i in range(5): a=2*np.pi*i/5+.5; cen.append((58*np.cos(a),58*np.sin(a),18))
    for i in range(8): a=2*np.pi*i/8+.1; cen.append((103*np.cos(a),103*np.sin(a),15+rng.integers(0,4)))
    on=ruido(5)-.5
    for x,y,r in cen: m|=np.hypot(X-x,Y-y)<r+on*16
    wx,wy=(ruido(9)-.5)*44,(ruido(9)-.5)*44
    def tun(a,b,w=6.5):
        a=np.array(a[:2]);b=np.array(b[:2]); d=b-a; x,y=X+wx*.6,Y+wy*.6; t=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1])/(d@d),0,1); return np.hypot(x-a[0]-t*d[0],y-a[1]-t*d[1])<w
    for i in range(5): m|=tun(cen[0],cen[1+i])|tun(cen[1+i],cen[1+(i+1)%5])
    for i in range(8):
        j=min(range(1,6),key=lambda k:np.hypot(cen[k][0]-cen[6+i][0],cen[k][1]-cen[6+i][1])); m|=tun(cen[6+i],cen[j])|tun(cen[6+i],cen[6+(i+1)%8])
    m=nd.binary_closing(nd.binary_opening(m,iterations=2),iterations=2); roca=~m; di=nd.distance_transform_edt(roca)
    alt=np.clip(4+np.round(ruido(3)*5+np.minimum(di,6)*.5),4,12).astype(int); muro(roca,alt,(72,64,78),corona=(88,80,92))
    te=ruido(2.5)>.62; q=roca&te&(di<7); C[q,1:14]=np.where(V[q,1:14,None],np.clip(C[q,1:14]*.35+150,0,255),C[q,1:14]).astype(np.uint8)       # telas pegadas a la roca
    g=ruido(3); G[:]=np.where((g>.5)[...,None],(78,70,66),(66,60,60)); G=np.where((ruido(1.2)>.72)[...,None],(94,82,72),G)
    for x,y,r in cen:                                                                    # una telaraña en el suelo de cada sala
        q=np.hypot(X-x,Y-y); an=np.arctan2(Y-y,X-x); w=(q<r-1)&((abs(np.sin(an*5))*q<.8)|(abs((q*(1+.06*np.cos(an*10)))%5-2.5)<.45)); G[w&m]=(196,196,204)
    CE=(66,58,70)
np.savez_compressed(f'/tmp/sit/{nom}.npz',V=V,C=C,o=np.array([-(N//2),-(N//2),0]),G=np.clip(G,0,255).astype(np.uint8),L=L,cerca=np.array(CE)); print(nom,V.shape,'muro %.0f %%'%(100*V[:,:,1:4].any(2).mean()),'líquido %.0f %%'%(100*(L>0).mean()))
from PIL import Image
im=G.copy(); im[L==1]=(60,130,170); im[L==2]=(240,90,20); w=V[:,:,1:4].any(2); im[w]=0; top=(V*np.arange(H0+4)).max(2); ix=np.indices((N,N)); im[w]=C[ix[0],ix[1],np.minimum(top,H0+3)][w]; Image.fromarray(np.clip(im,0,255).astype(np.uint8).transpose(1,0,2)[::-1]).resize((780,780),0).save(f'/tmp/pl_{nom}.png')
