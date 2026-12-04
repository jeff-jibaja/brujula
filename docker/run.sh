#!/usr/bin/env bash
# Tareas del proyecto dentro del contenedor:
#   check  -> pub get + analyze + test
#   sha1   -> huella SHA-1 de la llave de depuración (para Google Cloud)
#   apk    -> genera dist/finanzas_jeff-debug.apk
#   shell  -> abre una terminal en el contenedor
set -euo pipefail
cd /app

KEYSTORE=/root/.android/debug.keystore

asegurar_llave() {
  # La llave vive en un volumen: el SHA-1 no cambia entre ejecuciones.
  if [ ! -f "$KEYSTORE" ]; then
    mkdir -p /root/.android
    keytool -genkeypair -v -keystore "$KEYSTORE" -storepass android \
      -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 \
      -validity 10000 -dname "CN=Android Debug,O=Android,C=US" > /dev/null 2>&1
    echo "Llave de depuración creada."
  fi
}

asegurar_plataformas() {
  if [ ! -d android ]; then
    echo "Generando carpetas android/ e ios/..."
    flutter create --org pe.jeff --project-name finanzas_jeff \
      --platforms android,ios .
  fi
  # google_sign_in 7 necesita Android 6.0 (API 23) o superior.
  for f in android/app/build.gradle.kts android/app/build.gradle; do
    [ -f "$f" ] || continue
    sed -i -E 's/minSdk *= *flutter\.minSdkVersion/minSdk = 23/' "$f"
    sed -i -E 's/minSdkVersion +flutter\.minSdkVersion/minSdkVersion 23/' "$f"
  done
}

case "${1:-check}" in
  check)
    flutter pub get
    flutter analyze
    flutter test
    ;;
  sha1)
    asegurar_llave
    echo "Copia este SHA-1 en el ID de cliente Android de Google Cloud:"
    keytool -list -v -alias androiddebugkey -keystore "$KEYSTORE" \
      -storepass android | grep -E "SHA1:"
    ;;
  apk)
    asegurar_plataformas
    asegurar_llave
    flutter pub get
    flutter build apk --debug
    mkdir -p dist
    cp build/app/outputs/flutter-apk/app-debug.apk dist/finanzas_jeff-debug.apk
    echo "APK listo: dist/finanzas_jeff-debug.apk"
    ;;
  shell)
    exec bash
    ;;
  *)
    echo "Uso: run.sh [check|sha1|apk|shell]"
    exit 1
    ;;
esac
