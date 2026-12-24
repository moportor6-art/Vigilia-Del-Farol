# la fragua hundida: yunques, fraguas y carbón en las islas; ascuas y huesos por el suelo
P2=np.pi/2
def seco(x,y,m=3): i,j=int(cx+x),int(cy+y); return not LIQ[i-m:i+m+1,j-m:j+m+1].any()
for i in range(6):
    a=2*np.pi*i/6+.3; x,y=68*np.cos(a),68*np.sin(a); pon(['x_o_furniture_forge_0','x_o_crafting_station_anvil','d_fuegob'][i%3],x,y,-a,1.,1.6); [pon(['x_o_furniture_barrel_wood_coal','x_o_mineral_deposit_coal_1','d_cirios'][k%3],x+6*np.cos(k*2.1),y+6*np.sin(k*2.1),k,1.,1.) for k in range(4)]
n=0
for k in range(4000):
    x,y=rng.uniform(-126,126,2)
    if not seco(x,y) or np.hypot(x,y)<17: continue
    c=rng.random(); n+=pon('d_quem%d'%rng.integers(1,3) if c<.16 else 'd_fuegob' if c<.24 else ['d_ascuas','d_muerta1','d_muerta2','d_hueso1','x_o_ember_1'][rng.integers(0,5)],x,y,rng.uniform(0,6.3),rng.uniform(.8,1.1),1.2 if c<.24 else 0)
    if n>240: break
