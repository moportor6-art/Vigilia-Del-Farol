"""Sonidos grabados de Veloren con autor y licencia conocidos (los "Unknown" y los que no están en credits.ron se quedan fuera).
Uso: sonidos.py CARPETA_assets  ->  audio/s_*.ogg y la tabla de créditos por pantalla"""
import sys,os,subprocess,random,numpy as np
sys.path.insert(0,os.path.dirname(__file__)); import licencias
A=sys.argv[1]; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','audio'); L=licencias.lee(A); S=A+'/voxygen/audio/sfx/'; R=32000; usa={}
def lee(f):
    assert f in L and 'Unknown' not in L[f][0],f
    usa.setdefault((L[f][0].split(', ')[-1],L[f][1]),[]).append(f)
    return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',S+f,'-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True,check=True).stdout,np.float32)
def pon(n,x,p=.7,q=3):
    x=x/max(1e-6,np.abs(x).max())*p
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis','-q:a',str(q),f'{O}/s_{n}.ogg'],input=x.astype(np.float32).tobytes(),check=True)
# río: Veloren suelta granos cortos de agua al azar; aquí quedan en un bucle de 10 s
random.seed(4); g=[lee(f) for f in sorted(L) if 'running_water' in f]; N=R*10; r=np.zeros(N)
for k in range(520):
    x=random.choice(g); i=np.arange(random.randrange(N),0+N*2)[:len(x)]%N; w=np.hanning(len(x)+2)[1:-1]
    r[i]+=x[:len(i)]*w[:len(i)]*random.uniform(.4,1)
pon('rio',r,.5)
for i in range(1,11): pon(f'pajaro_{i}',lee(f'ambient/birdcall_{i:02d}.ogg')[:R*6],.6,2)
for i in range(1,4): pon(f'grillo_{i}',lee(f'ambient/crickets_{i}.ogg'),.5)
f=lee('ambient/fire.ogg')[:R*12].copy(); n=R//2; w=np.linspace(0,1,n); f[:n]=f[:n]*w+f[-n:]*(1-w); pon('fuego',f[:-n],.5,2)
for n,d in {'laud':'lute','flauta':'flute','tambor':'wildskin_drum'}.items():
    l=sorted(k for k in L if k.startswith(f'instrument/{d}/'))
    for i,k in enumerate(l[:12]): pon(f'{n}_{i+1}',lee(k),.7,2)
    print(n,len(l))
U={'llama':'abilities/flame_cloak.ogg','pira':'abilities/pyroclasm_bolt.ogg','carga_f':'abilities/pyroclasm_charge.ogg','soplo':'abilities/fire_breath.ogg','bomba':'abilities/napalm_strike.ogg','embate_f':'abilities/fire_dash.ogg',
 'aura':'abilities/sceptre_aura.ogg','sismo_1':'abilities/minotaur_smash_1.ogg','sismo_2':'abilities/minotaur_smash_2.ogg','escudo':'weapon/shield_out.ogg','tajo_l':'abilities/sword_dash.ogg','aturde_1':'character/stunned_1.ogg','aturde_2':'character/stunned_2.ogg','aturde_3':'character/stunned_3.ogg',
 'aire_1':'character/catch_air_1.ogg','aire_2':'character/catch_air_2.ogg','aire_3':'character/catch_air_3.ogg','chapuzon':'footsteps/splash_medium.ogg','aullido_1':'utterance/wolf_angry1.ogg','aullido_2':'utterance/wolf_angry3.ogg','gemido_1':'utterance/wendigo_calm1.ogg','gemido_2':'utterance/wendigo_calm3.ogg','ogro_1':'utterance/ogre_angry1.ogg','ogro_2':'utterance/ogre_angry2.ogg','cabra':'utterance/goat_calm1.ogg','leon':'utterance/lion_hurt1.ogg'}
for n,k in U.items(): pon(n,lee(k),.75)
t='\n'.join(f'- {a} ({l}): '+', '.join(sorted({os.path.basename(x)[:-4] for x in f if 'running_water' not in x}))+(', running_water (27)' if any('running' in x for x in f) else '') for (a,l),f in sorted(usa.items()))
open(O+'/../tools/creditos_sonido.txt','w').write(t); print(t)
print(sum(os.path.getsize(f'{O}/{f}') for f in os.listdir(O) if f.startswith('s_') and f.endswith('.ogg'))//1024,'KB')
