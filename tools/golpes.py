"""Graba las animaciones de personaje de Veloren (GPL 3.0) ejecutando su propio código y las deja en modelos/golpes_d.bin
Uso: golpes.py EJECUTABLE_graba CARPETA_veloren   (el grabador está en tools/graba; copia allí character/, lib.rs, vek.rs y util.rs)"""
import sys, re, os, json, subprocess, numpy as np
G, V = sys.argv[1:3]
S = 'common.abilities.'
# clip: herramienta, manos, tipo, habilidad, acción, acciones
C = {}
def c(n, h, m, k, a, i=0, t=1): C[n] = (h, m, k, a, i, t)
for h, l in {'sword': '12', 'axe': '12', 'hammer': '12', 'bow': '2', 'staff': '2', 'sceptre': '2'}.items():
    for m in l: C[f'pose_{h}{m}'] = (h, m, 'wield', '', 0, 1)
for m in '12':
    c(f'tajo_a{m}', 'sword', m, 'multi', 'sword.basic_double_slash', 0, 2); c(f'tajo_b{m}', 'sword', m, 'multi', 'sword.basic_double_slash', 1, 2)
    for n, a in {'media': 'basic_crescent_slash', 'caida': 'basic_fell_strike', 'espeto': 'basic_skewer', 'cascada': 'basic_cascade', 'barrido': 'heavy_sweep', 'pomo': 'heavy_pommel_strike', 'finta': 'agile_feint', 'tajada': 'crippling_gouge', 'corva': 'crippling_hamstring', 'sangre': 'crippling_bloody_gash', 'destripa': 'crippling_eviscerate', 'cielo': 'cleaving_sky_splitter', 'torbellino': 'cleaving_whirlwind_slice', 'rafaga': 'agile_flurry', 'saque': 'agile_quick_draw'}.items(): c(f'{n}{m}', 'sword', m, 'multi', 'sword.' + a)
    for i in range(2): c(f'cruz_{"ab"[i]}{m}', 'sword', m, 'multi', 'sword.basic_cross_cut', i, 2)
    for i in range(4): c(f'cien_{i}{m}', 'sword', m, 'multi', 'sword.agile_hundred_cuts', i, 4)
    for n, a in {'punta': 'basic_thrust', 'poderoso': 'basic_mighty_strike', 'losa': 'heavy_slam', 'espiral': 'cleaving_spiral_slash', 'tierra': 'cleaving_earth_splitter', 'pilar': 'heavy_pillar_thrust', 'contra': 'defensive_counter', 'respuesta': 'defensive_riposte', 'firme': 'defensive_stalwart_sword', 'danza': 'agile_dancing_edge', 'desvio': 'defensive_deflect', 'guarda_e': 'basic_guard'}.items(): c(f'{n}{m}', 'sword', m, 'basic', 'sword.' + a)
    for n, a in {'mazazo': 'solid_smash', 'reves': 'scornful_swipe', 'brecha': 'breach', 'clavo': 'pile_driver', 'ancho': 'wide_wallop', 'pulmon': 'lung_pummel', 'yelmo': 'helm_crusher', 'temblor': 'tremor', 'muralla': 'rampart', 'tenaz': 'tenacity'}.items(): c(f'{n}{m}', 'hammer', m, 'basic', 'hammer.' + a)
