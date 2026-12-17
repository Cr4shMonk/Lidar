#!/usr/bin/env bash
# Importe des composants LCSC dans la bibliothèque partagée lib/lidar.
# Usage : ./import_lcsc.sh C506817 [C123456 ...]
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p lib
easyeda2kicad --full --project-relative --lcsc_id "$@" --output "$PWD/lib/lidar"
# Les projets sont dans Lidar_RX/ et Lidar_TX/ : le dossier lib est un cran au-dessus.
sed -i 's#${KIPRJMOD}/lib/#${KIPRJMOD}/../lib/#' lib/lidar.pretty/*.kicad_mod
