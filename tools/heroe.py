# Cuerpo de la heroína: piezas humanoides de Veloren (GPL-3.0) con combinación y colores nuestros. Uso: heroe.py VELOREN
import sys,re,os,math,json
sys.argv=sys.argv[:2]
import criaturas as K, numpy as np, struct
R=K.R; V=K.V; ES=.066
def crudo(p,idx=0):
    d=open(V+p.replace('.','/')+'.vox','rb').read(); i=20;S=[];X=[];pal=None
    while i<len(d):
        k=d[i:i+4]; n,_=struct.unpack('<II',d[i+4:i+12]); b=d[i+12:i+12+n]; i+=12+n
        if k==b'SIZE':S.append(struct.unpack('<3I',b))
        elif k==b'XYZI':X.append(np.frombuffer(b[4:],np.uint8).reshape(-1,4))
        elif k==b'RGBA':pal=np.frombuffer(b,np.uint8).reshape(-1,4)
    return S[idx],[(int(a),int(b),int(c),int(e),tuple(int(q) for q in pal[e-1][:3])) for a,b,c,e in X[idx]]
def pieza(hueco,item,lado=None):
    s=open(f'{V}humanoid_armor_{hueco}_manifest.ron').read(); i=s.index(f'"{item}"'); t=s[i:i+700]
    if lado: t=t[t.index(lado+':'):]
    m=re.search(r'vox_spec: \("([^"]+)", \(([^)]*)\)(?:, (\d+))?\),\s*color: (None|Some\(\((\d+), (\d+), (\d+)\)\))',t)
    return m.group(1),[float(q) for q in m.group(2).split(',')],int(m.group(3) or 0),(tuple(int(m.group(k)) for k in (5,6,7)) if m.group(5) else None)
def tinte(c,t):   # conserva la luz del original y cambia el color
    l=(c[0]*.3+c[1]*.59+c[2]*.11)/140; return tuple(int(min(255,q*l)) for q in t)
def ropa(hueco,item,lado=None,col=None,flip=False):
    f,off,idx,gris=pieza(hueco,item,lado); sz,X=crudo(f,idx); v={}
    for x,y,z,e,c in X:
        if gris: c=tinte(c,gris)
        if col: c=col(c)
        v[(sz[0]-1-x) if flip else x,y,z]=c
    return v,np.array(off)
MAT={1:'piel',2:'pelo',3:'ojo_osc',4:'ojo',5:'piel_osc',6:'piel_cla',8:'blanco'}
def cabeza(sexo,pelo,ojos,col,off,op,pp):
    v={}
    for k,f,(dx,dy,dz) in (('c',f'figure.head.human.{sexo}',(0,3,0)),('o',ojos,op),('p',pelo,pp)):
        for x,y,z,e,c in crudo(f)[1]:
            v[x+dx,y+dy,z+dz]=tinte(c,col['pelo']) if k=='p' else col.get(MAT.get(e),c)
    return v,np.array(off,float)
def emite(nombre,partes):
    VV=[];N=[];C=[];U=[]
    for v,off,pos,esc,st,sw,H in partes:
        for o,e1,e2,n,c in K.caras(v):
            q=[o,o+e1,o+e1+e2,o+e2]
            if np.dot(np.cross(e1,e2),n)>0:q=q[::-1]
            for j in (0,1,2,0,2,3):
                x,y,z=((q[j]+off)*esc+pos)*ES; VV.append((x,z,-y)); N.append((n[0],n[2],-n[1])); C.append((*[(k/255)**2.2 for k in c],0.)); U.append((st,sw,0,H))
    K.escribe(nombre,VV,N,C,U); print(nombre,len(VV)//3,np.array(VV).min(0).round(2),np.array(VV).max(0).round(2))
P=lambda *a:np.array(a,float); CH=P(0,0,8)
CAD,TOR,CUE,CAP=P(0,0,3),P(0,0,6),P(0,0,15),P(0,-3.1,15.25)     # pivotes: los mismos de scripts/heroe.gd
def heroina(id_,L,cab,extra=()):
    e=lambda n,l,pv: emite(f'h_{id_}_{n}',[(v,off,pos-pv,esc,.5,0,.5) for v,off,pos,esc in l])
    e('cabeza',[(*cab,CH+P(0,-2,9.5),.9)],CUE)
    T=[(*ropa('chest',*L['chest']),CH,1.01)]
    if 'shoulder' in L:
        i,*r=L['shoulder']
        for l,s in(('left',-1),('right',1)): T.append((*ropa('shoulder',i,l,*(r[1:] if len(r)>1 else ())),CH+P(5*s,0,5),1.1))
    e('torso',T,TOR)
    C=[(*ropa('pants',*L['pants']),CH+P(0,0,-5),1)]
    if 'belt' in L: C.append((*ropa('belt',*L['belt']),CH+P(0,0,-2),1.02))
    e('cadera',C,CAD)
    v,off=ropa('back',*L['back']); MIT=P(0,0,-5.5*1.02)      # capa en dos paños, para que se doble
    e('espalda',[({k:c for k,c in v.items() if k[2]+off[2]>=-5.5},off,CAP,1.02)],CAP)
    e('faldon',[({k:c for k,c in v.items() if k[2]+off[2]<-5.5},off,CAP,1.0)],CAP+MIT)
    hi=L['hand'][0]; hc=L['hand'][2] if len(L['hand'])>2 else None
    for n,l in(('manoi','left'),('manod','right')): e(n,[(*ropa('hand',hi,l,hc),P(0,0,0),1.04)],P(0,0,0))
    fi=L['foot'][0]; fc=L['foot'][2] if len(L['foot'])>2 else None
    for n,f in(('piei',True),('pied',False)): e(n,[(*ropa('foot',fi,None,fc,f),P(0,0,0),1)],P(0,0,0))

PIEL=dict(piel=(176,116,82),piel_osc=(142,84,60),piel_cla=(196,136,100),blanco=(238,234,226),ojo=(226,150,50),ojo_osc=(120,70,24),pelo=(88,88,108))
def cambia(*r):   # (prueba de color, tono nuevo)
    def f(c):
        for p,t in r:
            if p(*c): return tinte(c,t)
        return c
    return f
azul=lambda r,g,b: b>r+18 and b>=g
frio=lambda r,g,b: g>r+8 or b>r+8
todo=lambda r,g,b: True
if __name__=='__main__':
    a='common.items.armor.'; cab=cabeza('female','figure.hair.human.female-4','figure.eyes.general.female_default-0',PIEL,(-7,-4,-2),(2,10,2),(2,1,0))
    capa=lambda t:(a+'misc.back.short_0',None,lambda c:tinte(tuple(q*.35+70*.65 for q in c),t))
    R1=cambia((azul,(158,44,50))); V1=cambia((frio,(112,70,150)))
    def L(st,col,cp,**x):
        d={h:(a+st+'.'+h,None,col) for h in ('chest','pants','foot','hand')}; d['back']=capa(cp); d.update(x); return d
    heroina('capa',L('adventurer',R1,(126,34,44)),cab)
    heroina('cota',L('mail.steel',None,(150,38,44),belt=(a+'mail.steel.belt',),shoulder=(a+'mail.steel.shoulder',)),cab)
    heroina('tunica',L('cloth.moonweave',V1,(70,58,132),belt=(a+'cloth.moonweave.belt',None,V1),shoulder=(a+'cloth.moonweave.shoulder',None,V1)),cab)
