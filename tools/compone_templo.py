"""Templo haniwa: las salas del generador de Veloren (GPL 3.0), que allí están apiladas bajo tierra, colocadas aquí en un solo plano y al aire.
Uso: compone_templo.py /tmp/sit/haniwa.bin /tmp/sit/templo.npz"""
import numpy as np, sys
a=np.fromfile(sys.argv[1],'<i4').reshape(-1,8); a=a[a[:,6]!=0]
W=np.zeros((256,256,150,3),np.uint8); q=a[(a[:,2]>=-110)&(a[:,2]<40)]; W[q[:,0]+128,q[:,1]+128,q[:,2]+110]=q[:,3:6]
P=86; R=27; H=20; L=P+R+24; rng=np.random.default_rng(3)          # paso entre salas, media sala, alto, media anchura
N=2*L+1; V=np.zeros((N,N,28),bool); C=np.zeros((N,N,28,3),np.uint8)
D=59; K=75
SALA={(-1,-1):(-D,-D,-37),(1,-1):(D,-D,-37),(-1,1):(-D,D,-37),(1,1):(D,D,-37),(-1,0):(-K,0,-68),(1,0):(K,0,-68),(0,-1):(0,-K,-68),(0,1):(0,K,-68)}
BARRO=np.array([176,96,58]); MUSGO=np.array([92,122,62]); JADE=np.array([64,142,122])
for (i,j),(x,y,z) in SALA.items():
    b=W[128+x-R-1:128+x+R+2,128+y-R-1:128+y+R+2,z+110+1:z+110+1+13].copy(); v=b.any(-1); v[:,:,0]=True
    n=b.shape[0]; e=np.arange(n)-n//2; X,Y=np.meshgrid(e,e,indexing='ij'); m=np.maximum(abs(X),abs(Y))
    v[(m<5)]=False; v[:,:,0]=True                                    # el centro, libre: ahí va su altar
    mu=np.zeros((n,n),bool)                                            # muro macizo: las hileras que lo son casi del todo
    for k in range(20,n//2+1):
        for q in (X==k,X==-k,Y==k,Y==-k):
            u=q&(np.minimum(abs(X),abs(Y))<24)
            if u.any() and v[:,:,8][u].mean()>.3: mu|=q
    co=[np.where(mu.any(1))[0],np.where(mu.any(0))[0]]; mu&=(X>=e[co[0][0]])&(X<=e[co[0][-1]])
    pu=((abs(X)<7)|(abs(Y)<7))&(m>12); pu&=mu|(m>=20); v[pu,1:10]=False                # puertas anchas, con su dintel
    v[pu,11:]=v[pu,11:]&True
    v[:,:,1:8]|=mu[:,:,None]&~pu[:,:,None]                             # muros sin agujeros
    g=b.astype(float); g[~b.any(-1)]=(92,118,128)
    tono=[1.,.86][(i+j)%2]; g*=tono
    g[mu,8:10]=BARRO*rng.uniform(.88,1.08,(mu.sum(),2,1)); g[mu,10:]=JADE*rng.uniform(.85,1.05,(mu.sum(),3,1)); g[mu,1]=BARRO*.62
    v[mu,11:]=False; al=mu&(((X+Y)//3)%2==0); v[al,11]=True
    top=v&~np.roll(v,-1,2); top[:,:,0]=False; q=top&~mu[:,:,None]; g[q]=MUSGO*rng.uniform(.8,1.15,(q.sum(),1))       # túmulos con hierba
    cx,cy=L+i*P,L+j*P; r=n//2; V[cx-r:cx+r+1,cy-r:cy+r+1,:13]=v; C[cx-r:cx+r+1,cy-r:cy+r+1,:13]=np.clip(g,0,255)
# sala de columnas del centro: la columna original, ocho veces, más una losa
c=W[128-6+20:128+7+20,128-6-20:128+7-20,-37+110+1:-37+110+1+16]
for i in (-1,0,1):
    for j in (-1,0,1):
        if i==j==0: continue
        x,y=L+20*i,L+20*j; v=c.any(-1).copy(); v[:,:,14:]=False; g=c.astype(float)
        e=np.arange(13)-6; X,Y=np.meshgrid(e,e,indexing='ij'); v[(np.maximum(abs(X),abs(Y))<=1),1:14]=True; g[~c.any(-1)]=(92,118,128); g[:,:,12:14]=JADE; g[:,:,1]=BARRO*.62; g[:,:,10:12]=BARRO
        V[x-6:x+7,y-6:y+7,1:16]|=v[:,:,1:]; C[x-6:x+7,y-6:y+7]=np.where(v[...,None],1,0)[:,:,:1]*0+C[x-6:x+7,y-6:y+7]; C[x-6:x+7,y-6:y+7,1:16]=np.clip(g[:,:,1:],0,255)
e=np.arange(N)-L; X,Y=np.meshgrid(e,e,indexing='ij'); V[(np.maximum(abs(X),abs(Y))<=R),0]=True; C[V[:,:,0]&(C[:,:,0].sum(-1)==0),0]=(110,132,138)
np.savez_compressed(sys.argv[2],V=V,C=C,o=np.array([-L,-L,0])); print(V.shape,V.sum())
