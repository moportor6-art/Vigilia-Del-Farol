# el culto: pendones y cirios en las avenidas, biblioteca en las salas de columnas, altares en los ruedos
P2=np.pi/2
for s in (-1,1):
    for t in (-1,1):
        for i in range(38,126,12):
            for e in (0,1): 
                a,b=(8.5*s,i*t) if e==0 else (i*t,8.5*s)
                pon('d_pendon' if (i//12)%2 else 'd_cirios',a,b,(P2 if s>0 else -P2) if e==0 else (np.pi if s>0 else 0),1.,1.)
for i in range(5): a=P2+2*np.pi*i/5; pon('d_cirios',27*np.cos(a),27*np.sin(a),0,1.4,1.)
for x,y in ((-63,63),(63,-63)):
    pon('d_altar',x,y,0,1.,2.)
    for i in range(7): a=2*np.pi*i/7; pon('d_cirios',x+26*np.cos(a),y+26*np.sin(a),a,1.2,1.); pon('d_pendon',x+30*np.cos(a+.45),y+30*np.sin(a+.45),a+.45+P2,1.,1.)
for x,y in ((63,63),(-63,-63)):
    n=0
    for k in range(400):
        u,w=rng.integers(-34,35,2)
        if abs(u)<8 or abs(w)<8: continue
        n+=pon(('x_o_furniture_bookshelf_middle_%d'%rng.integers(0,3)) if k%3 else 'x_o_chests_chest_skull_0' if k%2 else 'd_cirios',x+u,y+w,rng.integers(0,4)*P2,1.,1.3)
        if n>26: break
n=0
for k in range(900):
    x,y=rng.uniform(-124,124,2); n+=pon('x_o_bone_bone_%d'%rng.integers(1,6),x,y,rng.uniform(0,6.3),1.,0)
    if n>70: break
