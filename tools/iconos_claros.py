"""Iconos propios de 24x24 que dicen lo que hace cada cosa. Mismo dibujo = mismo efecto; el fondo dice el tipo.
Uso: iconos_claros.py [lamina]"""
import math, sys
from PIL import Image, ImageDraw
T = 24; N = (14, 16, 24, 255)
F = dict(rojo=('a83a3a','3c1418'), verde=('4c8a4a','18341f'), azul=('4668b0','182444'), cian=('4a9ab8','15384a'), oro=('b8862e','40280e'), fuego=('b8562a','401410'),
         morado=('7a4aa8','2a1644'), veneno=('6a8a2e','243010'), gris=('6a7286','232836'), madera=('8a6238','301e10'), noche=('4a4a78','16162c'))
def fondo(n, marco=None):
    a, b = F[n]; A = [int(a[i:i+2],16) for i in (0,2,4)]; B = [int(b[i:i+2],16) for i in (0,2,4)]
    im = Image.new('RGBA', (T,T)); p = im.load()
    for y in range(T):
        for x in range(T):
            k = int(min(1, math.hypot(x-11.5, y-10)/15)*5)/5
            p[x,y] = tuple(round(A[i]*(1-k)+B[i]*k) for i in range(3))+(255,)
            m = min(x, y, T-1-x, T-1-y)
            if m == 0: p[x,y] = N
            elif m == 1 and marco: p[x,y] = marco
    return im
class G:
    """Capa de dibujo: al ponerla sobre el fondo se le hace sola una línea oscura alrededor"""
    def __init__(s): s.im = Image.new('RGBA', (T,T), (0,0,0,0)); s.d = ImageDraw.Draw(s.im)
    def pon(s, b):
        a = s.im.load(); q = b.load()
        for y in range(T):
            for x in range(T):
                if a[x,y][3] == 0 and any(0<=x+i<T and 0<=y+j<T and a[x+i,y+j][3] for i,j in ((1,0),(-1,0),(0,1),(0,-1))): q[x,y] = N
        b.alpha_composite(s.im)
R = math.radians
def rot(P, a, x, y, e=1):
    c, s = math.cos(R(a)), math.sin(R(a)); return [(x+(u*c-v*s)*e, y+(u*s+v*c)*e) for u, v in P]
def pol(g, P, c): g.d.polygon(P, fill=c)
def lin(g, P, c, w=1): g.d.line(P, fill=c, width=w)
def cir(g, x, y, r, c): g.d.ellipse((x-r, y-r, x+r, y+r), fill=c)
def arco(g, x, y, r, a, b, c, w=1): g.d.arc((x-r, y-r, x+r, y+r), a, b, fill=c, width=w)
B1, B2 = '#e8f0fa', '#9ab0cc'
def espada(g, x=11, y=11, e=1, c=B1, a=45):
    pol(g, rot([(-1.6,-9),(0,-11),(1.6,-9),(1.6,3),(-1.6,3)], a, x, y, e), c); lin(g, rot([(1,-8),(1,3)], a, x, y, e), B2)
    lin(g, rot([(-4,4),(4,4)], a, x, y, e), '#e8b84a', 2); lin(g, rot([(0,5),(0,9)], a, x, y, e), '#8a5230', 2)
def hacha(g, x=12, y=12, e=1, a=40):
    lin(g, rot([(0,-9),(0,10)], a, x, y, e), '#a06a38', 2); pol(g, rot([(1,-9),(8,-10),(9,-3),(7,1),(1,-2)], a, x, y, e), B1); lin(g, rot([(8,-10),(9,-3),(7,1)], a, x, y, e), '#ffffff')
def martillo(g, x=12, y=12, e=1, a=40):
    lin(g, rot([(0,-4),(0,11)], a, x, y, e), '#a06a38', 2); pol(g, rot([(-6,-10),(6,-10),(6,-3),(-6,-3)], a, x, y, e), '#b8c4d8'); lin(g, rot([(-6,-4),(6,-4)], a, x, y, e), '#7a8aa4')
def lanza(g, x=12, y=12, e=1, a=45, c=B1, m='#a06a38'):
    lin(g, rot([(0,-5),(0,12)], a, x, y, e), m, 2 if e > .8 else 1); pol(g, rot([(0,-13),(3,-6),(0,-3),(-3,-6)], a, x, y, e), c)
def flecha(g, x=12, y=12, a=45, e=1, p='#e8f0fa'):
    lin(g, rot([(0,-7),(0,8)], a, x, y, e), '#c08a50', 1 if e < 1 else 2); pol(g, rot([(0,-11),(3.4,-5),(-3.4,-5)], a, x, y, e), p); lin(g, rot([(-3,9),(0,6),(3,9)], a, x, y, e), '#e05a4a', 1)
