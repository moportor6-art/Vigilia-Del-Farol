# Genera todos los sonidos y la música del juego (síntesis propia)
import numpy as np, wave, subprocess, os
R=32000; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio'); rng=np.random.default_rng(7)
def T(d): return np.arange(int(R*d))/R
def save(n,x,peak=.8,q=5):
    x=x/np.max(np.abs(x))*peak; p='/tmp/_a.wav'
    with wave.open(p,'wb') as w:
        w.setnchannels(1 if x.ndim==1 else 2); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-loglevel','error','-y','-i',p,'-c:a','libvorbis','-q:a',str(q),f'{O}/{n}.ogg'],check=True)
def lp(x,k): return np.convolve(x,np.ones(k)/k,'same')
def sweep(a,b,d): t=T(d); f=a*(b/a)**(t/d); return np.sin(2*np.pi*np.cumsum(f)/R)
def env(d,a=.005,p=4): t=T(d); return np.minimum(t/a,1)*np.exp(-p*t/d)
def noise(d): return rng.standard_normal(int(R*d))
def bell(f,d): t=T(d); return sum(np.sin(2*np.pi*f*m*t)*np.exp(-t*(2+m)/d*1.4)*g for m,g in [(1,1),(2.01,.5),(2.76,.35),(5.4,.15)])
def seq(parts,step):
    n=max(int(R*step*i)+len(p) for i,p in enumerate(parts)); o=np.zeros(n)
    for i,p in enumerate(parts): o[int(R*step*i):int(R*step*i)+len(p)]+=p
    return o
save('tajo',(noise(.22)-lp(noise(.22),9))*env(.22,.04,5)*.6+sweep(700,200,.22)*env(.22)*.3,.5)
save('golpe',lp(noise(.12),12)*env(.12,.001,6)*3+sweep(190,70,.12)*env(.12),.6)
save('muerte',lp(noise(.3),25)*env(.3,.002,6)*5+sweep(300,60,.3)*env(.3)*.5,.6)
save('ascua',bell(1250,.18)*env(.18,.002,3),.35)
save('disparo',sweep(900,380,.16)*env(.16)+noise(.16)*env(.16)*.15,.4)
save('campana',bell(330,1.6),.6)
save('nivel',seq([bell(f,.9) for f in (440,554,659,880)],.09),.6)
save('herida',sweep(260,90,.28)*env(.28)+lp(noise(.28),6)*env(.28)*.8,.7)
save('esquiva',lp(noise(.28),4)*np.sin(np.pi*T(.28)/.28)**2,.45)
save('fulgor',sweep(120,1400,.9)*env(.9,.3,3)+bell(660,.9)+lp(noise(.9),5)*env(.9,.2,4),.8)
save('tisana',seq([sweep(300+90*i,520+90*i,.1)*env(.1) for i in range(4)],.09),.5)
t=T(1.8); save('jefe',(np.sign(np.sin(2*np.pi*58*t+2*np.sin(2*np.pi*5*t)))*.3+np.sin(2*np.pi*87*t))*np.sin(np.pi*t/1.8)**.6+lp(noise(1.8),30)*2*np.sin(np.pi*t/1.8),.8)
save('boton',bell(700,.08)*env(.08),.3)
save('estallido',lp(noise(.7),18)*env(.7,.002,6)*6+sweep(120,35,.7)*env(.7),.8)
bpm=84; b=60/bpm; bars=16; N=int(R*b*4*bars); L=np.zeros(N); Rr=np.zeros(N)
def put(x,at,g,pan=0):
    i=np.arange(int(at*R),int(at*R)+len(x))%N
    np.add.at(L,i,x*g*(1-pan)); np.add.at(Rr,i,x*g*(1+pan))
def hz(m): return 440*2**((m-69)/12)
def pluck(m,d=1.6):
    f=hz(m); t=T(d); return sum(np.sin(2*np.pi*f*k*t)*np.exp(-t*(2.2+k*1.3))/k for k in range(1,7))*np.minimum(t/.004,1)
chords=[[50,57,62,65],[48,55,60,64],[45,52,57,60],[43,50,55,59]]*2+[[50,57,62,65],[53,57,60,65],[48,55,60,64],[45,52,57,60]]*2
mel=[74,None,77,76,None,72,74,None,71,None,72,74,None,67,69,None]
for i,c in enumerate(chords):
    s=i*4*b; d=4*b+1.2; t=T(d); e=np.minimum(t,1)*np.minimum((d-t)/1.2,1)
    for j,m in enumerate(c):
        put((np.sin(2*np.pi*hz(m)*t)+.4*np.sin(2*np.pi*hz(m)*1.004*t)+.2*np.sin(4*np.pi*hz(m)*t))*e,s,.05,(j-1.5)*.25)
    for k in range(8): put(pluck(c[[0,2,1,3,2,3,1,2][k]]+(12 if k%2 else 0)),s+k*b/2,.11,.35*(-1)**k)
    if i>=4:
        for k in range(8):
            m=mel[(k+8*(i%2))%16]
            if m and rng.random()<.85: put(pluck(m,2.2),s+k*b/2,.13,-.1)
    for k,g in [(0,1),(1.5,.5),(2,.8),(3.5,.45)]:
        put(sweep(95,45,.35)*env(.35,.002,5),s+k*b,.32*g)
        put(lp(noise(.05),3)*env(.05),s+(k+.5)*b,.035,.4)
save('musica',np.stack([L,Rr],1),.7,5)
