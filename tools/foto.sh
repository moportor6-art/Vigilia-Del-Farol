# tools/foto.sh salida.png "expr" cuadros
echo '{"creado": true}' > ~/.local/share/godot/app_userdata/"Vigilia del Farol"/vigilia.json
SAL=$1 ESPERA=${3:-8} EXPR="$2" timeout 120 xvfb-run -a -s "-screen 0 1280x720x24" godot --audio-driver Dummy --resolution 1280x720 -s tools/ver_pantalla.gd 2>&1 | grep -E 'SCRIPT|gd:' | head -4
