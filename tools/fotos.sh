# tools/fotos.sh salida.jpg CUADROS "expr1" "expr2"… — partida lista (g) sin subir de nivel; mosaico 2x2
S=$1; N=$2; shift 2; i=0; L=
for x in "$@"; do i=$((i+1)); L="$L /tmp/fm_$i.png"; bash "$(dirname $0)/foto.sh" /tmp/fm_$i.png "m.datos[\"cera\"]=300;;${ZONA:+m.datos[\"zonas\"]={\"bosque\":3,\"marjal\":3,\"dunas\":3,\"cumbre\":3,\"galerias\":3,\"costa\":3,\"sabana\":3,\"ruinas\":3,\"volcan\":3,\"abismo\":3\};;m.datos[\"zona\"]=\"$ZONA\";;}m.jugar();;var g=m.game;;g.xp=-99999;;g.t=260.0;;g.menor_i=2;;$x" $N & [ $((i%2)) = 0 ] && wait; done; wait
montage $L -tile 2x -geometry 960x540+2+2 $S
