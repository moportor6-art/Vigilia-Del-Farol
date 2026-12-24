# tools/red.sh [wifi|ws://...] — cooperativo entre dos procesos
V=${1:-wifi}; rm -f /tmp/codigo.txt
for R in host une; do mkdir -p /tmp/u_$R; done
XDG_DATA_HOME=/tmp/u_host ROL=host VIA=$V SOLO=red timeout 200 godot --headless --audio-driver Dummy -s tools/prueba_red.gd > /tmp/red_host.log 2>&1 &
sleep 4
XDG_DATA_HOME=/tmp/u_une ROL=une VIA=$V SOLO=red timeout 200 ${PRE:-} godot ${VEO:---headless} --audio-driver Dummy -s tools/prueba_red.gd > /tmp/red_une.log 2>&1
wait
for R in host une; do grep -E '^\[' /tmp/red_$R.log | cut -c1-${ANCHO:-330}; grep -E 'SCRIPT ERROR|^ERROR' -A1 /tmp/red_$R.log | sort | uniq -c | sort -rn | head -8; done