def arco_(g, x=11, y=12, a=0):
    g.d.arc((x-10, y-9, x+6, y+9), -80, 80, fill='#c8844a', width=2); lin(g, [(x-1,y-9),(x-1,y+9)], '#e8e8f0')
def llama(g, x=12, y=13, r=7, c=('#ff8a2a','#ffd45a')):
    P = [(0,-1.35),(.35,-.7),(.85,-.25),(.8,.5),(.4,.95),(-.4,.95),(-.8,.5),(-.75,-.1),(-.35,-.35),(-.3,-.85)]
    pol(g, [(x+u*r, y+v*r) for u, v in P], c[0]); pol(g, [(x+u*r*.5, y+r*.35+v*r*.5) for u, v in P], c[1])
def corazon(g, x=12, y=12, r=7, c='#e8485a', l='#ff9aa6'):
    pol(g, [(x-r, y-r*.25), (x-r*.55, y-r*.8), (x, y-r*.35), (x+r*.55, y-r*.8), (x+r, y-r*.25), (x, y+r*.95)], c)
    cir(g, x-r*.5, y-r*.35, r*.5, c); cir(g, x+r*.5, y-r*.35, r*.5, c); g.d.rectangle((x-r*.6, y-r*.55, x-r*.35, y-r*.3), fill=l)
def escudo(g, x=12, y=12, r=8, c='#5a8ae0', l='#a8c8ff'):
    pol(g, [(x-r, y-r), (x, y-r*1.15), (x+r, y-r), (x+r*.9, y+r*.25), (x, y+r*1.15), (x-r*.9, y+r*.25)], c); pol(g, [(x-r+2, y-r+2), (x, y-r+1), (x, y+r-1), (x-r*.65, y+r*.2)], l)
def copo(g, x=12, y=12, r=8, c='#eafaff'):
    for i in range(3):
        a = math.pi*i/3; u, v = math.cos(a), math.sin(a); lin(g, [(x-u*r, y-v*r), (x+u*r, y+v*r)], c, 2 if r > 7 else 1)
    for i in range(6): a = math.tau*i/6; cir(g, x+math.cos(a)*r*.95, y+math.sin(a)*r*.95, 1.3 if r > 7 else .8, '#a8e4ff')
def gota(g, x, y, r, c, l='#ffffff'):
    pol(g, [(x, y-r*1.5), (x+r*.9, y), (x-r*.9, y)], c); cir(g, x, y+r*.1, r, c); g.d.point((x-r*.4, y), fill=l)
def craneo(g, x=12, y=11, r=7, c='#e8e4d8'):
    cir(g, x, y-1, r, c); g.d.rectangle((x-r*.55, y+r*.4, x+r*.55, y+r*1.15), fill=c); cir(g, x-r*.42, y, r*.26, N); cir(g, x+r*.42, y, r*.26, N)
    for i in (-.25, .25): lin(g, [(x+r*i, y+r*.75), (x+r*i, y+r*1.15)], N)
def bota(g, x=12, y=12, c='#c87a3a', ala=False):
    pol(g, [(x-4,y-8),(x+2,y-8),(x+2,y+1),(x+8,y+4),(x+8,y+7),(x-4,y+7)], c); g.d.rectangle((x-4,y-8,x+2,y-6), fill='#f0d8a8'); g.d.rectangle((x-4,y+6,x+8,y+7), fill='#5a3418')
    if ala: pol(g, [(x-3,y-3),(x-10,y-8),(x-9,y-3),(x-10,y-1),(x-6,y+2),(x-2,y+1)], '#eaf6ff')
def viento_(g, c='#d8f3ff', o=0):
    for y, l in ((7,12),(12,16),(17,10)): lin(g, [(3+o,y),(3+l+o,y)], c, 1); g.d.arc((l+o,y-4,l+6+o,y), -90, 90, fill=c)
def estallido(g, x=12, y=12, r=10, c=('#ff7a2a','#ffd45a','#fff6d8')):
    for k, cc in zip((1,.68,.35), c): pol(g, [(x+math.cos(math.tau*i/16)*r*k*(1 if i%2==0 else .58), y+math.sin(math.tau*i/16)*r*k*(1 if i%2==0 else .58)) for i in range(16)], cc)
def estrella(g, x=12, y=12, r=9, c='#ffd45a', l='#fff6d0'):
    pol(g, [(x+math.sin(math.tau*i/10)*r*(1 if i%2==0 else .45), y-math.cos(math.tau*i/10)*r*(1 if i%2==0 else .45)) for i in range(10)], c); cir(g, x, y, r*.25, l)
def nube(g, x=12, y=12, c='#8a6ab8', l='#b89ae0'):
    for u, v, r in ((-6,2,4),(0,-1,6),(6,2,4.5),(0,3,5)): cir(g, x+u, y+v, r, c)
    cir(g, x-2, y-3, 2.5, l)
