"""Vuelve a comprimir con zstd (nivel 22) los modelos que no venían en la app base: la capa pesa menos. Los que ya están en zstd se saltan.
Uso: aprieta.py builds/base/base-0.55-android.pck"""
import struct,sys,zlib,json,glob,os,zstandard,hashlib
Z=zstandard.ZstdCompressor(level=22); MAG=b'\x28\xb5\x2f\xfd'
d=open(sys.argv[1],'rb').read(); base={}
o=struct.unpack('<Q',d[32:40])[0] if struct.unpack('<I',d[4:8])[0]>=3 else 96
n=struct.unpack('<I',d[o:o+4])[0]; o+=4
for i in range(n):
    l=struct.unpack('<I',d[o:o+4])[0]; p=d[o+4:o+4+l].rstrip(b'\0').decode().replace('res://',''); o+=4+l+16; base[p]=d[o:o+16]; o+=20
a=b=0
def z(x,cab): 
    q=x[cab:]
    return x if q[:4]==MAG else x[:cab]+min(Z.compress(zlib.decompress(q)),q,key=len)
for f in sorted(glob.glob('modelos/*.malla.res.bin')+glob.glob('modelos/an_*.bin')):
    if f.endswith('an_i.bin'): continue
    x=open(f,'rb').read()
    if base.get(f)==hashlib.md5(x).digest(): continue
    y=z(x,8 if '.malla' in f else 0); a+=len(x); b+=len(y)
    if y!=x: open(f,'wb').write(y)
for f in glob.glob('modelos/mapa_*_m.bin'):
    x=open(f,'rb').read(); n=struct.unpack('<I',x[:4])[0]; ix=json.loads(x[4:4+n]); o=4+n; c=[]; p=0
    for k,(i,l) in ix.items(): y=z(x[o+i:o+i+l],8); ix[k]=[p,len(y)]; p+=len(y); c.append(y)
    j=json.dumps(ix).encode(); y=struct.pack('<I',len(j))+j+b''.join(c); a+=len(x); b+=len(y); open(f,'wb').write(y)
print('de %.2f a %.2f MB'%(a/1e6,b/1e6))
