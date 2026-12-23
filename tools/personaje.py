# Piezas del personaje (Veloren, GPL-3.0): cabezas, pelo, barba, ojos, accesorios, sombreros y ropa, cada una suelta y teñible.
# Uso: personaje.py VELOREN   →  modelos/q_*.malla.res.bin y scripts/piezas.gd
import sys,re,os,json,glob,collections
sys.argv=sys.argv[:2]
import heroe as H, numpy as np
K=H.K; V=H.V; P=H.P; ES=H.ES; CH=H.CH; CUE=H.CUE; TOR=H.TOR; CAD=H.CAD; CAP=H.CAP
for f in glob.glob(K.OUT+'/q_*'): os.remove(f)
def emite(n,v,off,pos,esc,mats=None):
    VV=[];N=[];C=[];U=[]
    # se mezclan color y material para no unir caras de materiales distintos
    vv={p:(c,mats.get(p,0) if mats else 0) for p,c in v.items()}
    for o,e1,e2,nn,(c,m) in K.caras(vv):
        q=[o,o+e1,o+e1+e2,o+e2]
        if np.dot(np.cross(e1,e2),nn)>0:q=q[::-1]
        for j in (0,1,2,0,2,3):
            x,y,z=((q[j]+off)*esc+pos)*ES; VV.append((x,z,-y)); N.append((nn[0],nn[2],-nn[1])); C.append((*[(k/255)**2.2 for k in c],0.)); U.append((m,0,0,.5))
    if not VV: return False
    K.escribe('q_'+n,VV,N,C,U); return True
def cubos(f,idx=0): return {(x,y,z):(c,e) for x,y,z,e,c in H.crudo(f,idx)[1]}
s=open(V+'humanoid_head_manifest.ron').read()
ESP=['Human','Elf','Dwarf','Orc','Danari','Draugr']; SEX=['Male','Female']
R={'cabeza':{}, 'pelo':[], 'barba':[], 'ojos':{}, 'acc':[]}
MAT={1:1,2:2,3:3,4:4,5:5,6:6,8:0}
HP=CH+P(0,-2,9.5)-CUE; HE=.9
blo={}
for m in re.finditer(r'\((\w+), (Male|Female)\): \((.*?)\n    \)',s,re.S): blo[m.group(1),m.group(2)]=m.group(3)
def lista(b,k):
    i=b.index(k+': ['); t=b[i:]; d=0
    for j,ch in enumerate(t):
        if ch=='[': d+=1
        if ch==']':
            d-=1
            if d==0: break
    return [(a,[float(q) for q in o.split(',')]) for a,o in re.findall(r'\("([^"]+)", \(([^)]*)\)\)',t[:j])]
def trozo(n,f,desp,off,pelo=False,limpia=None):
    c=cubos(f)
    if limpia: c={p:q for p,q in c.items() if limpia(p,q)}
    return emite(n,{p:q[0] for p,q in c.items()},P(*off)+P(*desp),HP,HE,{p:(2 if pelo else MAT.get(q[1],0)) for p,q in c.items()})
vist=set()
for i,e in enumerate(ESP):
    for j,x in enumerate(SEX):
        b=blo[e,x]; off=[float(q) for q in re.search(r'offset: \(([^)]*)\)',b).group(1).split(',')]
        h=re.search(r'head: \("([^"]+)", \(([^)]*)\)',b); trozo(f'cab_{i}{j}',h.group(1),[float(q) for q in h.group(2).split(',')],off)
        k=f'{i}{j}'; R['ojos'][k]=[]
        for n,(f,o) in enumerate(lista(b,'eyes')):
            if trozo(f'ojo_{k}_{n}',f,o,off): R['ojos'][k].append(f'{k}_{n}')
        for tipo in ('hair','beard','accessory'):
            for n,(f,o) in enumerate(lista(b,tipo)):
                ab=tuple(np.add(off,o))
                if (f,ab) in vist: continue
                vist.add((f,ab)); nom={'hair':'pelo','beard':'barba','accessory':'acc'}[tipo]
                if tipo=='hair' and f in {q[0] for q in vist if q!=(f,ab)}: continue
                if trozo(f'{nom}_{k}_{n}',f,o,off,tipo!='accessory'): R[nom].append(f'{k}_{n}')
# sombreros: la posición cambia según la cabeza
t=open(V+'humanoid_armor_head_manifest.ron').read(); som=collections.OrderedDict()
for m in re.finditer(r'\((\w+), (Male|Female), "([^"]+)"\): \(\s*vox_spec: \("([^"]+)", \(([^)]*)\)(?:, (\d+))?\),\s*color: ([^\n]*)',t):
    e,x,it,f,o,ix,col=m.groups(); f0=f; n=it.split('head.')[-1].split('.')[-1] if 'head.' in it else it.split('.')[-1]
    if 'exclamation' in f or 'empty' in f or e not in ESP: continue
    som.setdefault(n,{'f':f,'i':int(ix or 0),'o':{},'c':col})['o'][f'{ESP.index(e)}{SEX.index(x)}']=([float(q) for q in o.split(',')],f)
