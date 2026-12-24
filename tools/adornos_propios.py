"""Adornos hechos aquí, vóxel a vóxel: huevos y telas de araña, pendones del culto y cirios. -> modelos/d_*"""
import sys; sys.argv=['x','/home/claude/vel/src']
sys.path.insert(0,__import__('os').path.dirname(__file__))
import criaturas as K,numpy as np,math
U=.066; rng=np.random.default_rng(4)
def hace(nom,v,esc=1.,luz=()):
    P=np.array(list(v)); o=np.array([-(P[:,0].min()+P[:,0].max()+1)/2,-(P[:,1].min()+P[:,1].max()+1)/2,-P[:,2].min()]); VV=[];N=[];C=[];T=[]
    for a,e1,e2,nn,c in K.caras(v):
        p=[a,a+e1,a+e1+e2,a+e2]
        if np.dot(np.cross(e1,e2),nn)>0:p=p[::-1]
        g=3. if tuple(c) in luz else 1.
        for j in (0,1,2,0,2,3):
            x,y,z=(p[j]+o)*U*esc; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2*g for k in c],0.)); T.append((.5,0,0,.5))
    import struct,zlib
    b=b''.join(np.array(k,'<f4').tobytes() for k in (VV,N,C,np.array(T)[:,:2],np.array(T)[:,2:])); open(f'{K.OUT}/{nom}.malla.res.bin','wb').write(struct.pack('<II',len(VV),len(b))+zlib.compress(b,9)); print(nom,len(VV)//3)
def huevo(n,cols,seda):
    v={}
    for (cx,cy,r,h) in n:
        for x in range(-r-1,r+2):
            for y in range(-r-1,r+2):
                for z in range(0,h+1):
                    k=(z-h*.42)/(h*.58); q=(x*x+y*y)/(r*r)+k*k
                    if q<=1: v[cx+x,cy+y,z]=cols[int(rng.random()<.16)+(2 if z>h*.75 else 0)]
        for a in range(0,360,45):
            for t in range(3): 
                k=(int(cx+(r+t)*math.cos(math.radians(a))),int(cy+(r+t)*math.sin(math.radians(a))),0); v.setdefault(k,seda)
    return v
B=[(212,204,186),(176,160,140),(232,226,212),(200,188,168)]
hace('d_huevo1',huevo([(0,0,5,13)],B,(206,206,214))); hace('d_huevo2',huevo([(0,0,5,12),(9,3,4,9),(3,9,3,7)],B,(206,206,214)))
v={}; R=14                                                                    # tela vertical entre dos palos
for x in range(-R,R+1):
    for z in range(0,26):
        d=math.hypot(x,z-12); a=math.atan2(z-12,x)
        if d<14 and (abs(math.sin(a*4))*d<.7 or abs(d%4-2)<.55): v[x,0,z]=(214,214,222)
for z in range(0,27): 
    for s in (-R-1,R+1): v[s,0,z]=(82,66,54); v[s,1,z]=(70,56,46)
hace('d_tela',v)
v={}
for z in range(0,34): v[0,0,z]=(58,48,56); v[0,1,z]=(48,40,48)
for x in range(-7,8): v[x,0,32]=(150,112,50)
for x in range(-6,7):
    for z in range(8+abs(x)//2,32):
        r=math.hypot(x,z-21); c=(96,30,128) if (x+z)%5 else (84,24,112)
        if abs(r-4)<.6 or abs(x)<1 and r<4 or abs(z-21)<1 and r<4: c=(216,150,255)
        if abs(x)==6: c=(150,112,50)
        v[x,-1,z]=c
hace('d_pendon',v,1.2,luz=((216,150,255),))
v={}
for (cx,cy,h) in ((0,0,9),(4,1,6),(1,4,7),(-3,2,4)):
    for x in (0,1):
        for y in (0,1):
            for z in range(h): v[cx+x,cy+y,z]=(226,214,190)
    v[cx,cy,h]=(255,190,90); v[cx,cy,h+1]=(255,240,170)
hace('d_cirios',v,1.,luz=((255,190,90),(255,240,170)))
