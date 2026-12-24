# lo que hay dentro y fuera del templo haniwa (lo ejecuta mapa_sitio.py)
P=86
# altar en cada sala: general de barro mirando a la puerta, con vasijas alrededor
for i in (-1,0,1):
    for j in (-1,0,1):
        if i==j==0: continue
        pon('d_est_mariscal',i*P,j*P,np.pi,.95,2.4)
        for k in range(4): a=np.pi/4+k*np.pi/2; pon('x_o_chests_chest_haniwa_urn',i*P+6*np.cos(a),j*P+6*np.sin(a),a,1.,1.)
        for s in (-1,1):                 # guardias a los lados de cada puerta
            for x,y,g in ((32,11*s,np.pi/2),(-32,11*s,-np.pi/2),(11*s,32,np.pi),(11*s,-32,0)): pon('d_est_haniwa_guardia',i*P+x,j*P+y,g,1.,1.1)
# el ejército: filas de estatuas en las avenidas
for s in (-1,1):
    for t in (-1,1):
        for a in range(5):
            for b in (0,1): pon('d_est_haniwa_'+('soldado','arquero')[a%2],s*(P/2-6+12*b),t*(60+a*9),0 if t>0 else np.pi,1.,1.); pon('d_est_haniwa_'+('arquero','soldado')[a%2],t*(60+a*9),s*(P/2-6+12*b),np.pi/2*t,1.,1.)
n=0
while n<46:
    x,y=rng.uniform(-134,134,2)
    if S[int(cx+x),int(cy+y)] or min(abs(x),abs(y))<8 or min(abs(abs(x)-P/2),abs(abs(y)-P/2))<5: continue
    n+=pon('d_'+['pino2','ocre1','ocre2','alamo1'][rng.integers(0,4)],x,y,rng.uniform(0,6.3),rng.uniform(.75,1.05),1.3)
n=0
while n<360:
    x,y=rng.uniform(-134,134,2)
    if S[int(cx+x),int(cy+y)] or min(abs(x),abs(y))<8 or min(abs(abs(x)-P/2),abs(abs(y)-P/2))<4: continue
    n+=pon('d_'+['pasto1','pasto2','helecho1','flor1','florblanca'][rng.choice(5,p=[.35,.3,.15,.1,.1])],x,y,rng.uniform(0,6.3),rng.uniform(.8,1.2),0)