def frasco(g, x=12, y=13, c='#7ad04a', l='#d0ff9a'):
    g.d.rectangle((x-2,y-10,x+2,y-5), fill='#c8dcea'); g.d.rectangle((x-3,y-11,x+3,y-9), fill='#a06a38'); cir(g, x, y+1, 7, '#c8dcea'); g.d.pieslice((x-6,y-5,x+6,y+7), 0, 180, fill=c); g.d.rectangle((x-5,y,x+5,y+1), fill=c); cir(g, x-2, y+3, 1, l)
def raiz(g, c='#a87848'):
    for P in ([(12,22),(12,12),(9,6),(10,2)], [(12,16),(17,11),(17,5)], [(11,18),(6,14),(4,8)], [(12,20),(19,17),(21,12)]): lin(g, P, c, 2)
def campana(g, x=12, y=11, e=1, c='#e8b030', l='#fff0a8'):
    pol(g, rot([(-2,-8),(2,-8),(5,-4),(5.5,3),(8,6),(-8,6),(-5.5,3),(-5,-4)], 0, x, y, e), c); lin(g, rot([(-3,-5),(-3.5,3)], 0, x, y, e), l); cir(g, x, y+8*e, 1.8*e, '#a86a20')
def iman(g, x=12, y=12):
    g.d.arc((x-8,y-8,x+8,y+8), 0, 180, fill='#d8404a', width=5); g.d.rectangle((x-8,y-7,x-4,y), fill='#d8404a'); g.d.rectangle((x+4,y-7,x+8,y), fill='#d8404a'); g.d.rectangle((x-8,y-9,x-4,y-6), fill='#e8f0fa'); g.d.rectangle((x+4,y-9,x+8,y-6), fill='#e8f0fa')
def rayo(g, x=12, y=12, e=1): pol(g, [(x+2*e,y-9*e),(x-5*e,y+1*e),(x-1*e,y+1*e),(x-3*e,y+9*e),(x+5*e,y-2*e),(x+1*e,y-2*e)], '#fff27a')
def ojo(g, x=12, y=12, c='#58b058'):
    pol(g, [(x-10,y),(x-5,y-5),(x,y-6.5),(x+5,y-5),(x+10,y),(x+5,y+5),(x,y+6.5),(x-5,y+5)], '#f4f4ee'); cir(g, x, y, 4.5, c); cir(g, x, y, 2, N); g.d.point((x-2,y-2), fill='#ffffff')
def mira(g, x=12, y=12, c='#ff6a5a'):
    arco(g, x, y, 7, 0, 360, c, 2)
    for u, v in ((0,1),(0,-1),(1,0),(-1,0)): lin(g, [(x+u*4,y+v*4),(x+u*10,y+v*10)], '#f4f4ee')
    cir(g, x, y, 1.2, '#f4f4ee')
def tajo(g, c='#fff0c0'): pol(g, [(2,18),(5,9),(12,4),(20,4),(13,7),(8,12),(7,20)], c)
def torreta(g, x=12, y=12, e=1):
    lin(g, rot([(0,1),(-6,9)], 0, x, y, e), '#8a5a30', 2); lin(g, rot([(0,1),(6,9)], 0, x, y, e), '#8a5a30', 2); lin(g, rot([(0,1),(0,9)], 0, x, y, e), '#8a5a30', 1)
    g.d.arc((x-8*e,y-7*e,x+8*e,y+7*e), 200, 340, fill='#c8844a', width=2); lin(g, rot([(0,2),(0,-10)], 0, x, y, e), '#e8f0fa', 2); pol(g, rot([(0,-12),(3,-8),(-3,-8)], 0, x, y, e), '#e8f0fa')
def pua(g, x, y, h, w=3, c='#cfd8e6'): pol(g, [(x-w,y),(x,y-h),(x+w,y)], c)
def arbol(g, x, y, e=1): lin(g, [(x,y),(x,y-6*e)], '#8a5a30', 2); cir(g, x, y-9*e, 4.5*e, '#5cb04a'); cir(g, x-1.5*e, y-10.5*e, 1.5*e, '#a8e07a')
def brote(g, x=12, y=20, e=1):
    lin(g, [(x,y),(x,y-9*e)], '#4a8a2c', 2); pol(g, [(x,y-8*e),(x-8*e,y-13*e),(x-7*e,y-7*e)], '#8ad84a'); pol(g, [(x,y-9*e),(x+8*e,y-15*e),(x+7*e,y-8*e)], '#a8e860')
def hueso(g, a=45, x=12, y=12):
    lin(g, rot([(0,-6),(0,6)], a, x, y), '#ece4d0', 3)
    for v in (-7,7):
        for u in (-2,2): cir(g, *rot([(u,v)], a, x, y)[0], 2, '#ece4d0')