for i in range(3): c(f'hacha_{"abc"[i]}2', 'axe', '2', 'multi', 'axe.triple_chop', i, 3)
for n, a in {'brutal': 'brutal_swing', 'marea': 'rising_tide', 'rastrillo': 'rake', 'craneo': 'skull_bash', 'fiera': 'fierce_raze'}.items(): c(n + '2', 'axe', '2', 'multi', 'axe.' + a)
for n, a in {'hendir': 'cleave', 'ejecuta': 'execute', 'vortice': 'maelstrom', 'lacera': 'lacerate', 'berserk': 'berserk', 'guarda_h': 'basic_guard'}.items(): c(n + '2', 'axe', '2', 'basic', 'axe.' + a)
for n, a in {'trueno': 'thunderclap', 'terremoto': 'earthshaker', 'juicio': 'judgement', 'sismo': 'seismic_shock', 'guarda_m': 'basic_guard'}.items(): c(n + '2', 'hammer', '2', 'basic', 'hammer.' + a)
for n, a in {'vigor': 'vigorous_bash', 'tempestad': 'iron_tempest'}.items(): c(n + '2', 'hammer', '2', 'multi', 'hammer.' + a)
for n, a in {'flecha': 'arrow_shot', 'flechon': 'broadhead', 'salva': 'barrage', 'pesada': 'heavy_nock', 'lluvia': 'death_volley', 'estaca': 'thorn_stake', 'agil': 'foothold'}.items(): c(n + '2', 'bow', '2', 'basic', 'bow.' + a)
for n, a in {'bola': 'firebomb', 'onda': 'fireshockwave', 'soplete': 'flamethrower', 'aliento': 'fire_breath', 'manto': 'flame_cloak'}.items(): c(n + '2', 'staff', '2', 'basic', 'staff.' + a)
c('pira2', 'staff', '2', 'multi', 'staff.pyroclasm')
for n, a in {'rayo_c': 'lifestealbeam', 'aura': 'healingaura', 'escudo_c': 'wardingaura'}.items(): c(n + '2', 'sceptre', '2', 'basic', 'sceptre.' + a)
c('escudazo1', 'shield', '1', 'multi', 'shield.singlestrike'); c('guarda1', 'shield', '1', 'basic', 'shield.basic_guard')

# gestos: clip -> (gesto, velocidad). Los de una vez llevan sus tres fases; el resto son bucles
GES = {'corre': ('corre', 5), 'anda': ('corre', 1.6), 'baila': ('baila', 0), 'sienta': ('sienta', 0), 'duerme': ('duerme', 0), 'habla': ('habla', 0), 'acaricia': ('acaricia', 0), 'monta': ('monta', 0), 'monta_c': ('monta', 8), 'trepa': ('trepa', 2), 'nada': ('nada', 4), 'flota': ('nada', 0), 'agacha': ('agacha', 2), 'planea': ('planea', 9), 'sube': ('cae', 4), 'cae': ('cae', -6),
 'aturdido': ('aturdido', 0), 'tropieza': ('tropieza', 0), 'recoge': ('recoge', 0), 'bebe': ('bebe', 0), 'lanza': ('lanza', 0), 'laud': ('lute', 0), 'flauta': ('flute', 0), 'tambor': ('wildskin_drum', 0), 'lira': ('lyre', 0)}
UNA = ('aturdido', 'tropieza', 'recoge', 'bebe', 'lanza')
for n, (g, v) in GES.items(): C[n] = ('none', '1', 'gesto', '', 0, 1)

def dur(a, i):
    p = f'{V}/assets/common/abilities/{a.replace(".", "/")}.ron'
    if not os.path.exists(p): return [0.2, 0.15, 0.3]
    s = open(p).read(); o = []
    for q in ('buildup', 'swing', 'recover'):
        l = re.findall(q + r'_duration: ([\d.]+)', s) or (re.findall(r'(?:shoot|cast|beam|charge|action)_duration: ([\d.]+)', s) if q == 'swing' else [])
        o.append(min(1.2, float(l[min(i, len(l)-1)])) if l else 0.15)
    return o
