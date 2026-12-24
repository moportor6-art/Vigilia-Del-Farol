"""Graba las animaciones de criaturas de Veloren (GPL 3.0) ejecutando su código. Uso: bestias_anim.py GRABA2 (antes: criaturas.py, que deja /tmp/reposo.json)
Cada criatura: textura de (huesos*3) x 85 filas RGBA16F. Filas: reposo 0-12, paso 13-37, ataque 38-56, especial 57-75, aturdida 76-84"""
import sys, json, subprocess, zlib, struct, math, os, numpy as np
G = sys.argv[1]; RE = json.load(open('/tmp/reposo.json')); solo = sys.argv[2:]
AT = {'quadruped_medium': 'quadmedbasic.singlestrike', 'quadruped_low': 'quadlowbasic.singlestrike', 'biped_large': 'beastclaws.basic', 'golem': 'stonegolemfist.spin', 'theropod': 'x', 'arthropod': 'arthropods.hornbeetle.singlestrike', 'crustacean': 'crab.triplestrike', 'bird_medium': 'x', 'bird_large': 'x', 'quadruped_small': 'x', 'dragon': 'x'}
A = {'lobo_hielo': 'frostfang.singlestrike', 'tigre': 'quadmedquick.triplestrike', 'leopardo': 'quadmedquick.triplestrike', 'sabueso': 'quadmedquick.triplestrike', 'mamut': 'elephant.gouge', 'vibora': 'asp.singlestrike', 'tragona': 'maneater.singlestrike', 'driggle': 'driggle.bite', 'lengua': 'dwarves.snaretongue.tongue', 'madre_lodo': 'basilisk.triplestrike', 'hidra': 'hydra.multi_bite', 'aliento_blanco': 'icedrake.multi_bite', 'mordisco_roca': 'rocksnapper.triplestrike', 'mordisco_mar': 'rocksnapper.triplestrike', 'mordisco_raiz': 'rocksnapper.triplestrike',
 'yeti': 'yeti.strike', 'minotauro': 'minotaur.cripplingstrike', 'guerrero_marea': 'tidalwarrior.pincer', 'strigoi': 'vampire.strigoi.singlestrike', 'gigante_hielo': 'gigas_frost.bonk', 'gigante_fuego': 'gigas_fire.slow_slash', 'sin_cabeza': 'gigas_fire.slow_slash', 'caudillo': 'gigas_fire.fast_slash', 'segador': 'harvester.scythe', 'desuellamentes': 'wendigomagic.singlestrike', 'obispo_mar': 'wendigomagic.singlestrike', 'maestra_forja': 'husk_brute.singlestrike', 'general_barro': 'gigas_fire.vertical_strike',
 'hormigaleon': 'arthropods.antlion.singlestrike', 'arana': 'arthropods.blackwidow.singlestrike', 'tejedora': 'arthropods.tarantula.singlestrike', 'oruga_musgo': 'arthropods.crawler.singlestrike', 'oruga_arena': 'arthropods.crawler.singlestrike', 'oruga_lava': 'arthropods.crawler.singlestrike', 'gorgojo': 'arthropods.weevil.singlestrike', 'guardafaro': 'karkatha.triplestrike', 'golem_coral': 'coralgolem.spin', 'golem_madera': 'woodgolem.spin', 'arbolon': 'woodgolem.spin', 'golem_barro': 'x', 'rey_cantaro': 'x', 'guardatumbas': 'x'}
ES = {'quadruped_medium': ('salto', 'x'), 'quadruped_low': ('soplo', 'x'), 'biped_large': ('onda', 'cyclops.hammer_shockwave'), 'golem': ('onda', 'x'), 'bird_large': ('soplo', 'x'), 'theropod': ('embiste', 'x'), 'arthropod': ('salto', 'arthropods.hornbeetle.leap'), 'crustacean': ('salto', 'karkatha.leap')}
E = {**{k: ('casco', 'x') for k in ('mamut', 'ciervo', 'yak', 'alce', 'antilope', 'caballo', 'alpaca')}, 'hidra': ('cola', 'hydra.tail_swipe'), 'tortugon': ('onda', 'x'), 'dagon': ('onda', 'x'), 'yeti': ('onda', 'yeti.icespikes'), 'gigante_hielo': ('onda', 'gigas_frost.flashfreeze'), 'maestra_forja': ('onda', 'dwarves.forgemaster.lavawave'), 'desuellamentes': ('tiro', 'mindflayer.necroticsphere_multiblast'), 'obispo_mar': ('tiro', 'wendigomagic.frostbomb'), 'strigoi': ('tiro', 'vampire.strigoi.projectiles'), 'sin_cabeza': ('tiro', 'dullahan.knife_rain'), 'segador': ('tiro', 'harvester.explodingpumpkin'), 'minotauro': ('tiro', 'minotaur.axethrow'),
 'polilla': ('salto', 'arthropods.emberfly.leap'), 'tejedora': ('salto', 'arthropods.tarantula.leap'), 'arana': ('salto', 'arthropods.tarantula.leap'), 'dagonita': ('salto', 'arthropods.dagonite.leapshockwave'), 'hormigaleon': ('salto', 'arthropods.antlion.charge'), 'gorgojo': ('salto', 'arthropods.weevil.threadshot'), 'oruga_musgo': ('salto', 'arthropods.crawler.threadshot'), 'oruga_arena': ('salto', 'arthropods.crawler.threadshot'), 'oruga_lava': ('salto', 'arthropods.crawler.threadshot')}
