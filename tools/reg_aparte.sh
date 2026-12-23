#!/bin/bash
# Regresión sobre una copia, para poder seguir trabajando. uso: reg_aparte.sh SALIDA
rm -rf /tmp/regc; mkdir -p /tmp/regc "/tmp/rh/.local/share/godot/app_userdata/Vigilia del Farol"
cd "$(dirname $0)/.."; tar --exclude=./.git --exclude=./build --exclude=./builds -cf - . | tar -xf - -C /tmp/regc
cd /tmp/regc; HOME=/tmp/rh setsid nohup bash tools/regresion.sh > $1 2>&1 &
