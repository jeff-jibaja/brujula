# Spec — Brújula, video promocional (historia A)

GOAL:    El espectador entiende que subir el estado de cuenta de una tarjeta es un toque, y que la app le dice exactamente qué deuda pagar y cuánto.
OUTPUT:  HyperFrames, 1920×1080, 30 fps
TIME:    30 s × 30 fps = 900 frames; música ~126 BPM; frames por beat ≈ 14.3 (bares de 4 beats ≈ 57 frames)
LOOK:    Ground: blanco papel #F7F8FA con 2 % de grana fina. Tinta: #14213D (semilla). Acento: #8CE0C9 (menta), una sola palabra por shot y la aguja final de la brújula. Display: Outfit 800, 5–9 % del alto del frame, tracking -0.6 %; cuerpo: Inter 400/700, 2.6–4 % del alto. Medio: capturas reales de pantalla de la app (1080×2412, del celular), escaladas a ancho completo del frame. Luz y profundidad: sombra de contacto 0.55 px, viñeta 6 % en esquinas, grana 2 %.
OBJECTS: capturas reales de las pantallas Resumen, Gastos, Deudas, Plan, Anual y Estado de cuenta (archivos en docs/video/brujula-promo/assets/images/); aguja de brújula (círculo #14213D con ícono #8CE0C9 y marca "J").
MOTION:  enter = power4.out 0.18 s (títulos por palabra, 0.067 s entre ellas); move = power2.inOut 0.5–0.6 s; exit = power3.in 0.3–0.4 s; push de cámara 0.45 s sobre la captura de pantalla (Ken Burns sobre background-size/position); un solo movimiento principal por shot; secundarios viajan 50–70 % y arrancan 100–120 ms después.
SHOTS:
  0.0–1.5   Hook: captura real de la pantalla "Estado de cuenta" (app real). Texto: "¿De qué entidad es el estado de cuenta? · BCP · Interbank · SIP · Elegir archivo". Sobre el fondo, título: "Tu estado de cuenta, en un toque". Sonido: obturador suave.
  1.5–3.0   Tension: misma captura de Estado de cuenta. Texto overlay: "Antes: copiabas a mano y tardabas minutos". Cursor que parpadea sobre "Elegir archivo". Sonido: tics de teclado apagados.
  3.0–5.0   Reveal: misma captura. Texto overlay: "Después: la app lee el PDF o la foto en tu teléfono, sin subirlo a ningún servicio". Los datos reales de Deudas aparecen de fondo (Visa ****1714, TEA 109.83 %). Sonido: whoosh suave.
  5.0–12.0  Proof: corte a la captura real de Deudas: "Saldo pendiente total S/ 29,651.07 · Pagado este mes S/ 0.00 · Visa ****1714 · revolvente S/ 6,381.72 · Prioridad 1 · TEA 109.83 %". Luego Resumen: "Revisa Visa ****1714". Todo sobre capturas reales, texto grande y legible. Sonido: clic en cada toque, pop al destacar la deuda prioritaria.
  12.0–16.0 Payoff: captura de Resumen con push lento (Ken Burns). Sobre ella, la aguja de la brújula gira y se detiene. Título: "Tu deuda, en un toque". Sonido: riser corto al llegar el punto máximo.
  16.0–19.0 Claim: texto centrado, una línea: "Tu deuda, en un toque". Sostiene 2 s. Sonido: bed baja.
  19.0–22.0 End card: marca Brújula (círculo con ícono explore + "Brújula") entra por un clic del cursor, relleno sube a través de ella, wordmark aparece junto. CTA: "Descarga Brújula · Sincroniza tu Excel de Drive". Sostiene 2.5 s.
  22.0–30.0 Hold final sobre la marca y el CTA, fade-out de 0.25 s los últimos 0.7 s.
BANNED:    fondo oscuro tipo vacío con UI flotando; glow/bloom/neón; gradientes púrpura/azul; tarjetas de vidrio; tres tarjetas en fila; título sobre captura atenuada; logo anclado en una esquina; todo centrado; fade-in simultáneo; texto que se mueve mientras se lee; pantallas inventadas o mockups dibujados; datos que no salgan de las capturas reales.
QA:        frame 0 no negro; cada captura coincide con la app real (S/ 29,651.07, TEA 109.83 %, Visa ****1714, Prioridad 1, "Revisa Visa ****1714"); la marca de brújula completa en el cierre; no hay datos del diseño (finanzas-diseno-preview.png) en el video.
