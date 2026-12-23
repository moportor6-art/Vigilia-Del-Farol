# Árboles, plantas, rocas y cofres de Veloren (GPL-3.0). Uso: decorado.py VELOREN
import sys,json,os,re
sys.argv=sys.argv[:2]
import criaturas as K, numpy as np
R=K.R; J=json.load(open(os.path.join(K.AQ,'decorado.json')))
PROH=('sprite/mineral/ingot','sprite/wood/log/wood','glider/vroom')
# en los árboles los primeros índices son materiales (hojas), no color: aquí reciben el nuestro
def hoja(tono):
    def f(i,x,y,z):
        k=((x*7+y*13+z*29)%5-2)*0.05+1; return tuple(int(min(255,max(0,c*k))) for c in tono)
    return f
def lee(ruta,tono):
    d=open(ruta,'rb').read(); i=20; X=None; pal=None
    import struct
    while i<len(d):
        k=d[i:i+4]; n,_=struct.unpack('<II',d[i+4:i+12]); b=d[i+12:i+12+n]; i+=12+n
        if k==b'XYZI' and X is None: X=np.frombuffer(b[4:],np.uint8).reshape(-1,4)
        elif k==b'RGBA': pal=np.frombuffer(b,np.uint8).reshape(-1,4)
    if tono: h=hoja(tono)
    r={}
    for a,b,c,e in X:
        a,b,c,e=int(a),int(b),int(c),int(e)
        r[a,b,c]= h(e,a,b,c) if (tono and e<=16) else tuple(int(q) for q in pal[e-1][:3])
    return r
tot=0
for id_,(ruta,alto,*r) in J.items():
    assert not any(p in ruta for p in PROH),ruta
    tono=[int(r[0][i:i+2],16) for i in (0,2,4)] if r and r[0] else None; brillo=r[1] if len(r)>1 else 0.0
    v=lee(R+'/assets/'+ruta+'.vox',tono); cs=K.caras(v); P=np.array(list(v)); mn=P.min(0); mx=P.max(0)+1
    e=alto/(mx[2]-mn[2]); base=P[P[:,2]<=mn[2]+max(1,(mx[2]-mn[2])*.08)]; cen=np.array([base[:,0].mean()+.5,base[:,1].mean()+.5,mn[2]])
    V=[];N=[];C=[];U=[]
    for o,e1,e2,n,c in cs:
        q=[o,o+e1,o+e1+e2,o+e2]
        if np.dot(np.cross(e1,e2),n)>0: q=q[::-1]
        for j in (0,1,2,0,2,3):
            x,y,z=(q[j]-cen)*e; V.append((x,z,-y)); N.append((n[0],n[2],-n[1])); C.append((*[(k/255)**2.2 for k in c],brillo)); U.append((.5,0,0,.5))
    K.escribe('d_'+id_,V,N,C,U); tot+=len(V)//3; print(id_,len(V)//3,'tri  ancho %.1f'%((mx[0]-mn[0])*e),end=' | ')
print('\n',len(J),tot)