ent = ''.join(f'{n} {h} {m} {k} {S+a if a else "x"} {i} {t}\n' for n, (h, m, k, a, i, t) in C.items() if k != 'gesto') + ''.join(f'{n} none 1 gesto {g} {v}\n' for n, (g, v) in GES.items())
r = subprocess.run([G], input=ent, capture_output=True, text=True, check=True).stdout.split('\n')
A = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1.]]); Ai = A.T       # z arriba -> y arriba, frente -> -z
E = np.diag([-1, 1, 1, 1.])
# reposo de cada hueso en Veloren (voxeles): solo posición
R = {'torso': (0, 0, 8), 'cabeza': (0, -2, 17.5), 'cadera': (0, 0, 3), 'manoi': (-7, -.25, 8.5), 'manod': (7, -.25, 8.5), 'piei': (-3.4, .5, 2), 'pied': (3.4, .5, 2), 'arma': (0, 0, 0)}
O = ['torso', 'cabeza', 'cadera', 'manoi', 'manod', 'piei', 'pied', 'arma']
def quat(M):
    m = M[:3, :3] / np.linalg.norm(M[:3, :3], axis=0); t = np.trace(m)
    if t > 0: s = np.sqrt(t+1)*2; q = [(m[2,1]-m[1,2])/s, (m[0,2]-m[2,0])/s, (m[1,0]-m[0,1])/s, s/4]
    else:
        i = int(np.argmax(np.diag(m))); j, k = (i+1) % 3, (i+2) % 3; s = np.sqrt(max(1e-9, m[i,i]-m[j,j]-m[k,k]+1))*2; q = [0]*4
        q[i] = s/4; q[j] = (m[j,i]+m[i,j])/s; q[k] = (m[k,i]+m[i,k])/s; q[3] = (m[k,j]-m[j,k])/s
    return q
idx = {}; dat = []; n = 0; it = iter(r); av = []
for l in it:
    if not l.startswith('#'): continue
    _, nom, cu = l.split(); cu = int(cu); h, m, k, a, i, t = C[nom]
    arco = h == 'bow'
    for _ in range(cu):
        v = np.array(next(it).split(), float).reshape(9, 4, 3); fila = []
        for b in O:
            e = O.index(b)
            if not arco: e = {3: 4, 4: 3, 5: 6, 6: 5}.get(e, e)      # espejo: en este juego el arma va a la derecha
            M = np.eye(4); M[:3] = v[e].T
            re_ = np.array(R[O[e]], float)
            if b != 'arma': T = np.eye(4); T[:3, 3] = -re_; M = M @ T
            M = A @ M @ Ai
            if not arco: M = E @ M @ E
            if not np.isfinite(M).all(): av.append(nom); M = np.eye(4)
            fila += list(M[:3, 3]) + quat(M)
        dat.append(fila)
    if m2 := (k == 'gesto' and nom not in UNA):      # bucle: busca dónde se repite y lo deja en 24 cuadros más el de cierre
        W = np.array(dat[-cu:]); dat = dat[:-cu]
        for q in range(1, cu):
            for b in range(8):
                if np.dot(W[q, b*7+3:b*7+7], W[q-1, b*7+3:b*7+7]) < 0: W[q, b*7+3:b*7+7] *= -1
        if GES[nom][0] == 'corre': T = 100
        else:
            esc = np.tile([1/8.]*3+[1.]*4, 8); er = np.array([np.abs((W[:120] - W[x:x+120]) * esc).mean() for x in range(660)])
            T = 30 + int(np.argmin(er[30:] * (1 + np.arange(630) / 1800))); 
            if er.max() < 1e-4: T = 60
            print(nom, 'bucle', T, 'error', round(er[T] / max(er.max(), 1e-9), 3))
        x = np.arange(25) / 24 * T; i0 = np.minimum(x.astype(int), cu - 2); f = (x - i0)[:, None]; L = W[i0] * (1-f) + W[i0+1] * f
        w = np.clip((x / T - .8) / .2, 0, 1)[:, None]; w = w*w*(3-2*w); L = L * (1-w) + (L[0] + (x[:, None] - T) * (W[1] - W[0])) * w
        dat += [list(z) for z in L]; cu = 25; a = ''; idx[nom] = [n, cu, round(T * .02, 3), 0, 0]; n += cu; continue
    idx[nom] = [n, cu] + ([round(x, 3) for x in dur(a, i)] if a else [0, 0, 0]); n += cu
d = np.array(dat, np.float32); d.tofile('modelos/golpes_d.bin'); json.dump(idx, open('modelos/golpes_i.bin', 'w'))
print(len(idx), 'clips', d.shape, os.path.getsize('modelos/golpes_d.bin')//1024, 'KB; avisos', set(av))
print({k: v[2:] for k, v in idx.items() if v[2]})
