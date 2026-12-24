# Conversor general: arma criaturas de Veloren (GPL-3.0) a partir de sus tablas. Uso: criaturas.py VELOREN [id...]
import sys,re,os,json,struct,math,zlib
import numpy as np
R=sys.argv[1]; V=R+'/assets/voxygen/voxel/'; AN=os.path.join(R,'..','anim'); AQ=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(AQ,'..','modelos')
# ---------- lectura ----------
_c={}
def vox(p,idx=0):
    if (p,idx) in _c: return _c[p,idx]
    d=open(V+p.replace('.','/')+'.vox','rb').read(); assert d[:4]==b'VOX ',p
    i=20; S=[];X=[]; pal=None
    while i<len(d):
        k=d[i:i+4]; n,_=struct.unpack('<II',d[i+4:i+12]); b=d[i+12:i+12+n]; i+=12+n
        if k==b'SIZE': S.append(struct.unpack('<3I',b))
        elif k==b'XYZI': X.append(np.frombuffer(b[4:],np.uint8).reshape(-1,4))
        elif k==b'RGBA': pal=np.frombuffer(b,np.uint8).reshape(-1,4)
    _c[p,idx]=(S[idx],{(int(a),int(b),int(c)):tuple(int(q) for q in pal[int(e)-1][:3]) for a,b,c,e in X[idx]}); return _c[p,idx]
def attrs(tipo,esp):
    s=open(f'{AN}/{tipo}.rs').read(); s=s[s.index("for SkeletonAttr {"):]; r={}
    for m in re.finditer(r'(\w+): match \(body\.species, body\.body_type\) \{(.*?)\n            \}',s,re.S):
        for l in m.group(2).split('\n'):
            q=re.match(r'\s*\((\w+), (?:_|Male)\) => \(?([-\d., ]+)\)?,?\s*$',l)
            if q and q.group(1)==esp: r[m.group(1)]=[float(v) for v in q.group(2).strip(', ').split(',')]
    return r
def tabla(tipo,cual,esp):
    s=open(f'{V}{tipo}_{cual}_manifest.ron').read(); i=s.index(f'({esp}, Male)'); j=s.find(', Female)',i); r={}
    for m in re.finditer(r'(\w+): \(\s*offset: \(([^)]*)\),\s*(?:central|lateral): \("([^"]+)"(?:, (\w+))?\),?\s*(?:model_index: (\d+))?',s[i:j if j>0 else None]):
        r[m.group(1)]=([float(q) for q in m.group(2).split(',')],m.group(3),m.group(4),int(m.group(5) or 0))
    return r