def abeja(g, x, y): cir(g, x, y, 2, '#ffd040'); g.d.point([(x,y-1),(x,y),(x,y+1)], fill=N); g.d.point([(x-1,y-3),(x+1,y-3)], fill='#eaf6ff')
def daga(g, x, y, a, c=B1): espada(g, x, y, .72, c, a)
def aros(g, x, y, l, c): [arco(g, x, y, r, 0, 360, c, 1) for r in l]
# marcas de la esquina: sube, antes (reloj), más, alcance
def sube(g): pol(g, [(18.5,13),(23,18),(20.5,18),(20.5,22),(16.5,22),(16.5,18),(14,18)], '#8df08a')
def reloj(g): cir(g, 18, 18, 4.4, '#fff6e0'); lin(g, [(18,15),(18,18),(20,18)], N)
def mas(g): g.d.rectangle((17,13,19,21), fill='#8df08a'); g.d.rectangle((14,16,22,18), fill='#8df08a')
def lejos(g): lin(g, [(13,21),(22,21)], '#8df08a', 1); pol(g, [(20,18),(23,21),(20,23)], '#8df08a'); pol(g, [(15,18),(12,21),(15,23)], '#8df08a')
def pto(g, l, c): [cir(g, x, y, 1.2, c) for x, y in l]
def mini(f, *a): return lambda g: f(g, *a)
def esquirla(g, x, y, a, e=1): pol(g, rot([(0,-8),(2.6,2),(0,7),(-2.6,2)], a, x, y, e), '#a8e4ff'); lin(g, rot([(0,-6),(-1,3)], a, x, y, e), '#ffffff')
def ondas(g, x, y, c='#ffe08a', l=(8,11)):
    for r in l: arco(g, x, y, r, 150, 210, c); arco(g, x, y, r, -30, 30, c)
def giro(g, c='#e8f0fa', r=10): arco(g, 12, 12, r, 200, 330, c, 2); arco(g, 12, 12, r, 20, 150, c, 2); pol(g, [(21,4),(23,10),(17,9)], c); pol(g, [(3,20),(1,14),(7,15)], c)
def cargado(g): aros(g, 11, 11, (9,), '#ffd45a'); espada(g, 11, 11, .8)
I = {}
def ic(ids, f, *capas):
    for i in ids.split(): I[i] = (f, capas)
