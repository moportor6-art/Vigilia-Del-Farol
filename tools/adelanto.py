# Recursos para las próximas versiones (armas, muebles, plantas, vetas): mallas x_* listas para usar. Uso: adelanto.py VELOREN
import sys,os,glob,re
sys.argv=sys.argv[:2]
import heroe as H, numpy as np
K=H.K; V=H.V
for f in glob.glob(K.OUT+'/x_*'): os.remove(f)
n=0; mal=[]
def pasa(ruta,pre,esc,agarre):
    global n
    rel=os.path.relpath(ruta,V)[:-4]
    if re.search(r'debug|ingot|laevateinn|wood_log|vroom|component|quest|sprite/misc',rel): return
    try: v={(x,y,z):c for x,y,z,e,c in H.crudo(rel.replace('/','.'))[1]}
    except Exception as x: mal.append((rel,type(x).__name__)); return
    if not v or len(v)>40000: return
    P=np.array(list(v)); o=np.array([-(P[:,0].min()+P[:,0].max()+1)/2,-(P[:,1].min()+P[:,1].max()+1)/2,-P[:,2].min()-agarre],float)
    VV=[];N=[];C=[];U=[]
    for a,e1,e2,nn,c in K.caras(v):
        q=[a,a+e1,a+e1+e2,a+e2]
        if np.dot(np.cross(e1,e2),nn)>0:q=q[::-1]
        for j in (0,1,2,0,2,3):
            x,y,z=(q[j]+o)*esc; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2 for k in c],0.)); U.append((.5,0,0,.5))
    K.escribe('x_'+pre+re.sub(r'\W+','_',rel.split('/',1)[1]),VV,N,C,U); n+=1
for f in sorted(glob.glob(V+'weapon/**/*.vox',recursive=True)):
    if '/biped_small' in f: continue
    pasa(f,'a_',.05,6)
for f in sorted(glob.glob(V+'sprite/**/*.vox',recursive=True)): pasa(f,'o_',.09,0)
print(n,'mallas',sum(os.path.getsize(f) for f in glob.glob(K.OUT+'/x_*'))//1024,'KB; ilegibles',len(mal),mal[:5])
