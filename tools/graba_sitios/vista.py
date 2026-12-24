import numpy as np,cv2
ims=[]
for n,t in (('vampiro','Castillo de vampiros'),('haniwa','Templo haniwa'),('capilla','Capilla del mar'),('culto','Guarida del culto')):
    a=np.fromfile(f'/tmp/sit/{n}.bin','<i4').reshape(-1,8)
    mag=(a[:,3]==255)&(a[:,4]==0)&(a[:,5]==255); b=a[~mag]
    print(n,len(b),b[:,:3].min(0),b[:,:3].max(0),np.unique(b[:,6],return_counts=True))
    b=b[b[:,2]>=-2]
    if len(b)<100: b=a[~mag]
    # isométrica: pintor de atrás adelante, 2 px por bloque
    x,y,z=b[:,0].astype(int),b[:,1].astype(int),b[:,2].astype(int)
    o=np.lexsort((z,-(x*0+0)-0*y, (x-y)*0-(x+(-y))))  # placeholder
    d=(-y-x); o=np.lexsort((z,-d*-1)); 
    prof=(x+y)*-1; o=np.lexsort((z,prof)); x,y,z=x[o],y[o],z[o]; c=b[o][:,3:6].astype(float)
    u=(x-y); v=-(x+y)//2*-1; px=2
    v=-( (x+y)//2 )*-1
    sx=(x-y)*1; sy=((-x-y)//2)-z
    sx-=sx.min(); sy-=sy.min(); H=sy.max()+4; W=sx.max()+4
    im=np.full((H,W,3),46,np.uint8)
    # vista desde (-,-): lo más cercano es x+y pequeño -> se pinta al final
    k=np.lexsort((z,-(x+y))); sx,sy,c=sx[k],sy[k],c[k]
    sh=[(0,0,1.15),(1,0,1.15),(0,1,.8),(1,1,.62)]
    for dx,dy,m in sh[::-1]:
        pass
    B=np.clip(c[:,::-1],0,255)
    idx=np.arange(len(sx))
    zb=np.full((H,W),-1)
    for dx,dy,m in sh:
        zz=np.full((H,W),-1); np.maximum.at(zz,(sy+dy,sx+dx),idx)
        q=zz>zb; im[q]=np.clip(B[zz[q]]*m,0,255); zb=np.maximum(zb,zz)
    ys,xs=np.where(zb>=0); im=im[ys.min():ys.max()+1,xs.min():xs.max()+1]
    e=min(760/im.shape[1],560/im.shape[0]); im=cv2.resize(im,None,fx=e,fy=e,interpolation=cv2.INTER_AREA)
    L=np.full((620,800,3),46,np.uint8); h,w=im.shape[:2]; L[50:50+h,(800-w)//2:(800-w)//2+w]=im[:570]
    cv2.putText(L,t,(20,34),0,.9,(240,230,200),2,cv2.LINE_AA); ims.append(L)
cv2.imwrite('/tmp/sitios-veloren.png',np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])]))