# --- mejoras: mismo efecto, mismo dibujo
ic('aceite s_fuerza', 'rojo', espada, sube); ic('filo_alba', 'oro', espada, sube); ic('badajo peso_m', 'rojo', mini(martillo, 11, 11), sube); ic('abono', 'verde', espada, sube); ic('virote', 'rojo', mini(flecha, 11, 11), sube)
ic('acecho aceite_negro autopsia vibrato', 'rojo', mini(craneo, 11, 10), sube); ic('furia', 'rojo', mini(corazon, 9, 10, 6), lambda g: lin(g, [(9,6),(7,9),(11,11),(9,15)], N), mini(espada, 15, 13, .7))
ic('g_crit ojo', 'verde', ojo); ic('mira_b punteria', 'gris', mira); ic('g_critx garganta filo_h', 'rojo', mini(estallido, 10, 10, 9, ('#d83a3a','#ff8a5a','#fff0d0')), sube)
ic('abrigo corteza corteza2 s_vida', 'verde', mini(corazon, 11, 11), mas); ic('raicilla', 'verde', mini(corazon, 11, 11), reloj)
ic('bronce g_piel juramento raigon remache s_piel', 'azul', mini(escudo, 11, 11, 7.5), sube); ic('rodela g_evita', 'cian', lambda g: viento_(g, '#8fc8e0'), mini(escudo, 13, 12, 6))
ic('niebla', 'cian', mini(bota, 11, 10), reloj); ic('botas galope viento', 'cian', mini(bota, 11, 10), sube)
ic('mecha mil_cortes soplo s_prisa', 'oro', espada, reloj); ic('engrase tensa', 'oro', arco_, reloj)
ic('centinela g_poder impulso_l procesion raigal', 'oro', cargado, reloj); ic('calma_h g_ulti llama_fiel', 'morado', mini(estrella, 11, 11), reloj); ic('brasa_viva', 'morado', mini(estrella, 11, 11), mas)
ic('asta_l hacha_honda resonancia ronda vapor', 'gris', mini(espada, 12, 9, .85), lejos)
ic('emplasto g_sangre savia', 'verde', mini(craneo, 9, 9, 5.5), mini(corazon, 17, 17, 4.5)); ic('rapina', 'verde', mini(estallido, 9, 9, 8, ('#d83a3a','#ff8a5a','#fff0d0')), mini(corazon, 17, 17, 4.5))
ic('eco_grave gong', 'oro', mini(martillo, 10, 13), mini(estrella, 18, 6, 4), mini(estrella, 20, 14, 3)); ic('astillas polvora', 'fuego', estallido); ic('destilado polen', 'veneno', espada, mini(gota, 18, 17, 3.6, '#8ae04a'))
ic('aguanieve', 'cian', copo); ic('iman', 'morado', iman, lambda g: pto(g, [(6,3),(18,3),(12,5)], '#ffb14a'))
ic('carcaj haz_v', 'oro', mini(flecha, 7, 12, 0, .85), mini(flecha, 12, 11, 0, .85), mini(flecha, 17, 12, 0, .85)); ic('punta', 'oro', lambda g: cir(g, 12, 12, 5, '#8a4a4a'), mini(flecha, 12, 12, 45, 1.1)); ic('petardos', 'fuego', mini(flecha, 10, 14, 45), mini(llama, 18, 6, 4))
ic('cristal ventisca', 'morado', lambda g: aros(g, 12, 12, (4,), '#e8d0ff'), lambda g: [pol(g, rot([(0,-11),(3.5,-6),(-3.5,-6)], a, 12, 12), '#ffffff') for a in (0,90,180,270)]); ic('boca_ancha', 'fuego', mini(estallido, 12, 12, 7), lambda g: [pol(g, rot([(0,-11),(2.5,-8),(-2.5,-8)], a, 12, 12), '#ffffff') for a in (0,90,180,270)])
ic('pavesa', 'fuego', mini(llama, 11, 12), sube); ic('ponzona', 'veneno', mini(gota, 11, 12, 6, '#8ae04a'), sube)
# --- lo que lanzas
ic('ascuas', 'fuego', mini(llama, 6, 16, 4), mini(llama, 12, 9, 4.6), mini(llama, 18, 16, 4)); ic('halo', 'oro', lambda g: aros(g, 12, 12, (9, 8), '#ffd45a'), mini(llama, 12, 13, 4.5)); ic('campana', 'oro', mini(campana, 12, 11, .8), mini(ondas, 12, 11))
ic('lucier', 'noche', lambda g: aros(g, 12, 12, (8,), '#5a6a9a'), lambda g: [cir(g, 12+8*math.cos(a), 12+8*math.sin(a), 2.4, '#d9ff7a') for a in (-1.57, .52, 2.62)], lambda g: cir(g, 12, 12, 2, '#ffd890'))
ic('astas', 'oro', *[mini(lanza, x, y, .8, 45, '#fff6c0', '#ffd45a') for x, y in ((7,9),(12,13),(17,17))]); ic('raices', 'verde', raiz); ic('zarzas', 'verde', lambda g: [lin(g, P, '#5a8a3a', 2) for P in ([(2,18),(8,8),(15,13),(22,5)], [(2,8),(9,17),(16,8),(22,18)])], lambda g: [pua(g, x, y, 5, 1.5, '#e8f0d0') for x, y in ((5,13),(12,11),(18,10),(12,20),(19,20))])
ic('gemelo', 'noche', mini(espada, 6, 11, .72, '#9a7ae8', 0), mini(espada, 17, 12, .85, B1, 0)); ic('humo', 'morado', nube); ic('temblor', 'madera', lambda g: pol(g, [(1,15),(7,13),(10,17),(13,12),(17,16),(23,13),(23,22),(1,22)], '#a88050'), lambda g: lin(g, [(12,22),(10,18),(13,14),(11,9),(13,3)], '#ffe08a', 2)); ic('cepo', 'gris', lambda g: g.d.arc((3,5,21,21), 0, 180, fill='#b8c4d8', width=2), lambda g: g.d.arc((3,1,21,17), 180, 360, fill='#b8c4d8', width=2), lambda g: [pua(g, x, 15, 5, 1.6) for x in (7,12,17)])
ic('resaca', 'oro', mini(campana, 12, 11, .7), lambda g: [pol(g, rot([(0,-6),(3,-11),(-3,-11)], a, 12, 12), '#8fe6ff') for a in (90,270)]); ic('reguero', 'fuego', *[mini(llama, x, y, r) for x, y, r in ((5,18,3.4),(11,14,4),(18,9,5))])
ic('estela', 'fuego', mini(llama, 5, 14, 4), mini(bota, 14, 12)); ic('abrojos', 'gris', *[mini(pua, x, y, 8, 3.4) for x, y in ((6,20),(18,20),(12,13))]); ic('puas_e', 'azul', lambda g: [pol(g, rot([(0,-11.5),(2.5,-6),(-2.5,-6)], a, 12, 12), '#e8f0fa') for a in range(0,360,45)], mini(escudo, 12, 12, 5.5))
ic('jabalinas', 'oro', lanza); ic('carambanos', 'cian', mini(esquirla, 6, 9, 180), mini(esquirla, 12, 13, 180), mini(esquirla, 18, 8, 180)); ic('brotes_a', 'verde', mini(brote, 12, 21)); ic('llamarada', 'fuego', lambda g: pol(g, [(2,12),(22,2),(20,8),(23,12),(20,16),(22,22)], '#ff7a2a'), lambda g: pol(g, [(5,12),(18,7),(17,12),(18,17)], '#ffd45a'))
# --- golpe cargado y definitiva
ic('pod_vigia', 'oro', tajo, mini(espada, 15, 14, .7)); ic('ult_vigia', 'oro', lambda g: aros(g, 12, 12, (10, 9), '#fff0a8'), mini(estrella, 12, 12, 7)); ic('pod_lenador', 'rojo', giro, mini(hacha, 11, 12, .7)); ic('ult_lenador', 'fuego', mini(giro, '#ffb14a'), mini(hacha, 11, 12, .7))
ic('pod_cazadora', 'oro', *[mini(flecha, 12+math.sin(R(a))*4, 13-math.cos(R(a))*3, a, .95) for a in (-45,0,45)]); ic('ult_cazadora', 'noche', *[mini(lanza, x, y, .7, 180, '#fff6c0', '#ffd45a') for x, y in ((6,9),(12,14),(18,8))])
ic('pod_farolero', 'fuego', lambda g: pol(g, [(2,4),(14,7),(8,14)], '#ff5a2a'), lambda g: cir(g, 14, 14, 7, '#ff8a2a'), lambda g: cir(g, 15, 15, 4, '#ffd45a')); ic('ult_farolero', 'fuego', lambda g: aros(g, 12, 14, (10, 9), '#ff7a2a'), mini(llama, 12, 12, 6.5)); ic('pod_sombra', 'morado', lambda g: viento_(g, '#a88ad8'), mini(daga, 14, 12, 90, '#c8ffa0')); ic('ult_sombra', 'noche', mini(ojo, 12, 12, '#8a5ae0'), lambda g: lin(g, [(4,20),(20,4)], '#ff5a5a', 2))
ic('pod_campanera', 'oro', mini(martillo, 13, 10, .85), lambda g: [arco(g, 7, 20, r, 200, 340, '#ffe08a') for r in (5, 8)]); ic('ult_campanera', 'oro', mini(campana, 12, 9, .75), mini(campana, 6, 16, .5), mini(campana, 18, 16, .5)); ic('pod_boticaria', 'veneno', frasco); ic('ult_boticaria', 'veneno', mini(nube, 12, 11, '#6ab03a', '#b0e87a'), mini(corazon, 12, 13, 4))
ic('pod_raizal', 'verde', raiz); ic('ult_raizal', 'verde', mini(arbol, 6, 20, .85), mini(arbol, 18, 20, .85), mini(arbol, 12, 22, 1.1)); ic('pod_guardian', 'azul', lambda g: viento_(g, '#a8c8ff'), mini(escudo, 15, 12, 7)); ic('ult_guardian', 'azul', lambda g: aros(g, 12, 12, (10, 9), '#ffe08a'), mini(escudo, 12, 12, 7))
ic('pod_escarcha', 'cian', *[mini(esquirla, 12+math.sin(R(a))*5, 14-math.cos(R(a))*5, a) for a in (-50,0,50)]); ic('ult_escarcha', 'cian', mini(copo, 12, 10, 8), lambda g: pto(g, [(4,18),(9,21),(15,21),(20,18),(3,7),(21,6)], '#ffffff')); ic('pod_lancera', 'rojo', lambda g: viento_(g, '#ffb0a0'), mini(lanza, 13, 12, .9, 90)); ic('ult_lancera', 'oro', lambda g: g.d.pieslice((3,6,21,24), 180, 360, fill='#ffd45a'), mini(lanza, 12, 12, .95, 45))
ic('pod_ballestero', 'madera', mini(torreta, 12, 13)); ic('ult_ballestero', 'madera', mini(torreta, 6, 12, .6), mini(torreta, 18, 12, .6), mini(torreta, 12, 16, .7)); ic('esquiva', 'cian', lambda g: [lin(g, [(1,y),(6,y)], '#d8f3ff') for y in (7,11,15)], mini(bota, 13, 12))
ic('salto', 'cian', mini(bota, 11, 15), lambda g: [lin(g, [(14,y),(18,y-4),(22,y)], '#ffffff', 2) for y in (7, 12)])
zanja = lambda g: pol(g, [(2,22),(8,17),(12,19),(17,14),(22,16),(22,22)], '#a88050')
ic('tec_hendir', 'madera', zanja, mini(hacha, 11, 9, .75)); ic('tec_fiera', 'rojo', lambda g: viento_(g, '#ffb0a0'), mini(hacha, 14, 12, .8, 60)); ic('tec_marea', 'cian', lambda g: [arco(g, 12, 12, r, 20, 300, '#bfe8ff', 2) for r in (10, 6)], mini(hacha, 13, 12, .6))
ic('tec_berserk', 'rojo', mini(llama, 12, 12, 9, ('#ff4a3a','#ffb04a')), mini(craneo, 12, 13, 4.5)); ic('tec_ejecuta', 'noche', mini(craneo, 12, 16, 5.5), mini(hacha, 12, 7, .65, 130)); ic('tec_lacera', 'rojo', lambda g: [lin(g, [(4+k,20),(12+k,4)], '#ffd0c8', 2) for k in (0,5,10)], *[mini(gota, x, y, 2, '#ff4a4a') for x, y in ((6,20),(19,19))])
ic('tec_brutal', 'oro', giro, mini(hacha, 12, 12, .55)); ic('tec_rastrillo', 'rojo', mini(hacha, 10, 10, .75), mini(gota, 18, 17, 3.6, '#ff4a4a')); ic('tec_craneo', 'oro', mini(craneo, 10, 14, 6), mini(estrella, 18, 6, 4)); ic('tec_triple', 'oro', *[mini(hacha, 6+6*k, 12, .6, 10) for k in (0,1,2)])
ic('tec_brecha', 'rojo', mini(escudo, 12, 13, 7), lambda g: lin(g, [(12,5),(10,10),(14,13),(11,20)], N, 2), mini(martillo, 17, 7, .55)); ic('tec_terremoto', 'madera', lambda g: [arco(g, 12, 18, r, 190, 350, '#ffe08a', 1) for r in (10, 7, 4)], mini(martillo, 12, 9, .7, 0)); ic('tec_juicio', 'oro', lambda g: [lin(g, [(x,1),(x,8)], '#fff0a8') for x in (5,19)], mini(martillo, 12, 12, .8, 180)); ic('tec_sismo', 'madera', lambda g: [pol(g, [(x,22),(x+3,22-h),(x+6,22)], '#c8a070') for x, h in ((1,7),(7,11),(13,15),(18,8))])
ic('tec_tempestad', 'gris', giro, mini(martillo, 12, 12, .6)); ic('tec_tenaz', 'azul', mini(escudo, 12, 12, 8), mini(martillo, 12, 12, .5)); ic('tec_vigor', 'verde', mini(martillo, 10, 11, .75), mini(corazon, 18, 17, 4, '#8df08a', '#d8ffd0')); ic('tec_pulmon', 'cian', mini(martillo, 10, 11, .75), reloj); ic('tec_yelmo', 'rojo', mini(martillo, 9, 9, .7), mini(craneo, 17, 16, 4.5)); ic('tec_clavar', 'gris', mini(martillo, 12, 7, .6, 180), lambda g: pol(g, [(9,15),(15,15),(12,23)], '#e8f0fa'))
ic('tec_estaca', 'verde', mini(flecha, 12, 9, 180, .8), lambda g: [pua(g, x, 22, h, 2, '#a8e07a') for x, h in ((4,6),(9,8),(15,8),(20,6))]); ic('tec_ignea', 'fuego', mini(flecha, 10, 13, 45), mini(llama, 17, 7, 5)); ic('tec_helada', 'cian', mini(flecha, 9, 14, 45), mini(copo, 17, 7, 5)); ic('tec_agil', 'cian', mini(flecha, 17, 9, 45, .7), mini(bota, 9, 14)); ic('tec_trueno', 'noche', mini(flecha, 9, 14, 45), mini(rayo, 17, 9, .75))
ic('tec_descarga', 'noche', *[mini(flecha, x, y, 180, .7) for x, y in ((6,9),(12,14),(18,8))]); ic('tec_corazon', 'rojo', mini(corazon, 12, 13, 8), mini(flecha, 12, 12, 45, 1.1)); ic('tec_andanada', 'oro', *[mini(flecha, 12+math.sin(R(a))*4, 13-math.cos(R(a))*3, a, .85) for a in (-60,-20,20,60)]); ic('tec_septica', 'veneno', mini(flecha, 10, 13, 45), mini(gota, 18, 8, 3.6, '#8ae04a')); ic('tec_halcon', 'oro', lambda g: pol(g, [(2,6),(9,9),(12,14),(15,9),(22,6),(17,15),(12,21),(7,15)], '#d8b080'), mini(flecha, 12, 11, 0, .75))
A = {}
def ar(i, f, *c): A[i] = (f, c)
ar('fuelle', 'cian', viento_); ar('semilla', 'fuego', lambda g: cir(g, 11, 14, 7, '#4a5068'), lambda g: cir(g, 8, 11, 1.5, '#a8b4d0'), lambda g: lin(g, [(14,8),(17,5)], '#e8dcc0', 2), mini(estrella, 19, 4, 4)); ar('brasero', 'fuego', mini(llama, 12, 9, 6), lambda g: pol(g, [(3,13),(21,13),(17,19),(7,19)], '#8a94a8'), lambda g: lin(g, [(8,19),(6,22)], '#8a94a8', 2), lambda g: lin(g, [(16,19),(18,22)], '#8a94a8', 2))
ar('espejo', 'azul', lambda g: cir(g, 12, 9, 7.5, '#d8a84a'), lambda g: cir(g, 12, 9, 5.5, '#8fe6ff'), lambda g: lin(g, [(9,10),(13,5)], '#ffffff', 2), lambda g: g.d.rectangle((11,17,13,22), fill='#d8a84a')); ar('arena', 'oro', lambda g: pol(g, [(6,4),(18,4),(12,12),(18,20),(6,20),(12,12)], '#cfe6f4'), lambda g: pol(g, [(8,6),(16,6),(12,11)], '#f0c050'), lambda g: pol(g, [(12,14),(16,19),(8,19)], '#f0c050'), lambda g: [g.d.rectangle((5,y,19,y+1), fill='#a06a38') for y in (2,20)])
ar('enjambre', 'fuego', *[mini(estrella, x, y, r) for x, y, r in ((6,7,4),(17,6,4.5),(12,13,5),(5,18,3.5),(19,17,4))]); ar('cuerno', 'rojo', lambda g: pol(g, [(2,7),(7,4),(9,10),(14,14),(21,15),(22,18),(14,20),(6,16)], '#ece0c4'), lambda g: pol(g, [(2,7),(7,4),(8,7),(4,10)], '#e8b030'), lambda g: lin(g, [(12,12),(10,18)], '#e8b030', 2), sube)
ar('escarchero', 'cian', lambda g: cir(g, 12, 12, 9, '#5aa8e0'), lambda g: cir(g, 8, 7, 1.6, '#ffffff'), mini(copo, 12, 12, 6)); ar('tormenta', 'noche', mini(nube, 12, 8, '#8a9ab8', '#c8d4ea'), mini(rayo, 12, 17, .65)); ar('tambor', 'madera', lambda g: pol(g, [(3,9),(21,9),(18,21),(6,21)], '#b0503a'), lambda g: g.d.ellipse((3,5,21,13), fill='#f0e0c0'), lambda g: [lin(g, [(x,12),(x+3,20)], '#f0c050') for x in (5,10,15)])
ar('raigambre', 'verde', raiz); ar('cienaga', 'veneno', frasco); ar('roble', 'madera', mini(escudo, 12, 12, 8.5, '#8a5a30', '#b8804a'), lambda g: cir(g, 12, 11, 2.5, '#c8d0e0')); ar('viento', 'cian', mini(bota, 14, 12, '#c87a3a', True))
ar('vela', 'morado', mini(estallido, 12, 12, 11, ('#7a2ab0','#b04ae0','#e0a0ff')), hueso); ar('colmena', 'oro', lambda g: [g.d.rectangle((12-w,y,12+w,y+3), fill=c) for w, y, c in ((3,3,'#e8b030'),(6,6,'#f8c848'),(7,10,'#e8b030'),(6,14,'#f8c848'),(4,18,'#e8b030'))], lambda g: cir(g, 12, 14, 2, N), mini(abeja, 20, 6), mini(abeja, 4, 16)); ar('alborada', 'verde', mini(corazon, 12, 12, 9), lambda g: (g.d.rectangle((11,8,13,16), fill='#ffffff'), g.d.rectangle((8,11,16,13), fill='#ffffff'))); ar('iman_a', 'fuego', mini(iman, 12, 14), mini(llama, 6, 3, 2.4), mini(llama, 18, 3, 2.4))
def peto(g, c, l):
    pol(g, [(8,3),(16,3),(22,7),(20,12),(17,10),(17,21),(7,21),(7,10),(4,12),(2,7)], c); pol(g, [(9,3),(15,3),(12,7)], N); lin(g, [(8,6),(8,19)], l)