sombreros={}; huecos={}; HUECO=(17,)
for n,q in som.items():
    k0='01' if '01' in q['o'] else list(q['o'])[0]; o0,f=q['o'][k0]
    g=re.search(r'\((\d+), (\d+), (\d+)\)',q['c']); c=cubos(f,q['i'])
    hu=np.array([p for p,a in c.items() if a[1] in HUECO] or [(0,0,0)]); c={p:a for p,a in c.items() if a[1] not in HUECO}
    v={p:(H.tinte(a[0],tuple(int(z) for z in g.groups())) if g else a[0]) for p,a in c.items()}
    base=[float(z) for z in re.search(r'offset: \(([^)]*)\)',blo[ESP[int(k0[0])],SEX[int(k0[1])]]).group(1).split(',')]
    if not emite('sombrero_'+n,v,P(*o0)+P(*base),HP,HE): continue
    if len(hu)>1:
        a=((hu.min(0)+P(*o0)+P(*base))*HE+HP)*ES; b=((hu.max(0)+1+P(*o0)+P(*base))*HE+HP)*ES
        huecos[n]=[round(float(z),3) for z in (a[0],a[2],-b[1],b[0]-a[0],b[2]-a[2],b[1]-a[1])]
    d={}
    for k,(o,_) in q['o'].items():
        bb=[float(z) for z in re.search(r'offset: \(([^)]*)\)',blo[ESP[int(k[0])],SEX[int(k[1])]]).group(1).split(',')]
        w=(P(*o)+P(*bb)-P(*o0)-P(*base))*HE*ES; d[k]=[round(float(w[0]),3),round(float(w[2]),3),round(float(-w[1]),3)]
    sombreros[n]=d
R['sombrero']=sorted(sombreros)
# ropa
def items(h): return sorted(set(re.findall(r'"(common\.items[^"]+)": \(',open(f'{V}humanoid_armor_{h}_manifest.ron').read())))
def corto(it): return re.sub(r'\W+','_',re.sub(r'^common\.items\.|armor\.|\.(chest|pants|foot|hand|belt|shoulder|back)\b','',it))
HU={'chest':('pecho',[('',None,CH-TOR,1.01,False)]),'pants':('pantalon',[('',None,CH+P(0,0,-5)-CAD,1,False)]),'belt':('cinturon',[('',None,CH+P(0,0,-2)-CAD,1.02,False)]),
 'foot':('botas',[('i',None,P(0,0,0),1,True),('d',None,P(0,0,0),1,False)]),'hand':('guantes',[('i','left',P(0,0,0),1.04,False),('d','right',P(0,0,0),1.04,False)]),
 'shoulder':('hombreras',[('i','left',CH+P(-5,0,5)-TOR,1.1,False),('d','right',CH+P(5,0,5)-TOR,1.1,False)]),'back':('espalda',None)}
for h,(n,partes) in HU.items():
    R[n]=[]; ya={}
    for it in items(h):
        if re.search(r'debug|admin|velorite_mage|test',it): continue
        try:
            f,off,idx,gris=H.pieza(h,it,'left' if h in('hand','shoulder') else None)
            if 'empty' in f or (f,idx,gris) in ya: continue
            ya[f,idx,gris]=1; k=corto(it)
            if h=='back':
                v,o=H.ropa('back',it)
                if min(p[2] for p in v)+o[2]<-24: continue
                a={p:c for p,c in v.items() if p[2]+o[2]>=-5.5}; b={p:c for p,c in v.items() if p[2]+o[2]<-5.5}
                emite(f'espalda_{k}_a',a,o,P(0,0,0),1.02)
                emite(f'espalda_{k}_b',b,o-P(0,0,-5.5),P(0,0,0),1.0)
            else:
                for suf,lado,pos,esc,flip in partes:
                    v,o=H.ropa(h,it,lado,None,flip); emite(f'{n}_{k}{"_"+suf if suf else ""}',v,o,pos,esc)
            R[n].append(k)
        except Exception as x: print('!!',h,it,type(x).__name__,x)
sz=sum(os.path.getsize(f) for f in glob.glob(K.OUT+'/q_*'))
for k,v in R.items(): print(k,len(v) if isinstance(v,list) else {a:len(b) for a,b in v.items()})
print(len(glob.glob(K.OUT+'/q_*')),'mallas',sz//1024,'KB')
js=lambda v: json.dumps(v,ensure_ascii=False)
open(os.path.join(K.AQ,'..','scripts','piezas.gd'),'w').write('class_name Piezas\nextends RefCounted\n## Generado por tools/personaje.py: qué piezas hay para vestir y peinar al personaje. Cabeza = complexión (0-5) y cuerpo (0-1)\n\n'
 +''.join(f'const {k.upper()} := {js(v)}\n' for k,v in R.items() if k!='cabeza')+f'const HUECO := {js(huecos)}\n'+f'const SOMBRERO_POS := {js(sombreros)}\n')
