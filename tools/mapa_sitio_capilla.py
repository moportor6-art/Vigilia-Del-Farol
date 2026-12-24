# el mar entró en la capilla: corales en el agua, conchas en la arena, faroles de concha en los puentes
P2=np.pi/2
for x,y in [(sx*76,sy*76) for sx in (-1,1) for sy in (-1,1)]: pon('d_pilar1',x,y,rng.uniform(0,6),1.2,1.5); [pon('x_b_sea_lantern',x+9*np.cos(a),y+9*np.sin(a),a,1.,1.) for a in np.arange(4)*P2+.78]
for s in (-1,1):
    for t in (-1,1):
        for i in (46,64,96,112): pon('x_o_lantern_seashell_lantern',10.5*s,i*t,0,1.,1.); pon('x_o_lantern_seashell_lantern',i*t,10.5*s,P2,1.,1.)
CO=['x_o_coral_pink_birdsnest_coral_0','x_o_coral_red_sea_fan_1','x_o_coral_yellow_gorgonian_0','x_o_coral_plating_acropora_2','x_o_coral_purp_0','x_o_coral_green_brain_coral_1','x_o_coral_blue_ricordea_2']
def moja(x,y): return LIQ[int(cx+x),int(cy+y)]==1
n=0
for k in range(9000):
    x,y=rng.uniform(-124,124,2)
    if moja(x,y): n+=pon(CO[rng.integers(0,len(CO))] if rng.random()<.6 else 'x_o_grass_seagrass_%d'%rng.integers(0,5),x,y,rng.uniform(0,6.3),rng.uniform(1.,1.6),0)
    if n>230: break
n=0
for k in range(3000):
    x,y=rng.uniform(-124,124,2)
    if moja(x,y) or np.hypot(x,y)<46 or min(abs(x),abs(y))<11: continue
    c=rng.random(); n+=pon('d_concha' if c<.4 else 'd_palma%d'%rng.integers(1,3) if c<.55 else 'd_junco2' if c<.8 else 'd_coral%d'%rng.choice([1,4]),x,y,rng.uniform(0,6.3),rng.uniform(.8,1.1),1.2 if .4<=c<.55 else 0 if c<.8 else 1.)
    if n>150: break
