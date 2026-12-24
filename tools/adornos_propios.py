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
# 1.72: tienda cónica de pieles (tres telas) y estandarte de tribu con calavera
def tipi(cl,os,fr):
    v={}; H=34; R=16
    for z in range(H):
        r=R*(1-z/(H+5))
        for x in range(-R-1,R+2):
            for y in range(-R-1,R+2):
                d=math.hypot(x,y)
                if r-1.5<d<=r:
                    a=math.degrees(math.atan2(-y,x))            # la puerta mira a -y
                    ab=abs(a-90); an=16 if z<16 else 0
                    if ab<an*(1-z/22): continue
                    c=cl if (int(a+180)//30)%2 else os
                    if z in (7,8) or z in (22,23): c=fr
                    if an and ab<an*(1-z/22)+7: c=fr
                    if rng.random()<.07: c=tuple(int(k*.88) for k in c)
                    v[x,y,z]=c
    for a in range(0,360,60):                                     # palos que asoman
        for t in range(0,12):
            k=(round(math.cos(math.radians(a+20))*(t*.42-1.6)),round(math.sin(math.radians(a+20))*(t*.42-1.6)),H-3+t); v[k]=(96,66,42)
    return v
hace('d_tipi1',tipi((176,138,92),(150,112,72),(112,48,36)),1.25); hace('d_tipi2',tipi((196,206,216),(164,178,194),(60,92,140)),1.25); hace('d_tipi3',tipi((92,84,88),(70,62,68),(196,96,40)),1.25)
v={}
for z in range(0,36): v[0,0,z]=(92,64,42); v[1,0,z]=(78,54,36)
for x in range(-7,9): v[x,0,31]=(110,78,50)
for x in range(-6,8):
    for z in range(12+(abs(x)*7)%5,31): v[x,-1,z]=(150,44,36) if abs(x)<6 else (206,160,80)
for (x,z) in [(a,b) for a in range(-3,5) for b in range(20,27)]+[(a,b) for a in range(-2,4) for b in range(17,20)]: v[x,-2,z]=(226,220,200)
for x in (-2,-1,2,3):
    for z in (22,23): v[x,-2,z]=(40,28,28)
for x in (-1,1,3): v[x,-2,17]=(40,28,28)
for x in (0,1):
    for y in (0,1):
        for z in range(35,39): v[x,y,z]=(226,220,200)
hace('d_estandarte',v,1.15)
# 2.0: piedras hincadas con runas, para los círculos de los señores y las bocas de las ruinas
def menhir(h,w,sem,runa):
    import random; q=random.Random(sem); v={}
    for z in range(h):
        k=1-0.45*(z/h)**2; inc=int(z*0.06*q.choice([-1,1])) if False else 0
        for x in range(-w,w+1):
            for y in range(-w+1,w):
                r=((x/(w*k))**2+(y/((w-1)*k))**2)
                if r<=1+0.12*math.sin(x*1.7+z*.6+sem) and z<h-abs(x)*(sem%3):
                    b=96+int(18*math.sin(z*.5+x))+q.randint(-7,7); m=q.random()<max(0,.35-z/h)
                    v[x,y,z]=(b-30,b+6,b-36) if m else (b,b-2,b+8)
    F=[(0,0),(0,1),(0,2),(0,3),(0,4),(-1,4),(1,3),(-2,3),(1,1),(2,2)] if sem%2 else [(0,0),(1,1),(2,2),(1,3),(0,4),(-1,3),(-2,2),(-1,1),(0,2)]
    for a,b in F:
        z=int(h*.42)+b*2
        for dz in (0,1):
            ys=[y for (x,y,zz) in v if x==a and zz==z+dz]
            if ys: v[a,min(ys),z+dz]=runa
    return v
for i in range(3): hace('d_menhir%d'%(i+1),menhir(26+i*5,6+i%2,i+1,(170,130,255)),1.0)
