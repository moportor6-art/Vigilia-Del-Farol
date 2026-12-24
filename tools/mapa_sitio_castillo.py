# lo que hay dentro y fuera del castillo (lo ejecuta mapa_sitio.py)
P2=np.pi/2
for x in (-24,-12,12,24):
    for s in (-1,1): pon('x_b_terracotta_statue',x,8*s,0 if s>0 else np.pi,1.,1.6)
for x in range(-27,28,6):
    for s in (-1,1):
        if abs(x)>9: pon('x_o_furniture_bookshelf_middle_%d'%(abs(x)//6%3),x,15.4*s,0 if s>0 else np.pi,1.,1.2)
for x in (-18,18):
    for s in (-1,1): pon('x_o_furniture_diningtable_wood_woodland_round',x,11.5*s,0,1.,1.5)
# cementerio: dos cuartos del patio
for ox,oy in ((-52,-34),(52,34),(-46,40),(46,-40)):
    for i in range(5):
        for j in range(4): pon('x_o_grave_grave_%d'%rng.integers(0,7),ox+(i-2)*5+rng.normal(0,.4),oy+(j-1.5)*6+rng.normal(0,.4),rng.normal(0,.12),1.,1.)
n=0
while n<34:
    x,y=rng.uniform(-135,135),rng.uniform(-130,130)
    if abs(x)<7 or abs(y)<7: continue
    n+=pon('d_quem%d'%rng.integers(1,3),x,y,rng.uniform(0,6.3),rng.uniform(.8,1.3),1.2)
n=0
while n<170:
    x,y=rng.uniform(-140,140),rng.uniform(-136,130)
    ix,iy=int(cx+x),int(cy+y)
    if S[ix,iy] or abs(x)<6 or abs(y)<6: continue
    n+=pon('d_'+['muerta1','muerta2','hueso1','pasto2'][rng.choice(4,p=[.45,.35,.05,.15])],x,y,rng.uniform(0,6.3),rng.uniform(.8,1.2),0)
