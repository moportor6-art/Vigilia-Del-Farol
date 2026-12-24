"""Iconos de habilidad dibujados aquí, punto a punto (20x20), para lo que Veloren no tiene. Uso: iconos_propios.py"""
import math
from PIL import Image, ImageDraw
T = 20
def lienzo(a, b):                      # fondo en dos tonos con borde, como los de Veloren
    im = Image.new('RGB', (T, T)); p = im.load()
    A = [int(a[i:i+2], 16) for i in (0, 2, 4)]; B = [int(b[i:i+2], 16) for i in (0, 2, 4)]
    for y in range(T):
        for x in range(T):
            k = min(1, math.hypot(x-9.5, y-9.5)/12); k = int(k*4)/4
            p[x, y] = tuple(round(A[i]*(1-k)+B[i]*k) for i in range(3))
    return im, ImageDraw.Draw(im)
N = '#10131c'
def bola(d, x, y, r, c, luz, som):
    d.ellipse((x-r, y-r, x+r, y+r), fill=c, outline=N); d.arc((x-r+1, y-r+1, x+r-1, y+r-1), 10, 110, fill=som)
    d.rectangle((x-r//2-1, y-r//2-1, x-r//2, y-r//2), fill=luz)
def nova():
    im, d = lienzo('2f6fb0', '14284a')
    for i in range(8):
        a = math.tau*i/8; c, s = math.cos(a), math.sin(a)
        d.line((9.5+c*4, 9.5+s*4, 9.5+c*9, 9.5+s*9), fill='#eafaff'); d.line((9.5+c*5-s, 9.5+s*5+c, 9.5+c*8, 9.5+s*8), fill='#8fd4ff')
    d.ellipse((5, 5, 14, 14), outline='#bfeaff'); d.ellipse((8, 7, 11, 12), fill='#ffb14a', outline=N); return im
def orbe():
    im, d = lienzo('3a4f9a', '161d40')
    for x, y in ((2, 5), (4, 15), (16, 3), (17, 13), (1, 10)): d.point((x, y), fill='#dff4ff')
    bola(d, 10, 10, 6, '#7cc4f4', '#ffffff', '#3f7fc4')
    d.line((10, 7, 10, 13), fill='#eafaff'); d.line((7, 10, 13, 10), fill='#eafaff'); d.point([(8, 8), (12, 8), (8, 12), (12, 12)], fill='#eafaff'); return im
def burbujas():
    im, d = lienzo('3c6a34', '16301a')
    bola(d, 7, 12, 5, '#8fe050', '#f4ffd8', '#4f9a2c'); bola(d, 14, 7, 3, '#a8f070', '#f4ffd8', '#5fae38'); bola(d, 15, 15, 2, '#c4ff8a', '#ffffff', '#6fc040'); d.point([(5, 4), (6, 3), (10, 3)], fill='#c4ff8a'); return im
def tormenta():
    im, d = lienzo('4a4a86', '1b1b38')
    d.rectangle((8, 1, 11, 3), fill='#a87444', outline=N); d.rectangle((7, 4, 12, 6), fill='#bcd8ea', outline=N)
    d.ellipse((3, 6, 16, 18), fill='#5c7fb8', outline=N); d.arc((4, 7, 15, 17), 180, 270, fill='#dcefff')
    d.polygon([(11, 7), (6, 13), (9, 13), (8, 17), (13, 11), (10, 11)], fill='#fff27a', outline='#c08a20'); return im
def hoja(d, x, y, a, l, c, o):
    ca, s = math.cos(a), math.sin(a); P = [(0, 0), (l*.4, -l*.38), (l, 0), (l*.4, l*.38)]
    d.polygon([(x+u*ca-v*s, y+u*s+v*ca) for u, v in P], fill=c, outline=o); d.line((x, y, x+l*.8*ca, y+l*.8*s), fill=o)
def hojas():
    im, d = lienzo('3f7f6a', '153430')
    d.arc((3, 3, 16, 16), 200, 330, fill='#d8ffe8'); d.arc((3, 3, 16, 16), 20, 150, fill='#d8ffe8')
    for i, c in enumerate(('#8fd84a', '#c8e04a', '#e8a83a')): hoja(d, 9.5+2*math.cos(math.tau*i/3), 9.5+2*math.sin(math.tau*i/3), math.tau*i/3+.7, 10, c, '#2c4a18')
    return im
def flor():
    im, d = lienzo('4f8a4a', '1b3a24')
    d.line((9, 12, 9, 19), fill='#2c6a24', width=2); hoja(d, 10, 17, -.5, 6, '#7ad04a', '#2c4a18'); hoja(d, 9, 17, math.pi+.5, 6, '#7ad04a', '#2c4a18')
    for i in range(6): a = math.tau*i/6; x, y = 9.5+4*math.cos(a), 7.5+4*math.sin(a); d.ellipse((x-2.3, y-2.3, x+2.3, y+2.3), fill='#ff9ad0', outline='#8a3468')
    d.ellipse((7, 5, 12, 10), fill='#ffd76a', outline='#b07a20'); return im
def trebol():
    im, d = lienzo('8a7a30', '3a3012')
    d.line((10, 11, 13, 18), fill='#2c6a24', width=2)
    for x, y in ((6, 5), (13, 5), (6, 12), (13, 12)): d.ellipse((x-3, y-3, x+3, y+3), fill='#5cc84a', outline='#1c4a1c'); d.point((x-1, y-1), fill='#c8ffa8')
    d.rectangle((8, 7, 11, 10), fill='#5cc84a'); d.line((9, 5, 9, 12), fill='#2f8a2c'); d.line((6, 8, 13, 8), fill='#2f8a2c'); return im
def cuaderno():
    im, d = lienzo('4a6a9a', '1a2740')
    d.polygon([(2, 5), (9, 7), (9, 17), (2, 15)], fill='#f0e2c0', outline=N); d.polygon([(17, 5), (10, 7), (10, 17), (17, 15)], fill='#fff4d8', outline=N)
    for y in (8, 10, 12): d.line((4, y, 7, y+1), fill='#a08a60'); d.line((12, y+1, 15, y), fill='#a08a60')
    d.line((2, 16, 9, 18), fill='#a0522d'); d.line((17, 16, 10, 18), fill='#a0522d'); d.polygon([(13, 0), (14, 3), (17, 3), (15, 5)], fill='#ffb14a'); return im
if __name__ == '__main__':
    for n, f in dict(nova_h=nova, orbe_h=orbe, burbujas=burbujas, tormenta=tormenta, hojas=hojas, flor=flor, g_suerte=trebol, g_xp=cuaderno).items():
        im = f().resize((120, 120), 0).convert('RGBA'); m = Image.new('L', (120, 120), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, 119, 119), 15, fill=255); im.putalpha(m); im.save(f'iconos/h_{n}.png')
