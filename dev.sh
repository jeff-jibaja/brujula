#!/usr/bin/env bash
# Atajos con Docker. Requiere Docker Desktop.
#   ./dev.sh build    construye la imagen (la primera vez tarda varios minutos)
#   ./dev.sh check    flutter pub get + analyze + test
#   ./dev.sh sha1     SHA-1 para el ID de cliente Android en Google Cloud
#   ./dev.sh apk      genera dist/finanzas_jeff-debug.apk
#   ./dev.sh install  instala el APK en el celular conectado por USB (adb en tu Mac)
#   ./dev.sh shell    terminal dentro del contenedor
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-}" in
  build) docker compose build ;;
  check|sha1|apk|shell) docker compose run --rm flutter "$1" ;;
  install) adb install -r dist/finanzas_jeff-debug.apk ;;
  *) sed -n '2,9p' "$0"; exit 1 ;;
esac