VUELA = set('ascua_madre buho buho_nieve murcielago gaviota loro murcielago_rojo aguila cuervo guiverno_hielo guiverno_fuego fenix guiverno_nube roc dragon'.split())
TOOL = {'sirviente': 'Axe', 'arlequin': 'Dagger', 'heredera': 'Sword', 'haniwa_soldado': 'Dagger', 'haniwa_arquero': 'Bow', 'haniwa_guardia': 'Spear', **{'husk': 'x', 'sahagin_lanza': 'Spear', 'sahagin_arco': 'Bow', 'sahagin_mago': 'Staff', 'gnarling_daga': 'Dagger', 'gnarling_hacha': 'Axe', 'gnarling_dardo': 'Blowgun', 'gnarling_jefe': 'Staff', 'gnoll_daga': 'Dagger', 'gnoll_arco': 'Bow', 'gnoll_chaman': 'Staff', 'adlet_lanza': 'Spear', 'adlet_pico': 'Pick', 'adlet_arco': 'Bow', 'mirmidon_lanza': 'Spear', 'mirmidon_arco': 'Bow', 'mirmidon_hacha': 'Axe', 'boreal_martillo': 'Hammer', 'boreal_arco': 'Bow', 'ceniza_hacha': 'Axe', 'ceniza_mago': 'Staff', 'duende_bruto': 'x', 'duende_tira': 'x', 'duende_rufian': 'x', 'gnomo': 'x', 'enano': 'x', 'jiangshi': 'x', 'kappa': 'x', 'mandragora': 'Staff', 'guardallama': 'x', 'espiritu': 'x', 'cactido': 'x', 'limo_verde': 'x', 'limo_rojo': 'x', 'limo_morado': 'x', 'limo_ocre': 'x', 'limo_pardo': 'x'}}      # los bípedos pequeños se animan según el arma
SINATU = {'golem', 'theropod', 'dragon'}
# huesos que marcan el paso
PATA = {'quadruped_medium': [11, 12, 13, 14], 'quadruped_small': [2, 3, 4, 5], 'quadruped_low': [12, 13, 14, 15], 'biped_large': [13, 14], 'biped_small': [8, 9], 'golem': [10, 11], 'bird_medium': [3, 4, 5, 6], 'bird_large': [6, 7, 8, 9, 10, 11], 'theropod': [11, 12], 'arthropod': list(range(8, 16)), 'crustacean': list(range(9, 15)), 'dragon': [7, 8, 9, 10]}
ped = []
for k, q in RE.items():
    if solo and k not in solo: continue
    t = q['tipo']; u = (t, q['esp'])
    if t == 'biped_small':
        w = TOOL[k]
        ped += [(k, 'idle', *u, 'idle', w, 60, .1), (k, 'paso', *u, 'run', w, 900, .01, 7), (k, 'ataque', *u, 'tiro' if w in ('Bow', 'Staff', 'Blowgun') else 'ataque', w, 19), (k, 'especial', *u, 'onda' if w == 'Sword' else 'tiro' if w in ('Bow', 'Staff', 'Blowgun') else 'ataque', w, 19), (k, 'aturde', *u, 'aturde', w, 40, .05)]; continue
    ped.append((k, 'idle', *u, 'idle', 'x', 60, .1))
    ped.append((k, 'paso', *u, 'fly' if k in VUELA else 'run', 'x', 900, .01, 7))
    if t != 'dragon':
        ab = A.get(k, AT[t]); ped.append((k, 'ataque', *u, 'ataque', ('custom.' + ab) if ab != 'x' else 'x', 19))
        e = E.get(k, ES.get(t))
        if e: ped.append((k, 'especial', *u, e[0], ('custom.' + e[1]) if e[1] != 'x' else 'x', 19))
    if t not in SINATU: ped.append((k, 'aturde', *u, 'aturde', 'x', 40, .05))
r = subprocess.run([G], input='\n'.join(' '.join(map(str, p[2:])) for p in ped) + '\n', capture_output=True, text=True)
if r.returncode: print(r.stderr[-400:]); sys.exit(1)
L = iter(r.stdout.split('\n')); D = {}
for p in ped:
    n = int(next(L).split()[-1]); m = np.array([np.fromstring(next(L), sep=' ') for _ in range(n)]); nb = m.shape[1] // 12
    M = np.zeros((n, nb, 4, 4)); M[..., :3, :] = m.reshape(n, nb, 4, 3).transpose(0, 1, 3, 2); M[..., 3, 3] = 1
    D.setdefault(p[0], {})[p[1]] = M
