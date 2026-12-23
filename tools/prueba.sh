# tools/prueba.sh ETAPA — corre una etapa de pruebas_etapas.gd y resume (segundos en LIM)
SOLO=$1 timeout ${LIM:-540} godot --headless --audio-driver Dummy -s tools/pruebas_etapas.gd > /tmp/pr_$1.log 2>&1
grep -E '^(BIEN|FALLA|   [a-z])' /tmp/pr_$1.log | cut -c1-${ANCHO:-190}; grep -E 'SCRIPT ERROR' -A1 /tmp/pr_$1.log | sort | uniq -c | sort -rn | head -12
