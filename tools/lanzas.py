"""Lanzas propias con punta de metal (1.1). El color del metal sale de las espadas de Veloren. Uso: lanzas.py VELOREN -> modelos/x_a_spear_*"""
import sys; sys.argv=sys.argv[:2]
import heroe as H, numpy as np
K=H.K
MAD={'bronze':(110,72,42),'iron':(86,58,38),'steel':(66,48,38),'cobalt':(52,48,62),'bloodsteel':(44,30,32),'orichalcum':(120,92,60)}
def sale(n,v):
    o=np.array([-1.,-1.,-6.]); VV=[];N=[];C=[];U=[]
    P=np.array(list(v)); o[0]=-(P[:,0].min()+P[:,0].max()+1)/2; o[1]=-(P[:,1].min()+P[:,1].max()+1)/2
    for a,e1,e2,nn,c in K.caras(v):
        q=[a,a+e1,a+e1+e2,a+e2]
        if np.dot(np.cross(e1,e2),nn)>0:q=q[::-1]
        for j in (0,1,2,0,2,3):
            x,y,z=(q[j]+o)*.05; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2 for k in c],0.)); U.append((.5,0,0,.5))
    K.escribe(n,VV,N,C,U)
for m,ma in MAD.items():
    cs=[c for x,y,z,e,c in H.crudo(f'weapon.sword.longsword.{m}-1h')[1]]
    cs=sorted({tuple(c) for c in cs},key=lambda c:sum(c)); cl=cs[int(len(cs)*.88)]; me=cs[int(len(cs)*.68)]; os_=cs[int(len(cs)*.4)]
    def mez(a,k): return tuple(int(min(255,x*k)) for x in a)
    for forma in ('hoja','ala','gancho'):
        v={}
        for z in range(0,27):
            for x in (0,1):
                for y in (4,5): v[x,y,z]=mez(ma,.86+.07*((x*3+y*5+z*7)%4))
        for z in (0,1,25,26): 
            for x in (0,1):
                for y in (4,5): v[x,y,z]=os_
        for z in (9,10,14): 
            for x in (0,1):
                for y in (4,5): v[x,y,z]=mez(ma,.6)
        an={'hoja':[2,3,3,3,2,2,2,1,1,1],'ala':[2,2,2,2,2,1,1,1],'gancho':[2,2,2,2,1,1,1,1]}[forma]
        for i,w in enumerate(an):
            for y in range(5-w,5+w):
                bo=y in(5-w,4+w)
                for x in (0,1): v[x,y,27+i]=cl if bo else me if (i+y)%5 else os_
        if forma=='ala':
            for s in (-1,1):
                for k,(dy,dz) in enumerate(((2,0),(3,1),(4,1),(4,2),(4,3),(3,2))):
                    y=4+dy if s>0 else 5-dy
                    for x in (0,1): v[x,y,25+dz]=cl if k>2 else me
        if forma=='gancho':
            for dy,dz in ((2,0),(3,0),(4,0),(5,-1),(5,-2),(2,1),(3,1),(4,1)):
                for x in (0,1): v[x,4+dy,26+dz]=cl if dy>4 or dz==1 else me
            for dy,dz in ((2,0),(3,0)):
                for x in (0,1): v[x,5-dy,26+dz]=me
        sale(f'x_a_spear_{forma}_{m}',v)
print('18 lanzas')