ar('capa', 'noche', lambda g: pol(g, [(9,3),(15,3),(20,20),(16,22),(12,20),(8,22),(4,20)], '#b03a44'), lambda g: lin(g, [(9,6),(7,19)], '#e0707a'), lambda g: cir(g, 12, 5, 2, '#ffd45a'))
ar('cota', 'gris', lambda g: peto(g, '#b8c4d8', '#e8f0fa'), lambda g: [lin(g, [(9,y),(15,y)], '#7a8aa4') for y in (10,13,16,19)]); ar('tunica', 'morado', lambda g: peto(g, '#5aa8b8', '#a8e0ea'), lambda g: g.d.rectangle((7,14,17,15), fill='#e8b030'))
def hace(f, c, marco=None):
    b = fondo(f, marco)
    for q in c: g = G(); q(g); g.pon(b)
    im = b.resize((120,120), 0); m = Image.new('L', (120,120), 0); ImageDraw.Draw(m).rounded_rectangle((0,0,119,119), 15, fill=255); im.putalpha(m); return im
if __name__ == '__main__':
    L = [('h_'+k, v, None) for k, v in I.items()] + [('a_'+k, v, (232,184,74,255)) for k, v in A.items()]
    for n, (f, c), m in L: hace(f, c, m).save(f'iconos/{n}.png')
    print(len(L), 'iconos')
