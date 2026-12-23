# Ambientes en bucle, síntesis propia
import numpy as np, os; import importlib.util as U
import wave,subprocess
R=32000; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio'); g=np.random.default_rng(3); D=12; N=R*D
def ruido(lo,hi,p=0):
    f=np.fft.rfftfreq(N,1/R); X=(g.standard_normal(len(f))+1j*g.standard_normal(len(f)))*((f>lo)&(f<hi))/np.maximum(f,30)**p
    x=np.fft.irfft(X,N); return x/np.abs(x).max()
def onda(c): # modulación periódica: el bucle no salta
    t=np.arange(N)/N*2*np.pi; return .5+.5*sum(np.sin(k*t+g.uniform(0,6))/k for k in c)/sum(1/k for k in c)
def gotas(n,f0,f1,d):
    x=np.zeros(N); t=np.arange(int(R*d))/R
    for _ in range(n):
        i=(g.integers(N)+np.arange(len(t)))%N; x[i]+=np.sin(2*np.pi*g.uniform(f0,f1)*t)*np.exp(-t*8/d)*g.uniform(.2,1)
    return x/np.abs(x).max()
def save(n,x,p=.5):
    x=x/np.abs(x).max()*p
    with wave.open('/tmp/_b.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-loglevel','error','-y','-i','/tmp/_b.wav','-c:a','libvorbis','-q:a','1',f'{O}/a_{n}.ogg'],check=True)
v=ruido(80,900,1)
save('bosque',v*onda([1,3,4])+.12*gotas(60,1800,3200,.05)); save('marjal',ruido(700,9000,.4)*.6+.35*gotas(260,500,1400,.06)); save('dunas',ruido(200,2600,.8)*onda([1,2,5]))
save('cumbre',(ruido(300,1300,.6)*onda([2,3])+v*.6)); save('galerias',v*.35+.5*gotas(26,700,1900,.35)); save('costa',ruido(60,3500,.7)*onda([2,2])**2)
save('selva',ruido(2200,7000,.2)*.35*onda([3,5])+.5*gotas(90,2400,4600,.05)+.25*gotas(40,500,900,.12)); save('quemada',ruido(40,400,1.1)*onda([1,2])+.4*gotas(150,900,5000,.02))
save('cielo',ruido(250,1800,.7)*onda([1,3,4])+.12*gotas(18,1200,2200,.6)); save('fondo',ruido(40,320,1.2)*onda([1,2])+.3*gotas(70,300,900,.14))