AX = np.array([[1, 0, 0, 0], [0, 0, 1, 0], [0, -1, 0, 0], [0, 0, 0, 1.]])
def bucle(M, a, b, n):      # n+1 filas que cierran
    f = np.linspace(a, b, n+1); o = []
    for x in f:
        i = int(x); k = x - i; o.append(M[min(i, len(M)-1)]*(1-k) + M[min(i+1, len(M)-1)]*k)
    o = np.array(o); c = max(1, n//4)
    for j in range(c+1): w = (j / c)**2 * .5 + (j / c)*.5; o[n-c+j] = o[n-c+j]*(1-w) + o[0]*w if j else o[n-c]
    return o
info = {}; os.makedirs('modelos', exist_ok=True); quietos = []
for k, d in D.items():
    q = RE[k]; h = {int(a): b for a, b in q['h'].items()}; nb = d['idle'].shape[1]; esc = q['esc']
    ref = d['paso' if k in VUELA else 'idle'][0]
    raiz = {'quadruped_medium': 4, 'quadruped_small': 1, 'quadruped_low': 9, 'biped_large': 2, 'biped_small': 1, 'golem': 2, 'bird_medium': 1, 'bird_large': 3, 'theropod': 3, 'arthropod': 1, 'crustacean': 0, 'dragon': 3}[q['tipo']]
    s0 = np.linalg.norm(ref[raiz][:3, 0])
    # periodo del paso
    P = d['paso']; pz = PATA[q['tipo']]; pz = [x for x in pz if x in h] or sorted(h); F = np.concatenate([P[:, pz, :3, :3].reshape(len(P), -1) / s0, P[:, pz, :3, 3].reshape(len(P), -1) / s0 / 8], 1)
    v = F.std(0).sum(); ini = 100; best = None
    er = np.array([np.abs(F[ini:ini+180] - F[ini+T:ini+T+180]).mean() for T in range(0, 610)])
    amp = np.abs(F - F.mean(0)).mean()
    pico = next((T for T in range(8, 200) if er[T] > .35*er[:300].max() and er[T+1] < er[T]), 12)
    if q['tipo'] == 'quadruped_medium': pico = max(pico, 60)
    co = er[pico:270] * (1 + np.arange(pico, 270) / 350); T = pico + int(co.argmin()); best = (er[T], T)
    filas = [bucle(d['idle'], 0, 48, 12), bucle(P, ini, ini+T, 24) if best[0] < amp*.15 else bucle(P, ini, ini+T, 24)]
    at = d.get('ataque', np.repeat(d['idle'][:1], 19, 0)); filas.append(at); filas.append(d.get('especial', at)); filas.append(bucle(d['aturde'], 0, 32, 8) if 'aturde' in d else np.repeat(d['idle'][:1], 9, 0))
    M = np.concatenate(filas)
    # ancla: la raíz en reposo cae donde la puso el conversor
    pr = h.get(raiz, [0, q['cy'], 10, 0]); t0 = ref[raiz][:3, 3] / s0
    if k in VUELA: t0 = P[ini:ini+T, raiz, :3, 3].mean(0) / s0
    dy = pr[1] - t0[1]; dz = pr[2] - t0[2] if k in VUELA else q['mz']
    if k not in VUELA: dz = 0.0
    C = np.zeros((85, 16, 3, 4), np.float32); C[..., 0, 0] = C[..., 1, 1] = C[..., 2, 2] = 1
    S = np.eye(4); S[:3, :3] *= esc; S[:3, 3] = [0, -q['cy']*esc, -q['mz']*esc]; S = AX @ S; S[1, 3] += q['vuelo']
    Si = np.linalg.inv(S); mov = 0
    for b, (px, py, pz, an) in h.items():
        c_, s_ = math.cos(an), math.sin(an); Rb = np.eye(4); Rb[:2, :2] = [[c_, -s_], [s_, c_]]; Rb[:3, 3] = [px, py, pz]
        N = M[:, b].copy(); N[:, :3, :] /= s0; N[:, 3, 3] = 1; N[:, 1, 3] += dy; N[:, 2, 3] += dz if k in VUELA else q['mz']
        Z = S @ N @ np.linalg.inv(Rb) @ Si; C[:, b] = Z[:, :3, :]
    X = C[:, sorted(h)]; mv = [np.abs(X[a:b] - X[0:1]).max() for a, b in ((13, 38), (38, 57), (57, 76), (76, 85))]
    if mv[1] < .12: quietos.append(k)
    ciclo = T*.01*7.0 * esc / s0
    z = zlib.compress(C[:, :].reshape(85, 48, 4).astype('<f2').tobytes(), 9)
    open(f'modelos/an_{k}.bin', 'wb').write(z)
    info[k] = [round(ciclo, 3), int(k in VUELA)]
    print(k, 'periodo', T, 'error %.3f' % (best[0]/max(amp, 1e-6)), 'ciclo %.2f m' % ciclo, 'mueve', [round(float(x), 2) for x in mv], 's0 %.3f' % s0)
try: info = {**json.load(open('modelos/an_i.bin')), **info}      # al hacer solo algunas, las demás se quedan
except Exception: pass
json.dump(info, open('modelos/an_i.bin', 'w'))
print('sin ataque visible:', quietos, 'KB', 0//1024)
