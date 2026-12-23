#!/usr/bin/env python3
"""Iconos de perfil desde las mallas (armas, artefactos). Uso: tools/iconos.py  (hace los que faltan de items.gd, arsenal.gd y consumo.gd)"""
import struct,zlib,re,os,sys
import numpy as np
from PIL import Image
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def lee(f):
    b=open(f'{R}/modelos/{f}.malla.res.bin','rb').read(); m,_=struct.unpack('<II',b[:8]); d=zlib.decompress(b[8:])
    v=np.frombuffer(d[:m*12],'<f4').reshape(-1,3); n=np.frombuffer(d[m*12:m*24],'<f4').reshape(-1,3); c=np.frombuffer(d[m*24:m*40],'<f4').reshape(-1,4); return v,n,c
def icono(f,arma):
    v,n,c=lee(f); T=128*3; im=np.zeros((T,T,4),np.uint8)
    if arma: a=0.785; P=np.stack([v[:,2],v[:,1],v[:,0]],1); N=np.stack([n[:,2],n[:,1],n[:,0]],1); q=np.array([[np.cos(a),np.sin(a),0],[-np.sin(a),np.cos(a),0],[0,0,1]])
    else:
        y,x=0.7,0.5; q=np.array([[1,0,0],[0,np.cos(x),-np.sin(x)],[0,np.sin(x),np.cos(x)]])@np.array([[np.cos(y),0,np.sin(y)],[0,1,0],[-np.sin(y),0,np.cos(y)]]); P=v; N=n
    P=P@q.T; N=N@q.T; lo,hi=P.min(0),P.max(0); e=(T-12)/max(hi[0]-lo[0],hi[1]-lo[1]); ce=(lo+hi)/2
    X=(P[:,0]-ce[0])*e+T/2; Y=T/2-(P[:,1]-ce[1])*e; t=np.arange(len(v)).reshape(-1,3); t=t[N[t[:,0],2]>0.02]; t=t[np.argsort(P[t,2].mean(1))]
    import cv2
    for i in t:
        k=c[i[0],:3]; k=np.where(k<=.0031308,k*12.92,1.055*np.clip(k,0,None)**(1/2.4)-.055) if LIN else k
        k=np.clip(k*(0.72+0.28*N[i[0],2] if not arma else 1),0,1)*255
        cv2.fillConvexPoly(im,np.round(np.stack([X[i],Y[i]],1)*16).astype(np.int32),(int(k[0]),int(k[1]),int(k[2]),255),cv2.LINE_8,4)
    Image.fromarray(im).resize((128,128),Image.BOX).save(f'{R}/iconos/{f}.png')
LIN=True
if __name__=='__main__':
    l=set()
    for f in ('items','arsenal','consumo','taller','mascotas','ruinas'):
        p=f'{R}/scripts/{f}.gd'
        if os.path.exists(p): l|=set(re.findall(r'"(x_[ao]_\w+)"',open(p).read()))
    t=open(f'{R}/scripts/items.gd').read(); t=t[t.index('const FORMA'):t.index('const METAL')]
    for f in re.findall(r'"(\w+%s\w*)"',t):
        l|={'x_a_'+f.replace('%s',m) for m in (('wood','bamboo','hardwood','ironwood','frostwood','eldwood') if re.match('staff|sceptre|bow',f) else ('bronze','iron','steel','cobalt','bloodsteel','orichalcum'))}
    for f in sorted(l):
        if not os.path.exists(f'{R}/modelos/{f}.malla.res.bin'): print('FALTA',f); continue
        if not os.path.exists(f'{R}/iconos/{f}.png') or '-f' in sys.argv: icono(f,f.startswith('x_a_') and 'shield' not in f and 'trap' not in f)
    MASC=re.findall(r'^\t"(\w+)": \[',open(f'{R}/scripts/mascotas.gd').read()+open(f'{R}/scripts/monturas.gd').read(),re.M)
    for f in MASC:
        if not os.path.exists(f'{R}/iconos/m_{f}.png'):
            icono(f,False); os.rename(f'{R}/iconos/{f}.png',f'{R}/iconos/m_{f}.png')
    print(len(l),'iconos,',len(MASC),'mascotas')