# ---------- esqueletos: hueso -> (padre, atributo, lado, grupo) ; grupo: p0/p1 pata, a ala, b brazo, - nada ----------
def patas4(f,b,pf,pb): return {f+'l':(pf,'feet_f',-1,'p0'),f+'r':(pf,'feet_f',1,'p1'),b+'l':(pb,'feet_b',-1,'p1'),b+'r':(pb,'feet_b',1,'p0')}
EB={
'quadruped_small':{'chest':(0,'chest',0,'-'),'head':('chest','head',0,'-'),'tail':('chest','tail',0,'-'),'left_front':('chest','feet_f',-1,'p0'),'right_front':('chest','feet_f',1,'p1'),'left_back':('chest','feet_b',-1,'p1'),'right_back':('chest','feet_b',1,'p0')},
'quadruped_medium':{'torso_front':(0,'torso_front',0,'-'),'torso_back':('torso_front','torso_back',0,'-'),'neck':('torso_front','neck',0,'-'),'head':('neck','head',0,'-'),'jaw':('head','jaw',0,'-'),'ears':('head','ears',0,'-'),'tail':('torso_back','tail',0,'-'),
 'leg_fl':('torso_front','leg_f',-1,'p0'),'leg_fr':('torso_front','leg_f',1,'p1'),'leg_bl':('torso_back','leg_b',-1,'p1'),'leg_br':('torso_back','leg_b',1,'p0'),
 'foot_fl':('leg_fl','feet_f',-1,'p0'),'foot_fr':('leg_fr','feet_f',1,'p1'),'foot_bl':('leg_bl','feet_b',-1,'p1'),'foot_br':('leg_br','feet_b',1,'p0')},
'quadruped_low':{'chest':(0,'chest',0,'-'),'tail_front':('chest','tail_front',0,'-'),'tail_rear':('tail_front','tail_rear',0,'-'),'lower':('chest','head_lower',0,'-'),'upper':('lower','head_upper',0,'-'),'jaw':('upper','jaw',0,'-'),
 'front_left':('chest','feet_f',-1,'p0'),'front_right':('chest','feet_f',1,'p1'),'back_left':('chest','feet_b',-1,'p1'),'back_right':('chest','feet_b',1,'p0')},
'bird_medium':{'chest':(0,'chest',0,'-'),'head':('chest','head',0,'-'),'tail':('chest','tail',0,'-'),'wing_in_l':('chest','wing_in',-1,'a'),'wing_in_r':('chest','wing_in',1,'a'),'wing_out_l':('wing_in_l','wing_out',-1,'a'),'wing_out_r':('wing_in_r','wing_out',1,'a'),'leg_l':(0,'leg',-1,'-'),'leg_r':(0,'leg',1,'-')},
'bird_large':{'chest':(0,'chest',0,'-'),'neck':('chest','neck',0,'-'),'head':('neck','head',0,'-'),'beak':('head','beak',0,'-'),'tail_front':('chest','tail_front',0,'-'),'tail_rear':('tail_front','tail_rear',0,'-'),
 'wing_in_l':('chest','wing_in',-1,'a'),'wing_in_r':('chest','wing_in',1,'a'),'wing_mid_l':('wing_in_l','wing_mid',-1,'a'),'wing_mid_r':('wing_in_r','wing_mid',1,'a'),'wing_out_l':('wing_mid_l','wing_out',-1,'a'),'wing_out_r':('wing_mid_r','wing_out',1,'a'),
 'leg_l':(0,'leg',-1,'-'),'leg_r':(0,'leg',1,'-'),'foot_l':('leg_l','foot',-1,'-'),'foot_r':('leg_r','foot',1,'-')},
'biped_large':{'torso_upper':(0,'upper_torso',0,'-'),'torso_lower':('torso_upper','lower_torso',0,'-'),'head':('torso_upper','head',0,'-'),'jaw':('head','jaw',0,'-'),'tail':('torso_lower','tail',0,'-'),
 'shoulder_l':('torso_upper','shoulder',-1,'b1'),'shoulder_r':('torso_upper','shoulder',1,'b0'),'hand_l':('torso_upper','hand',-1,'b1'),'hand_r':('torso_upper','hand',1,'b0'),'leg_l':('torso_lower','leg',-1,'p0'),'leg_r':('torso_lower','leg',1,'p1'),'foot_l':('torso_lower','foot',-1,'p0'),'foot_r':('torso_lower','foot',1,'p1')},
'biped_small':{'chest':(0,'chest',0,'-'),'head':('chest','head',0,'-'),'pants':('chest','pants',0,'-'),'tail':('pants','tail',0,'-'),'hand_l':('chest','hand',-1,'-'),'hand_r':('chest','hand',1,'-'),'foot_l':(0,'foot',-1,'p0'),'foot_r':(0,'foot',1,'p1'),'main':('hand_r',None,0,'-')},
'golem':{'torso_upper':(0,'upper_torso',0,'-'),'torso_lower':('torso_upper','lower_torso',0,'-'),'head':('torso_upper','head',0,'-'),'jaw':('head','jaw',0,'-'),
 'shoulder_l':('torso_upper','shoulder',-1,'b1'),'shoulder_r':('torso_upper','shoulder',1,'b0'),'hand_l':('shoulder_l','hand',-1,'b1'),'hand_r':('shoulder_r','hand',1,'b0'),'leg_l':('torso_lower','leg',-1,'p0'),'leg_r':('torso_lower','leg',1,'p1'),'foot_l':('leg_l','foot',-1,'p0'),'foot_r':('leg_r','foot',1,'p1')},
'theropod':{'chest_front':(0,'chest_front',0,'-'),'neck':('chest_front','neck',0,'-'),'head':('neck','head',0,'-'),'jaw':('head','jaw',0,'-'),'chest_back':('chest_front','chest_back',0,'-'),'tail_front':('chest_back','tail_front',0,'-'),'tail_back':('tail_front','tail_back',0,'-'),
 'hand_l':('chest_front','hand',-1,'-'),'hand_r':('chest_front','hand',1,'-'),'leg_l':('chest_back','leg',-1,'p0'),'leg_r':('chest_back','leg',1,'p1'),'foot_l':('leg_l','foot',-1,'p0'),'foot_r':('leg_r','foot',1,'p1')},
'dragon':{'chest_front':(0,'chest_front',0,'-'),'chest_rear':('chest_front','chest_rear',0,'-'),'lower':('chest_front','head_lower',0,'-'),'upper':('lower','head_upper',0,'-'),'jaw':('upper','jaw',0,'-'),'tail_front':('chest_rear','tail_front',0,'-'),'tail_rear':('tail_front','tail_rear',0,'-'),
 'wing_in_l':('chest_front','wing_in',-1,'a'),'wing_in_r':('chest_front','wing_in',1,'a'),'wing_out_l':('wing_in_l','wing_out',-1,'a'),'wing_out_r':('wing_in_r','wing_out',1,'a'),**patas4('foot_f','foot_b','chest_front','chest_rear')},
'arthropod':{'chest':(0,'chest',0,'-'),'head':('chest','head',0,'-'),'mandible_l':('head','mandible',-1,'-'),'mandible_r':('head','mandible',1,'-'),'wing_fl':('chest','wing_f',-1,'w'),'wing_fr':('chest','wing_f',1,'w'),'wing_bl':('chest','wing_b',-1,'w'),'wing_br':('chest','wing_b',1,'w'),
 'leg_fl':('chest','leg_f',-1,'p0',0),'leg_fr':('chest','leg_f',1,'p1',0),'leg_fcl':('chest','leg_fc',-1,'p1',1),'leg_fcr':('chest','leg_fc',1,'p0',1),'leg_bcl':('chest','leg_bc',-1,'p0',2),'leg_bcr':('chest','leg_bc',1,'p1',2),'leg_bl':('chest','leg_b',-1,'p1',3),'leg_br':('chest','leg_b',1,'p0',3)},
'crustacean':{'chest':(0,'chest',0,'-'),'tail_f':('chest',None,0,'-'),'tail_b':('chest',None,0,'-'),'arm_l':('chest',None,0,'-'),'arm_r':('chest',None,0,'-'),'pincer_l0':('arm_l',None,0,'-'),'pincer_l1':('pincer_l0',None,0,'-'),'pincer_r0':('arm_r',None,0,'-'),'pincer_r1':('pincer_r0',None,0,'-'),
 'leg_fl':('chest','leg_f',-1,'p0',0),'leg_fr':('chest','leg_f',1,'p1',0),'leg_cl':('chest','leg_c',-1,'p1',1),'leg_cr':('chest','leg_c',1,'p0',1),'leg_bl':('chest','leg_b',-1,'p0',2),'leg_br':('chest','leg_b',1,'p1',2)},
}
# ---------- malla: une caras vecinas del mismo color ----------
def caras(v):
    r=[]
    for ax in range(3):
        a,b=[i for i in range(3) if i!=ax]
        for s in (1,-1):
            capas={}
            for p,c in v.items():
                q=list(p); q[ax]+=s
                if tuple(q) not in v: capas.setdefault(p[ax],{})[(p[a],p[b])]=c
            for k,m in capas.items():
                for (x,y) in sorted(m):
                    if (x,y) not in m: continue
                    c=m[x,y]; w=1
                    while m.get((x,y+w))==c: w+=1
                    h=1
                    while all(m.get((x+h,y+j))==c for j in range(w)): h+=1
                    for i in range(h):
                        for j in range(w): del m[x+i,y+j]
                    o=[0,0,0]; o[ax]=k+(s>0); o[a]=x; o[b]=y
                    e1=[0,0,0]; e1[a]=h; e2=[0,0,0]; e2[b]=w
                    n=[0,0,0]; n[ax]=s
                    r.append((np.array(o,float),np.array(e1,float),np.array(e2,float),np.array(n,float),c))
    return r
