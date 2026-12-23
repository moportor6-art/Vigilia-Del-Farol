#!/bin/bash
# Mosaico de clases haciendo algo. uso: clases_foto.sh salida.jpg CUADROS "acción" [vista] [zona] [clases...]
S=$1; N=$2; X=$3; V=${4:-0}; Z=${5:-bosque}; shift $(( $# < 5 ? $# : 5 )); CL=${@:-vigia lenador cazadora farolero sombra campanera boticaria raizal guardian escarcha lancera ballestero}
G=~/.local/share/godot/app_userdata/"Vigilia del Farol"/vigilia.json; echo '{"creado": true}' > "$G"
T=$'\t'; W=$(mktemp -d); i=0; L=""
for c in $CL; do i=$((i+1)); E="var D=load(\"res://scripts/data.gd\");;var C=load(\"res://scripts/clases.gd\");;for z in load(\"res://scripts/zonas.gd\").ORDEN:;;${T}m.datos[\"zonas\"][z]=3;;m.datos[\"zona\"]=\"$Z\";;m.datos[\"sel\"]={\"modo\":\"noche\",\"osc\":0,\"con\":\"\"};;m.datos[\"pjs\"]=[C.nuevo(\"$c\")];;D.usa_pj(m.datos,0);;m.jugar();;var g=m.game;;D.aj[\"vista\"]=$V;;g.set_process(false);;g.xp=-9999;;g.inv=999.0;;g.t=60.0;;for i in 10:;;${T}g.spawn=9.0;;${T}g._process(0.05);;for q in 7:;;${T}var e=g.crear(g.z[\"esp\"][\"andar\"][0],g.pos+Vector2.from_angle(q*0.9-2.3)*3.2,80.0);;${T}e.vel=0.1;;$X;;for i in $N:;;${T}g.spawn=9.0;;${T}g._process(0.016);;h.hide()"
timeout 170 env SAL=$W/$i.png ESPERA=2 EXPR="$E" xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --resolution 1280x720 -s tools/ver_pantalla.gd 2>&1 | grep -E 'SCRIPT|SHADER' -A2 | head -4 &
[ $((i%2)) = 0 ] && wait; L="$L $W/c$i.png"; done; wait
for k in $(seq 1 $i); do convert $W/$k.png -gravity center -crop 700x520+0+0 +repage -resize 460x $W/c$k.png; done; montage $L -tile 4x -geometry +2+2 $S; rm -r $W
