"""Faroles y planeadores de Veloren (GPL 3.0) con su anclaje original. Uso: objetos.py VELOREN -> modelos/x_f_* y x_v_*"""
import sys,re,os
sys.argv=sys.argv[:2]
import heroe as H, numpy as np
K=H.K; V=H.V; U=.066
def pasa(tabla,pre,quita,lum):
    s=open(V+tabla).read(); l=[]
    for f,o in re.findall(r'\("(?:%s)\.([\w-]+)", \(([^)]*)\)\)'%quita,s):
        if f=='vroom' or f in l: continue
        l.append(f); q=[(x,y,z,e,c) for x,y,z,e,c in H.crudo(f'{quita}.{f}')[1]]; o=np.array([float(k) for k in o.split(',')]); gl=set()
        if lum:
            gl={(x,y,z) for x,y,z,e,c in q if 14<=e<=16}
            if not gl:
                b=sorted(((max(c)+.4*(max(c)-min(c)),(x,y,z)) for x,y,z,e,c in q),reverse=True); gl={p for v,p in b[:max(4,len(b)//4)]}
        v={(x,y,z):(tuple(c),(x,y,z) in gl) for x,y,z,e,c in q}; VV=[];N=[];C=[];T=[]
        for a,e1,e2,nn,(c,g) in K.caras(v):
            p=[a,a+e1,a+e1+e2,a+e2]
            if np.dot(np.cross(e1,e2),nn)>0:p=p[::-1]
            for j in (0,1,2,0,2,3):
                x,y,z=(p[j]+o)*U; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2*(4. if g else 1.) for k in c],0.)); T.append((.5,0,0,.5))
        import struct,zlib
        C=np.array(C,'<f4'); C[:,:3]=C[:,:3]*1.2+.02; b=b''.join(np.array(k,'<f4').tobytes() for k in (VV,N,C,np.array(T)[:,:2],np.array(T)[:,2:]))
        open(f'{K.OUT}/x_{pre}_{f.replace("-","_")}.malla.res.bin','wb').write(struct.pack('<II',len(VV),len(b))+zlib.compress(b,9))
    print(pre,len(l),l)
pasa('humanoid_lantern_manifest.ron','f','lantern',True); pasa('humanoid_glider_manifest.ron','v','glider',False)
# objetos del mundo: apoyados en el suelo y centrados. x_b_*
import glob
def suelo():
    import struct,zlib; l=[]
    for r in sorted(glob.glob(V+'object/**/*.vox',recursive=True)):
        rel=os.path.relpath(r,V)[:-4]
        if 'dungeon' in rel or 'portal' in rel: continue
        try: q=[(x,y,z,e,c) for x,y,z,e,c in H.crudo(rel.replace('/','.'))[1]]
        except Exception as x: print('no',rel,x); continue
        P=np.array([k[:3] for k in q]); o=np.array([-(P[:,0].min()+P[:,0].max()+1)/2,-(P[:,1].min()+P[:,1].max()+1)/2,-P[:,2].min()])
        v={(x,y,z):(tuple(c),14<=e<=16 or 8<=e<=11 and 'lit' in rel) for x,y,z,e,c in q}; VV=[];N=[];C=[];T=[]
        for a,e1,e2,nn,(c,g) in K.caras(v):
            p=[a,a+e1,a+e1+e2,a+e2]
            if np.dot(np.cross(e1,e2),nn)>0:p=p[::-1]
            for j in (0,1,2,0,2,3):
                x,y,z=(p[j]+o)*U; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2*(4. if g else 1.) for k in c],0.)); T.append((.5,0,0,.5))
        C=np.array(C,'<f4'); C[:,:3]=C[:,:3]*1.2+.02; b=b''.join(np.array(k,'<f4').tobytes() for k in (VV,N,C,np.array(T)[:,:2],np.array(T)[:,2:]))
        n=re.sub(r'\W+','_',rel.split('/',1)[1]); open(f'{K.OUT}/x_b_{n}.malla.res.bin','wb').write(struct.pack('<II',len(VV),len(b))+zlib.compress(b,9)); l.append(n)
    print('b',len(l),l)
suelo()
# trampas sueltas (sprite/misc): x_t_*
def trampas():
    import struct,zlib; l=[]
    for r in sorted([V+'sprite/misc/%s.vox'%n for n in ('ensnaring_web','ensnaring_vines','fireblock','icespike','iron_spike')]):
        rel=os.path.relpath(r,V)[:-4]
        if 'dungeon' in rel or 'portal' in rel: continue
        try: q=[(x,y,z,e,c) for x,y,z,e,c in H.crudo(rel.replace('/','.'))[1]]
        except Exception as x: print('no',rel,x); continue
        P=np.array([k[:3] for k in q]); o=np.array([-(P[:,0].min()+P[:,0].max()+1)/2,-(P[:,1].min()+P[:,1].max()+1)/2,-P[:,2].min()])
        v={(x,y,z):(tuple(c),14<=e<=16 or 'fireblock' in rel and 8<=e<=16) for x,y,z,e,c in q}; VV=[];N=[];C=[];T=[]
        for a,e1,e2,nn,(c,g) in K.caras(v):
            p=[a,a+e1,a+e1+e2,a+e2]
            if np.dot(np.cross(e1,e2),nn)>0:p=p[::-1]
            for j in (0,1,2,0,2,3):
                x,y,z=(p[j]+o)*U; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2*(4. if g else 1.) for k in c],0.)); T.append((.5,0,0,.5))
        C=np.array(C,'<f4'); C[:,:3]=C[:,:3]*1.2+.02; b=b''.join(np.array(k,'<f4').tobytes() for k in (VV,N,C,np.array(T)[:,:2],np.array(T)[:,2:]))
        n=re.sub(r'\W+','_',rel.split('/')[-1]); open(f'{K.OUT}/x_t_{n}.malla.res.bin','wb').write(struct.pack('<II',len(VV),len(b))+zlib.compress(b,9)); l.append(n)
    print('t',len(l),l)
trampas()
