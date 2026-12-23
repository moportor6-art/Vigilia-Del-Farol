"""Estocadas propias de la lanza (1.3): tres golpes y la postura, dibujados por claves. Se añaden a modelos/golpes_d.bin y golpes_i.bin.
Volver a correrlo después de tools/golpes.py. Uso: estocadas.py"""
import json, numpy as np
R=dict(torso=(0,6,0),cabeza=(0,15,0),cadera=(0,3,0),manoi=(-7,8.5,0),manod=(7,8.5,0),piei=(-3.4,2,-.5),pied=(3.4,2,-.5),arma=(0,0,0)); O=['torso','cabeza','cadera','manoi','manod','piei','pied','arma']
def rx(a): c,s=np.cos(a),np.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def ry(a): c,s=np.cos(a),np.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def quat(m):
    t=np.trace(m)
    if t>0: s=np.sqrt(t+1)*2; return [(m[2,1]-m[1,2])/s,(m[0,2]-m[2,0])/s,(m[1,0]-m[0,1])/s,s/4]
    i=int(np.argmax(np.diag(m))); j,k=(i+1)%3,(i+2)%3; s=np.sqrt(max(1e-9,m[i,i]-m[j,j]-m[k,k]+1))*2; q=[0]*4
    q[i]=s/4; q[j]=(m[j,i]+m[i,j])/s; q[k]=(m[k,i]+m[i,k])/s; q[3]=(m[k,j]-m[j,k])/s; return q
# clave: giro e inclinación del torso, paso adelante, agachado, empuñadura xyz, rumbo y altura de la punta, pies (z izquierdo, z derecho), separación de manos
C=lambda ty=0,tp=0,av=0,ag=0,g=(5,7.5,2),yaw=.25,alz=.45,pi=-1.5,pd=2,man=8: np.array([ty,tp,av,ag,*g,yaw,alz,pi,pd,man],float)
S=C(-.35,-.05,g=(4.5,7.5,1.5))
CL={'estoc_a2':([S,C(-.75,.04,1,.3,(6.5,8,7),.05,.06,-2.5,3.5),C(.55,-.2,-2.6,.8,(2,8.6,-6),0,.02,-6.5,4.5,7),S],[.13,.12,.22]),
 'estoc_b2':([S,C(-.5,.16,.8,0,(6,14.5,5),.03,-.1,-2,3),C(.45,-.34,-2.4,.6,(2,11.5,-6.5),0,-.42,-5.5,4,7),S],[.13,.12,.22]),
 'estoc_c2':([S,C(-1.15,.02,2,1.5,(8,7,6),-1.25,.02,-3,5),C(.7,-.3,-5.5,2,(1,7.8,-8.5),0,.05,-10,8,6),S],[.16,.16,.34])}
def fila(k):
    ty,tp,av,ag,gx,gy,gz,yaw,alz,pi,pd,man=k; P={}
    T=ry(ty)@rx(tp); cad=np.array([0,3-ag,av*.8]); P['cadera']=(ry(ty*.35),cad)
    to=cad+[0,3,av*.2]; P['torso']=(T,to); P['cabeza']=(ry(ty*.15)@rx(tp*.2),to+T@np.array([0,9,0]))
    d=np.array([-np.sin(yaw)*np.cos(alz),np.sin(alz),-np.cos(yaw)*np.cos(alz)]); g=np.array([gx,gy-ag,gz+av*.4])
    A=np.stack([np.cross(d,-np.array([0,1,0])@np.eye(3)) if abs(d[1])<.99 else np.array([1,0,0])],0)[0]; A/=np.linalg.norm(A)
    if A[0]<0: A=-A
    Z=np.cross(A,d); P['arma']=(np.stack([A,d,Z],1),g)
    H=ry(yaw)@rx(alz-.25); P['manod']=(H,g); P['manoi']=(H,g+d*man)
    P['piei']=(rx(-.25 if pi<-5 else 0),np.array([-3.6,2,pi])); P['pied']=(ry(-.35)@rx(.35 if pd>4 else 0),np.array([3.6,2+(.6 if pd>4 else 0),pd]))
    o=[]
    for b in O:
        m,p=P[b]; o+=list(p-m@np.array(R[b],float))+quat(m)
    return o
idx=json.load(open('modelos/golpes_i.bin')); D=np.fromfile('modelos/golpes_d.bin',np.float32).reshape(-1,56)
v=[i for k,i in idx.items() if k in CL or k=='pose_lanza2']
if v: D=D[:min(i[0] for i in v)]; idx={k:i for k,i in idx.items() if k not in CL and k!='pose_lanza2'}
n=len(D); nu=[fila(S)]; idx['pose_lanza2']=[n,1,0,0,0]; n+=1
sm=lambda x:x*x*(3-2*x)
for k,(cl,t) in CL.items():
    for i in range(31):
        if i<=10: q=cl[0]+(cl[1]-cl[0])*sm(i/10)
        elif i<=20: q=cl[1]+(cl[2]-cl[1])*(1-(1-min(1,(i-10)/5))**2.2)
        else: q=cl[2]+(cl[3]-cl[2])*sm((i-20)/10)
        nu.append(fila(q))
    idx[k]=[n,31,*t]; n+=31
D=np.concatenate([D,np.array(nu,np.float32)]); assert np.isfinite(D).all(); D.astype(np.float32).tofile('modelos/golpes_d.bin'); json.dump(idx,open('modelos/golpes_i.bin','w')); print(len(idx),D.shape)
