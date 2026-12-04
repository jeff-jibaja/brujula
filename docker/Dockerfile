# Imagen con Flutter + Android SDK + JDK. Se fuerza amd64 porque las
# herramientas de compilación de Android (aapt2) solo existen para x86_64;
# en Mac con Apple Silicon Docker Desktop lo ejecuta con Rosetta.
FROM --platform=linux/amd64 ghcr.io/cirruslabs/flutter:stable

ENV PUB_CACHE=/root/.pub-cache \
    GRADLE_USER_HOME=/root/.gradle

RUN flutter config --no-analytics \
 && flutter precache --android \
 && yes | sdkmanager --licenses > /dev/null || true

WORKDIR /app
ENTRYPOINT ["bash", "/app/docker/run.sh"]
CMD ["check"]
