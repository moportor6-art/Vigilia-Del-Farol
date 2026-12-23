# Convierte criaturas .vox de Veloren (GPL-3.0) a mallas del juego. Uso: vox.py CARPETA_VELOREN
import struct,sys,os,glob,zlib
import numpy as np
S=sys.argv[1]+'/assets/voxygen/voxel/npc/'; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','modelos')
def load(p):
    d=open(p,'rb').read(); assert d[:4]==b'VOX ',p
    i=20; size=None; vx=None; pal=None
    while i<len(d):
        k=d[i:i+4]; n,_=struct.unpack('<II',d[i+4:i+12]); b=d[i+12:i+12+n]; i+=12+n
        if k==b'SIZE' and size is None: size=struct.unpack('<3I',b)
        elif k==b'XYZI' and vx is None: vx=np.frombuffer(b[4:],np.uint8).reshape(-1,4)
        elif k==b'RGBA': pal=np.frombuffer(b,np.uint8).reshape(-1,4)
    return size,{(int(a),int(b),int(c)):pal[int(e)-1][:3] for a,b,c,e in vx}
D=[(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
def build(out,parts,scale,lift=0.0):
    V=[];N=[];C=[];U=[]
    for f,off,pos,mir,step,sway,flap in parts:
        sz,v=load(S+f+'.vox')
        if mir: v={(sz[0]-1-x,y,z):c for (x,y,z),c in v.items()}
        for (x,y,z),c in v.items():
            col=(c/255.0)**2.2
            for n in D:
                if (x+n[0],y+n[1],z+n[2]) in v: continue
                a=[i for i in range(3) if n[i]==0]; q=[]
                for s,t in ((0,0),(1,0),(1,1),(0,1)):
                    p=[x+(n[0]>0),y+(n[1]>0),z+(n[2]>0)]; p[a[0]]+=s; p[a[1]]+=t
                    q.append([(p[i]+off[i]+pos[i])*scale for i in range(3)])
                cr=np.cross(np.subtract(q[1],q[0]),np.subtract(q[2],q[0]))
                if np.dot(cr,n)>0: q=q[::-1]      # Godot: caras en sentido horario
                for j in (0,1,2,0,2,3):
                    X,Y,Z=q[j]; V.append((X,Z+lift,-Y)); N.append((n[0],n[2],-n[1])); C.append((*col,0.0)); U.append((step,sway,flap*abs(X),0))
    V=np.array(V,'<f4')
    C=np.array(C,'<f4'); C[:,:3]=np.minimum(C[:,:3]*1.35+0.03,1.0)
    U=np.array(U,'<f4'); U[:,3]=0.5; b=b''.join(np.array(a,'<f4').tobytes() for a in (V,N,C,U[:,:2],U[:,2:]))
    with open(f'{O}/{out}.malla.res.bin','wb') as h: h.write(struct.pack('<II',len(V),len(b))+zlib.compress(b,9))
    print(out,len(V)//3,'triángulos  min',V.min(0).round(2),'max',V.max(0).round(2))
def add(*p): return tuple(sum(q) for q in zip(*p))
def lado(f,off_l,off_r,base,p,sl,sway=1,flap=0):
    x,y,z=p; return [(f,off_l,add(base,(-x,y,z)),True,sl,sway,flap),(f,off_r,add(base,(x,y,z)),False,1-sl,sway,flap)]
c=(0,4,4); F='fungome/male/'
#build('seta',[(F+'chest',(-7,-7,-4),c,0,.5,0,0),(F+'head',(-3,0,-2),add(c,(0,1.5,-1.5)),0,.5,0,0),(F+'tail',(-1,-5,-1),add(c,(0,-4,-2)),0,.5,0,0)]
# +lado(F+'foot_fr',(-2.5,-.5,-3),(-.5,-.5,-3),c,(3,2,-1),0)+lado(F+'foot_br',(-2.5,-1,-3),(-.5,-1,-3),c,(3,-3.5,-1),1),.095)
c=(0,0,9.5); F='boar/male/'
#build('raiz',[(F+'chest',(-4.5,-7.5,-5.5),c,0,.5,0,0),(F+'head',(-4.5,0,-5),add(c,(0,7,0)),0,.5,0,0),(F+'tail',(-1.5,-5,-7),add(c,(0,-6,0)),0,.5,0,0)]
# +lado(F+'foot_fr',(-1.5,-2.5,-4),(-1.5,-2.5,-4),c,(3.5,6,-5.5),0)+lado(F+'foot_br',(-1.5,-2,-7),(-1.5,-2,-7),c,(3,-3,-2.5),1),.1)
c=(0,-1,2.5); F='emberfly/male/'
#build('polilla',[(F+'chest',(-2.5,-5,-3.5),c,0,.5,0,0),(F+'head',(-3.5,5.5,-3),add(c,(0,-1.5,.5)),0,.5,0,0)]
# +lado(F+'wing_fr',(0,-12,-.5),(-5,-12,-.5),c,(5.5,6,3),0,0,1),.08,.9)
c=(0,1.5,15.5); b=add(c,(0,-20,-1)); n=add(c,(0,.5,0)); h=add(n,(0,-2.5,7)); F='dreadhorn/male/'
#build('ciervo',[(F+'torso_front',(-9,-14,-13.5),c,0,.5,0,0),(F+'torso_back',(-9,-7,-10.5),b,0,.5,0,0),(F+'neck',(-6,-3.5,-9.5),n,0,.5,0,0),(F+'head',(-15,0,-14),h,0,.5,0,0),(F+'jaw',(-3,0,-8),add(h,(0,7,-5)),0,.5,0,0),(F+'tail',(-2.5,-9,-13),add(b,(0,-5.5,1.5)),0,.5,0,0)]
# +lado(F+'leg_fr',(-3.5,-5,-6),(-3.5,-5,-6),c,(8.5,-7,-.5),0,.6)+lado(F+'leg_br',(-3,-5,-4.5),(-3,-5,-4.5),b,(6,0,-3),1,.6)
# +lado(F+'foot_fr',(-3,-5.5,-10),(-3,-5.5,-10),c,(8,-6.5,-5.5),0)+lado(F+'foot_br',(-2.5,-4.5,-8),(-2.5,-4.5,-8),b,(5.5,.5,-6.5),1),.105,0.06)

# ---------- Armas: mallas con origen en la empuñadura e iconos de perfil ----------
from PIL import Image
W=sys.argv[1]+'/assets/voxygen/voxel/weapon/'; I=os.path.join(O,'..','iconos'); base=S
def arma(out,f,agarre,esc):
    global S
    sz,v=load(W+f+'.vox'); S=W
    build(out,[(f,(-sz[0]/2,-sz[1]/2,-agarre),(0,0,0),0,.5,0,0)],esc); S=base
    im=Image.new('RGBA',(sz[1]+2,sz[2]+2)); px=im.load()
    for (x,y,z),c in sorted(v.items()): px[y+1,sz[2]-z]=(*[int(q) for q in c],255)
    lado=max(im.size); k=Image.new('RGBA',(lado,lado)); k.paste(im,((lado-im.size[0])//2,(lado-im.size[1])//2)); 
    k.resize((128,128),Image.NEAREST).rotate(-45,Image.NEAREST).save(f'{I}/{out}.png'); print('  caja',sz)
def existe(*ops):
    for o in ops:
        if os.path.exists(W+o+'.vox'): return o
    raise SystemExit('no existe '+str(ops))
MET=['bronze','steel','cobalt','orichalcum']; MAD=['wood','bamboo','frostwood','eldwood']
ham=[d for d in ('maul','greathammer','warhammer') if os.path.exists(W+f'hammer/{d}/steel-2h.vox')][0]
for r in range(4):
    arma(f'espada{r}',f'sword/longsword/{MET[r]}-2h',4.5,.05)
    arma(f'hacha{r}',f'axe/greataxe/{MET[r]}-2h',7,.05)
    arma(f'mazo{r}',f'hammer/{ham}/{MET[r]}-2h',8,.052)
for r,m in enumerate(('wood','bamboo','frostwood','eldwood')): arma(f'baston{r}',f'staff/ornate/{m}',9,.046)
arma('daga0',existe('dagger/dagger_basic-0','dagger/dagger_rusty'),3,.055)
arma('daga1',existe('dagger/dagger_rusty'),3,.055)
arma('daga2',existe('dagger/dagger_cult-0'),3,.055)
arma('arco_corto0',existe('bow/starter'),0,.05)
arma('arco_largo0',existe('bow/longbow_saurok','bow/sagitta'),0,.05)
arma('ballesta0',existe('bow/velorite','bow/sagitta'),0,.05)