def gruesa(v):      # junta cubos de 2x2x2: la versión para multitudes
    import collections; g=collections.defaultdict(list)
    for (x,y,z),c in v.items(): g[x//2,y//2,z//2].append(c)
    m={k:collections.Counter(l).most_common(1)[0][0] for k,l in g.items() if len(l)>=2}
    return m or {k:l[0] for k,l in g.items()}
# hueso de esta tabla -> hueso de la animación de Veloren
HUESO={'left_front':'leg_fl','right_front':'leg_fr','left_back':'leg_bl','right_back':'leg_br','lower':'head_c_lower','upper':'head_c_upper','front_left':'foot_fl','front_right':'foot_fr','back_left':'foot_bl','back_right':'foot_br','torso_upper':'upper_torso','torso_lower':'lower_torso'}
HUESOS={}
def orden(tipo):
    if tipo not in HUESOS:
        m=open(f'{R}/../cod/v/voxygen/anim/src/{tipo}/mod.rs').read(); HUESOS[tipo]=re.findall(r'^\s*\+ (\w+)',m[m.index('skeleton_impls!('):m.index('});')],re.M)
    return HUESOS[tipo]
def indice(tipo,b):
    l=orden(tipo)
    if tipo=='quadruped_low' and b=='jaw': b='jaw_c'
    if tipo=='dragon' and b in('upper','lower'): return l.index('head_'+b)
    return l.index(HUESO.get(b,b)) if HUESO.get(b,b) in l else l.index(b)
REPOSO={}
GALOPE='tigre sabueso leopardo akhlut lobo hiena lobo_hielo antilope'.split()
def fase(id_,tipo,b,g):   # momento del paso de cada pata, en medias vueltas (0 a 2)
    if g[0]!='p': return {'b0':0.,'b1':1.}.get(g,.5)
    base=float(g[1]); q=b.replace('foot_','').replace('leg_','')
    iz=q.startswith('left') or q.endswith('l') or q.endswith('_left'); de='front' in b or q[0]=='f'
    if id_ in GALOPE: return {(1,0):0.,(0,0):.3,(1,1):.95,(0,1):1.25}[(int(iz),int(de))]
    if tipo=='quadruped_low': return {(1,0):0.,(1,1):.5,(0,0):1.,(0,1):1.5}[(int(iz),int(de))]
    if tipo in('quadruped_medium','quadruped_small'): return base+(.18 if de else 0.)
    if tipo in('arthropod','crustacean'): return base+.22*{'f':0,'fc':1,'c':1,'bc':2,'b':3}[q[:-1]]
    return base
def escribe(nombre,V_,N,C,U):
    C=np.array(C,'<f4'); C[:,:3]=np.minimum(C[:,:3]*1.35+0.03,1.0)
    U=np.array(U,'<f4'); b=b''.join(np.array(a,'<f4').tobytes() for a in (V_,N,C,U[:,:2],U[:,2:]))
    with open(f'{OUT}/{nombre}.malla.res.bin','wb') as h: h.write(struct.pack('<II',len(V_),len(b))+zlib.compress(b,9))
def pequeno(pie,arma):   # los bípedos pequeños van vestidos: pieza a pieza, según su equipo
    r={}
    for h,l in (('head','head'),('chest','chest'),('pants','pants'),('tail','tail'),('hand','hand'),('foot','foot')):
        t=open(f'{V}biped_small_armor_{h}_manifest.ron').read(); i=t.find(f'"common.items.npc_armor.biped_small.{pie.replace("*",h)}"')
        if i<0: continue
        q=[(re.findall(r'[-\d.]+',b),a) for a,b in re.findall(r'vox_spec: \("([^"]+)", \(([^)]*)\)',t[i:i+700])]; q=[([float(x) for x in b],a) for b,a in q]
        if h in('hand','foot'): r[h+'_l']=(*q[0],'true',0); r[h+'_r']=(*q[1],'false',0)
        else: r[h]=(*q[0],None,0)
    if arma:
        t=open(f'{V}biped_weapon_manifest.ron').read(); i=t.index(f'"common.items.npc_weapons.{arma}"'); a,b=re.search(r'vox_spec: \("([^"]+)", \(([^)]*)\)',t[i:]).groups(); r['main']=([float(x) for x in b.split(',')],a,None,0)
    return r
def criatura(id_,tipo,esp,alto,vuelo=0.0,simple=False):
    A=attrs(tipo,esp); T={}
    if tipo=='biped_small': pie,arma,vuelo=vuelo[0],vuelo[1],vuelo[2] if len(vuelo)>2 else 0.0; T=pequeno(pie,arma)
    else:
        for c in ('central','lateral'): T.update(tabla(tipo,c,esp))
    E=EB[tipo]; pos={}
    def P(b):
        if b==0: return np.zeros(3)
        if b in pos: return pos[b]
        d=E[b]; at=A.get(d[1]) if d[1] else None
        if at is None: q=np.zeros(3)
        elif len(at)==2: q=np.array([0,at[0],at[1]])
        else: q=np.array([at[0]*(d[2] or 1),at[1],at[2]])
        pos[b]=P(d[0])+q; return pos[b]
    Q=[]
    for b,d in E.items():
        if b not in T or T[b][1]=='armor.empty': continue
        off,f,fl,idx=T[b]; sz,v=vox(f,idx)
        izq=d[2]<0
        mir=(fl=='true') if fl else (izq and re.search(r'(_|f|b|c)r$|_r$|right',f) is not None)
        if mir: v={(sz[0]-1-x,y,z):c for (x,y,z),c in v.items()}
        ang=0.0
        if len(d)>4 and 'leg_ori' in A: ang=A['leg_ori'][d[4]]*(-1 if d[2]>0 else 1)
        cs=[(o*2,e1*2,e2*2,n,c) for o,e1,e2,n,c in caras(gruesa(v))] if simple else caras(v)
        Q.append((b,d,np.array(off),P(b),cs,ang))
    # medida
    pts=[]
    for b,d,off,p,cs,ang in Q:
        if b=='main': continue
        for o,e1,e2,n,c in cs: pts+= [o+off+p,o+e1+e2+off+p]
    pts=np.array(pts); mn,mx=pts.min(0),pts.max(0); esc=alto/(mx[2]-mn[2]); cy=0.0
    tr=[P(b)[1] for b in E if d and b in ('chest','torso_front','torso_upper','chest_front')]; cy=tr[0] if tr else 0
    VV=[];N=[];C=[];U=[]
    if not simple: REPOSO[id_]=dict(tipo=tipo,esp=esp,esc=esc,cy=float(cy),mz=float(mn[2]),vuelo=vuelo,h={indice(tipo,b):[*map(float,p),ang] for b,d,off,p,cs,ang in Q})
    for b,d,off,p,cs,ang in Q:
        ih=indice(tipo,b); g=d[3]; ca,sa=math.cos(ang),math.sin(ang); H=(p[2]-mn[2])*esc
        if b.startswith('foot') and d[0]!=0 and d[0] not in ('chest','chest_front','chest_rear') and not (tipo in('biped_large',)): H=(P(d[0])[2]-mn[2])*esc
        if tipo=='biped_large' and b.startswith('foot'): H=(P('leg_'+b[-1])[2]-mn[2])*esc
        if g in('b0','b1'): H=(P('shoulder_'+b[-1])[2]-mn[2])*esc
        st=fase(id_,tipo,b,g); sw={'p':1.,'b':.55}.get(g[0],0.)
        al=1.0 if g in('a','w') else 0.0
        for o,e1,e2,n,c in cs:
            q=[o,o+e1,o+e1+e2,o+e2]
            if np.dot(np.cross(e1,e2),n)>0: q=q[::-1]
            col=[(x/255)**2.2 for x in c]
            def rot(w): return np.array([ca*w[0]-sa*w[1],sa*w[0]+ca*w[1],w[2]])
            q=[(rot(k+off)+p-np.array([0,cy,mn[2]]))*esc for k in q]; n2=rot(n)
            for j in (0,1,2,0,2,3):
                x,y,z=q[j]; VV.append((x,z+vuelo,-y)); N.append((n2[0],n2[2],-n2[1])); C.append((*col,0.)); U.append((ih+.25,sw,al*abs(x),max(H,.05)+vuelo))
    escribe(('l_' if simple else '')+id_,VV,N,C,U); W=np.array(VV)
    return dict(tri=len(VV)//3,min=W.min(0).round(2).tolist(),max=W.max(0).round(2).tolist(),piezas=len(Q))
SOLO='segador strigoi general_barro gigante_hielo desuellamentes obispo_mar guardatumbas maestra_forja sin_cabeza caudillo hidra guiverno_nube dagon gato zorro perro ajolote conejo ardilla quokka tortuga caballo oso corredor guiverno_hielo guiverno_fuego fenix dragon heredera mariscal mente_mayor obispo_mayor viuda_reina ascua_madre'.split()   # no salen en multitud
LISTA=json.load(open(os.path.join(AQ,'criaturas.json')))
if __name__=='__main__':
    info={}
    for id_,(tipo,esp,alto,*r) in LISTA.items():
        if len(sys.argv)>2 and id_ not in sys.argv[2:]: continue
        try:
            info[id_]=criatura(id_,tipo,esp,alto,*r)
            if id_ not in SOLO: info[id_]['simple']=criatura(id_,tipo,esp,alto,*(r or [0.0]),True)['tri']
            print(id_,info[id_]['tri'],info[id_].get('simple'),end=' ')
        except Exception as e: print('!!',id_,esp,type(e).__name__,e)
    json.dump(REPOSO,open('/tmp/reposo.json','w'))
