"""Notas del parche: saca de ROADMAP.md (líneas con ✅) y del historial de git qué trajo cada versión.
Uso: notas.py REPO SALIDA.json VERSION "Resumen de esta versión" """
import sys,re,json,subprocess,datetime
R,O,V,N=sys.argv[1:5]; MES='ene feb mar abr may jun jul ago sep oct nov dic'.split()
def fecha(d): return f'{d.day} {MES[d.month-1]}'
git={}
for l in subprocess.run(['git','-C',R,'log','--format=%at|%s'],capture_output=True,text=True).stdout.splitlines():
    t,s=l.split('|',1); m=re.match(r'(?:Capa )?v?(\d+\.\d+): (.+)',s)
    if m and m[1] not in git: git[m[1]]=(fecha(datetime.datetime.fromtimestamp(int(t),datetime.timezone(datetime.timedelta(hours=-6)))),m[2])
git[V]=(fecha(datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=-6)))),N)
def limpia(s):
    s=re.sub(r'\s*\*\([^)]*\)\*',lambda m:'',s); s=re.sub(r'\[([^]]*)\]\([^)]*\)',r'\1',s); s=re.sub(r'[*`]','',s).strip()
    return s
def clase(s):
    b=s.lower()
    if re.match(r'(corregid|arreglad|ya no |fuera )',b) or 'ya no ' in b[:60] or 'corregid' in b[:40]: return 'arreglo'
    if re.search(r'\b(más ligero|pesa menos|menos dibujos|fps|calidad automática|suavizad|repaso|medid|mejor botín|más rápido|en lote|en vez de|se ven? mejor|mitad de triángulos)',b): return 'mejora'
    return 'nuevo'
sec={}; cur=None; entera=False
for l in open(R+'/ROADMAP.md'):
    l=l.rstrip('\n')
    m=re.match(r'#{1,2} (✅ )?(\d+\.\d+)( —| -|:) (.+)',l)
    if l.startswith('# ') or l.startswith('## '):
        cur=None
        if m:
            t=m[4]; c=re.search(r'\(capa (\d+\.\d+)\)',t); v=c[1] if c else m[2]
            entera=('✅' in l) and '❌' not in l; t=re.sub(r'\s*(✅|🔶|❌|\(capa [\d.]+\)|\(idea tuya\)|\(.*antes de la 1\.0\)|\(llega por el actualizador\))','',t).strip()
            cur=sec.setdefault(v,[t,[],m[2]])
        continue
    if cur is None: continue
    m=re.match(r'\s*- (✅ )?(.+)',l)
    if not m or '❌' in l or not (m[1] or entera): continue
    x=limpia(m[2])
    if x and not x.startswith(('Falta','Medido','No será','Por probar')) and len(x)>8: cur[1].append([clase(x),x])
vs=set(git)|{v for v,s in sec.items() if s[1]}
# en Hytale los apartados 2.x del plan llevaban otro número que la versión publicada: se juntan en una sola entrada
pub=sorted((float(v) for v in git)); sal=[]; previo=[]
for v in vs:
    s=sec.get(v); g=git.get(v)
    if g is None and s and pub and len(sys.argv)>5 and float(v)>=2.0: previo+=[[k,x] for k,x in s[1]]; continue
    n={'v':v,'f':g[0] if g else '','t':s[0] if s and s[0] else '','r':g[1] if g else '','l':s[1] if s else []}
    n['r']=n['r'][:1].upper()+n['r'][1:]
    if n['t']==n['r']: n['r']=''
    sal.append(n)
sal.sort(key=lambda n:-float(n['v']))
if previo: sal.insert(next(i for i,n in enumerate(sal) if float(n['v'])<2.0),{'v':sys.argv[5],'f':'','t':sys.argv[6],'r':'','l':previo})
json.dump(sal,open(O,'w'),ensure_ascii=False,separators=(',',':'))
print(len(sal),'versiones,',sum(len(n['l']) for n in sal),'cambios')
