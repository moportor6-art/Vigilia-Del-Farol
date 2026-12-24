#!/usr/bin/env bash
# Arma el paquete de mapas en builds/paquetes y escribe paquetes.json. Si los mapas no cambian, el archivo es el mismo
cd "$(dirname "$0")/.."; mkdir -p builds/paquetes
M=$(cat modelos/mapa_* | md5sum | cut -c1-8); F=mapas-$M.pck
[ -f builds/paquetes/$F ] || { rm -f builds/paquetes/mapas-*; SAL=$PWD/builds/paquetes/$F godot --headless -s tools/paquete.gd 2>&1 | grep mapa_; }
python3 - "$F" <<'P'
import json,sys,glob,hashlib,os
f=sys.argv[1]; d=open('builds/paquetes/'+f,'rb').read()
json.dump({'mapas':{'file':f,'size':len(d),'md5':hashlib.md5(d).hexdigest(),'trae':sorted(glob.glob('modelos/mapa_*'))}},open('paquetes.json','w'))
print('paquete',f,round(len(d)/1e6,2),'MB')
P
