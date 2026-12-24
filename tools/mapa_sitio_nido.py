# huevos en los nidos, telas a los lados y setas que alumbran
P2=np.pi/2
for k,(x,y,r) in enumerate([(58*np.cos(2*np.pi*i/5+.5),58*np.sin(2*np.pi*i/5+.5),18) for i in range(5)]+[(103*np.cos(2*np.pi*i/8+.1),103*np.sin(2*np.pi*i/8+.1),15) for i in range(8)]):
    pon('d_huevo2',x,y,rng.uniform(0,6),1.5,1.8)
    for i in range(7): a=rng.uniform(0,6.3); q=rng.uniform(4,r-2); pon('d_huevo%d'%rng.integers(1,3),x+q*np.cos(a),y+q*np.sin(a),a,rng.uniform(.8,1.2),1.)
dm_=nd.distance_transform_edt(~mur); n=0
for k in range(6000):
    x,y=rng.uniform(-124,124,2); i,j=int(cx+x),int(cy+y); d_=dm_[i,j]
    if d_<1.2 or d_>9: continue
    c=rng.random()
    if d_<3.2: n+=pon('x_o_cave_cave_lantern_plant_%d'%rng.integers(0,3) if c<.35 else 'd_huevo1' if c<.5 else 'd_cueva%d'%rng.integers(1,4),x,y,rng.uniform(0,6.3),rng.uniform(.9,1.3),0 if c>=.5 else .8)
    elif c<.5: n+=pon(['x_o_bone_bone_2','d_azul1','d_azul2','x_o_cave_mushroom_%d'%rng.integers(0,12),'d_hueso2'][rng.integers(0,5)],x,y,rng.uniform(0,6.3),1.,0)
    if n>330: break
n=0
for k in range(3000):
    x,y=rng.uniform(-120,120,2); i,j=int(cx+x),int(cy+y)
    if not 2.2<dm_[i,j]<3.6: continue
    gx,gy=dm_[min(i+1,X-1),j]-dm_[i-1,j],dm_[i,min(j+1,Y-1)]-dm_[i,j-1]; n+=pon('d_tela',x,y,np.arctan2(gx,-gy),1.3,1.2)
    if n>40: break
