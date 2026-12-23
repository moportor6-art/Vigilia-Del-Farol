#!/usr/bin/env bash
# tools/ensayo.sh VERSION: instala la capa sobre el juego base publicado, con una partida anterior, y arranca
V=$1; O=/tmp/ens_$V; mkdir -p $O; cd /home/claude/cubos; bash tools/publicar_capa.sh "$V" ensayo $O windows | head -2
H=$O/home; U="$H/godot/app_userdata/Vigilia del Farol"; mkdir -p "$U/actualizador"
cp $O/capa-$V-windows.pck "$U/actualizador/"; M=$(md5sum $O/capa-$V-windows.pck | cut -c1-32)
S=$(grep -o 'user://actualizador/[a-z_.]*json\|"[a-z]*\.json"' scripts/updater.gd | head -1 | tr -d '"'); S=${S##*/}
echo "{\"base\":\"0.55\",\"file\":\"capa-$V-windows.pck\",\"md5\":\"$M\",\"version\":\"$V\"}" > "$U/actualizador/$S"
cp tools/partida_vieja.json "$U/vigilia.json" 2>/dev/null
XDG_DATA_HOME=$H timeout 120 xvfb-run -a -s "-screen 0 1280x720x24" godot --main-pack builds/base/base-0.55-windows.pck --audio-driver Dummy --resolution 1280x720 -s $PWD/tools/ensayo.gd 2>&1 | grep -E 'ENSAYO|SCRIPT|gd:|no es v' | head -12
