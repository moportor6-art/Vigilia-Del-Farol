"""Estatuas de piedra a partir de criaturas propias, congeladas en su pose de reposo. Uso: estatuas.py id... -> modelos/d_est_ID"""
import sys,struct,zlib,numpy as np,zstandard
def inf(b,n): return zstandard.ZstdDecompressor().decompress(b,max_output_size=n) if b[:4]==b'\x28\xb5\x2f\xfd' else zlib.decompress(b)
for k in sys.argv[1:]:
    x=open(f'modelos/{k}.malla.res.bin','rb').read(); m,t=struct.unpack('<II',x[:8]); d=np.frombuffer(inf(x[8:],t),'<f4')
    P=d[:m*3].reshape(-1,3).copy(); N=d[m*3:m*6].reshape(-1,3).copy(); C=d[m*6:m*10].reshape(-1,4).copy(); U=d[m*10:m*12].reshape(-1,2)
    A=np.frombuffer(inf(open(f'modelos/an_{k}.bin','rb').read(),85*48*8),'<f2').reshape(85,16,3,4).astype(float)
    M=A[0][U[:,0].astype(int)]; P=np.einsum('nij,nj->ni',M[:,:,:3],P)+M[:,:,3]; N=np.einsum('nij,nj->ni',M[:,:,:3],N); N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
    P[:,1]-=P[:,1].min(); l=C[:,:3].mean(1,keepdims=True)**.6; piedra=np.array([.50,.56,.55]); mus=np.array([.20,.33,.12])
    g=(np.sin(P[:,:1]*9)+np.sin(P[:,2:]*11+1))*.5; g=np.repeat(g.reshape(-1,6,1)[:,:1],6,1).reshape(-1,1); C[:,:3]=l*piedra*1.15; q=((N[:,1:2]>.7)&(g>.25)); C[:,:3]=np.where(q,mus,C[:,:3]); C[:,3]=0
    U1=np.tile([.5,0.],(m,1)); U2=np.tile([0.,.5],(m,1)); b=b''.join(np.asarray(a,'<f4').tobytes() for a in (P,N,C,U1,U2))
    open(f'modelos/d_est_{k}.malla.res.bin','wb').write(struct.pack('<II',m,len(b))+zlib.compress(b,9)); print(k,m//3,P.min(0).round(2),P.max(0).round(2))
