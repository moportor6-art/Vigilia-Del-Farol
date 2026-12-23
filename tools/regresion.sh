# tools/regresion.sh — lógica, controles, ajustes y pantallas con partida limpia
cd "$(dirname $0)/.."; U=~/.local/share/godot/app_userdata/"Vigilia del Farol"
R(){ echo '{"creado": true}' > "$U/vigilia.json"; "$@" > /tmp/reg.log 2>&1; grep -E 'FALLA|SCRIPT' -A1 /tmp/reg.log | sort | uniq -c | head -8; echo "$N: $(grep -c ^BIEN /tmp/reg.log)"; }
X="xvfb-run -a -s '-screen 0 1280x720x24' godot --audio-driver Dummy --resolution 1280x720"
N=logica SOLO=logica R timeout 260 godot --headless --audio-driver Dummy -s tools/prueba05.gd
N=controles R timeout 120 bash -c "$X -s tools/controles.gd"
N=ajustes R timeout 120 bash -c "$X -s tools/ajustes_prueba.gd"
N=pantallas SOLO=pantallas R timeout 250 bash -c "$X -s tools/prueba05.gd"
echo '{"creado": true}' > "$U/vigilia.json"
