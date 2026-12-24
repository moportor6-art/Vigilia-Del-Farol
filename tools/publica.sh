#!/usr/bin/env bash
# tools/publica.sh VERSION "Notas": arma la capa, la prueba como instalada, la sube a los dos sitios y verifica
set -e
V=$1; N=$2; C=/home/claude/cubos; O=/tmp/pub_$V; NV=/home/claude/vigilia-del-farol; VI=/home/claude/mcdungeon2-survivor-actualizador
cd $C; mkdir -p $O; python3 tools/notas.py . notas.json "$V" "$N"; python3 tools/aprieta.py builds/base/base-0.55-android.pck; bash tools/publicar_capa.sh "$V" "$N" $O | tail -3
for d in $NV/actualizador $VI/vigilia; do mkdir -p $d /tmp/viejas; for f in $d/capa-*.pck; do [ -f "$f" ] && mv "$f" /tmp/viejas/; done; cp $O/capa-$V-*.pck $O/manifest.json $d/; cp -n builds/paquetes/mapas-*.pck $d/; ls -t $d/mapas-*.pck | tail -n +4 | xargs -r rm; done
cd $NV; git ls-files -z | grep -zv '^actualizador/' | xargs -0 -r git rm -q --cached --; cd $C
tar --exclude=./.git --exclude=./.godot --exclude=./keys --exclude=./build --exclude=./builds --exclude='./audio/m_*' --exclude=__pycache__ -cf - . | tar -xf - -C $NV
[ ! -e $NV/keys ] && ! find $NV -name '*.keystore' | grep -q . || { echo "CLAVE EN EL REPO PUBLICO"; exit 1; }
git add -A; git commit -qm "$V: $N"; git push -q origin HEAD 2>&1 | grep -i 'error\|reject' || true
for r in $NV $VI; do cd $r; git add -A; git commit -qm "Vigilia $V: $N"; git push -q origin HEAD:main 2>&1 | grep -i 'error\|reject' || true; done
sleep 6
for f in $(ls /home/claude/cubos/builds/paquetes) manifest.json capa-$V-android.pck capa-$V-windows.pck; do curl -s https://purge.jsdelivr.net/gh/moportor6-art/McDungeon2-Survivor-Actualizador@main/vigilia/$f >/dev/null; done; sleep 4
md5sum $O/capa-$V-android.pck
for u in https://raw.githubusercontent.com/moportor6-art/Vigilia-Del-Farol/main/actualizador https://raw.githubusercontent.com/moportor6-art/McDungeon2-Survivor-Actualizador/main/vigilia https://cdn.jsdelivr.net/gh/moportor6-art/McDungeon2-Survivor-Actualizador@main/vigilia; do echo "$u $(curl -sL $u/manifest.json | grep -o '"latest": "[^"]*"') $(curl -sL $u/capa-$V-android.pck | md5sum | cut -c1-32)"; done
P=$(ls $C/builds/paquetes); md5sum $C/builds/paquetes/$P; for u in https://raw.githubusercontent.com/moportor6-art/Vigilia-Del-Farol/main/actualizador https://cdn.jsdelivr.net/gh/moportor6-art/McDungeon2-Survivor-Actualizador@main/vigilia; do echo "$P $(curl -sL $u/$P | md5sum | cut -c1-32)"; done
