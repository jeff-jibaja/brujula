# Brújula

> Tu guía para entender saldo, gastos y deudas, con un Excel en Google Drive
> como base de datos.

Brújula (paquete `finanzas_jeff`) es una app móvil en **Flutter** para llevar tus
finanzas personales: qué te queda en el mes, en qué te gastas, qué deudas pagar
primero y cómo evoluciona tu deuda mes a mes. No hay servidor propio: la base de
datos es un Excel (`Finanzas_Jeff.xlsx`) guardado en **tu** Google Drive.

![Propuesta de diseño: Resumen, Gastos y Deudas](finanzas-diseno-preview.png)

## Video promocional

[![Brújula en 30 segundos](docs/video/brujula-promo-poster.png)](docs/video/brujula-promo.mp4)

Video promocional de 30 segundos (1920×1080) que recorre la historia real de la app: subir el estado de cuenta, que se lea en el teléfono y ver la deuda prioritaria en Resumen. Todas las pantallas son capturas reales del dispositivo, no mockups.

El video se entrega **sin música ni efectos de sonido** porque no se dispuso de una pista de audio con licencia. Para añadirla, coloca un `<audio>` en `docs/video/brujula-promo/index.html` y vuelve a ejecutar `npm run render` dentro de `docs/video/brujula-promo/`.

El proyecto de video (HTML + GSAP + composiciones) vive en `docs/video/brujula-promo/` y se renderiza con:

```bash
cd docs/video/brujula-promo
npm run dev     # preview en el navegador
npm run check   # valida la composición
npm run render  # genera el MP4 en renders/
```

## Características

### Resumen
- **Disponible este mes**: la tarjeta principal muestra lo que te queda después
  de ingresos, pagos fijos y gastos, con indicación de si vas dentro del plan.
- **Tres escenarios** (Actual, Reestructurado, Vender lote): cambia el escenario
  y el saldo disponible se recalcula al momento.
- Métricas rápidas de **gastado** y **presupuesto usado**, con selector de mes.
- **Próxima acción**: la app te dice a qué deuda pagar y cuánto, según su prioridad.
- **Aviso de tarjetas** cuando llevas gastos con tarjeta de crédito en el mes.
- **Ritmo mensual**: gráfico de gastos y pagos a deudas de los últimos 6 meses.
- **Presupuesto por categoría** con barras de avance.

### Gastos
- Registra cada gasto con monto, categoría, método de pago, fecha y descripción.
- Lista agrupada por día, con el **total del mes** y la cantidad de movimientos.
- Filtros por **categoría** y por **método de pago**.
- Mantén presionado un gasto para eliminarlo.

### Deudas
- Tarjetas y créditos **ordenados por prioridad** de pago, con TEA, cuota,
  fecha de pago y cuotas restantes.
- **Saldo pendiente total** y cuánto has pagado este mes.
- **Registrar pago** en un par de toques.
- **Historial de deuda**: cada estado de cuenta que subes queda registrado por
  mes, y la gráfica de evolución muestra cómo baja (o sube) tu deuda.
- Guía integrada "Cómo funciona".

### Subir estado de cuenta (BCP, Interbank, SIP)
- Elige el banco y sube el **PDF o la foto** del estado de cuenta.
- La lectura del texto se hace **en el teléfono**: PDF con `syncfusion_flutter_pdf`
  y fotos con ML Kit. Nada se sube a ningún servicio.
- El parser reconoce saldo, TEA, cuota, cuotas por pagar y fecha límite de pago
  según el formato de cada banco.
- **Siempre revisas los datos antes de guardar**: puedes corregir cualquier valor.
  Si subes dos veces el mismo mes, el registro se reemplaza (no se duplica).

### Plan
- Las acciones de tu plan financiero con casillas que se guardan en el Excel.
- Progreso "X de Y acciones completadas".

### Anual
- Panorama del año: **gastado en el año**, **pagado a deudas** y saldos reportados.
- Gráfico de 12 meses (azul: gastos, verde: pagos a deudas).
- **Cómo leerlo**: compara tu mes actual con el anterior y te dice si vas en
  buena dirección o qué atender.

### Cuenta y sincronización
- Inicio de sesión con **Google** (Android e iOS).
- Cada cambio descarga la versión más reciente del Excel de Drive, aplica el
  cambio y lo vuelve a subir.
- **Sin conexión**: la app muestra tu última copia local y te avisa.
- Permiso `drive.file`: la app **solo ve los archivos que ella misma crea**.

## Stack

| Área | Tecnología |
| --- | --- |
| Framework | Flutter, Material 3, modo claro y oscuro |
| Estado | `flutter_bloc` + `equatable` |
| Auth y almacenamiento | `google_sign_in`, `googleapis`, `googleapis_auth` |
| Base de datos | `excel` (`.xlsx` en Google Drive) + caché local con `path_provider` |
| Estados de cuenta | `file_picker`, `syncfusion_flutter_pdf`, `google_mlkit_text_recognition` |
| Gráficas | `fl_chart` |
| Pruebas | `flutter_test` (mappers de Excel y parsers de estado de cuenta) |

## Arquitectura

```
lib/
├── main.dart                        # Inicializa intl y arranca la app
├── app.dart                         # Inyección de dependencias, BlocProviders, tema, AuthGate
├── core/
│   ├── config/app_config.dart       # Client IDs, nombre del archivo, métodos de pago
│   ├── theme/app_theme.dart         # Colores y tema (claro/oscuro)
│   └── utils/formatters.dart        # Soles, fechas, porcentajes
├── data/
│   ├── models/                      # Gasto, Deuda, Pago, HistorialDeuda, FlujoItem, PlanItem, FinanzasData
│   ├── datasources/                 # Google Sign-In, Drive, caché local, extracción de texto
│   ├── parsers/                     # estado_cuenta_parser: texto -> datos (BCP/Interbank/SIP)
│   ├── mappers/                     # Excel <-> modelos (por nombre de columna)
│   └── repositories/                # AuthRepository, FinanzasRepository
└── presentation/
    ├── blocs/
    │   ├── auth/                    # AuthBloc: sesión con Google
    │   └── finanzas/                # FinanzasBloc: datos, mes, escenario, guardado
    ├── pages/                       # Login, Home, Resumen, Gastos, Deudas, Plan, Anual, EstadoCuenta
    └── widgets/
        ├── common/                  # Componentes reutilizables
        ├── gastos/                  # GastoTile, GastoForm
        └── deudas/                  # DeudaCard, PagoForm, gráficas de evolución
```

Componentes reutilizables en `widgets/common/`: `BrandMark`, `MoneyText`,
`SummaryCard`, `HeroCard`, `BudgetProgressTile`, `MonthSelector`,
`MonthlySpendChart`, `SectionHeader`, `DateGroupHeader`, `FilterChipsRow`,
`EmptyState`, `AlertBanner`, `SyncStatusBar`, campos de formulario
(`AmountField`, `PercentField`, `AppTextField`, `ChoiceChipsField`, `DateField`,
`PrimaryButton`), `mostrarHojaFormulario()` y `confirmar()`.

## Desarrollo

### Con Docker (sin instalar Flutter en tu Mac)

Docker compila, analiza, prueba y genera el APK. La app corre en tu celular,
no dentro del contenedor.

```bash
./dev.sh build    # construye la imagen (solo la primera vez)
./dev.sh check    # flutter pub get + analyze + test
./dev.sh sha1     # SHA-1 para el ID de cliente Android en Google Cloud
./dev.sh apk      # genera dist/finanzas_jeff-debug.apk
./dev.sh install  # instala el APK en un celular conectado por USB (adb)
```

Antes de `./dev.sh apk`, haz el paso 2 de abajo (Google Cloud) usando el SHA-1 que
te da `./dev.sh sha1`, y pega el ID de cliente web en `app_config.dart`. La llave
de depuración se guarda en un volumen de Docker, así que el SHA-1 no cambia.

Para instalar el APK: pásalo al celular (Drive, WhatsApp, cable) y ábrelo
permitiendo "instalar apps desconocidas", o con `./dev.sh install` si tienes `adb`.

`./dev.sh apk` genera `android/` e `ios/` la primera vez y sube `minSdk` a 23 por ti.
Para iPhone necesitas Xcode en la Mac: Docker no puede compilar para iOS.

### Puesta en marcha sin Docker

El proyecto ya incluye `android/` e `ios/`. Si empiezas desde cero:

```bash
flutter create --org pe.jeff --project-name finanzas_jeff --platforms android,ios .
flutter pub get
```

En `android/app/build.gradle.kts` (o `build.gradle`) sube el mínimo de Android:

```kotlin
defaultConfig {
    minSdk = 23
}
```

### Configura Google Cloud (una sola vez)

1. Entra a <https://console.cloud.google.com/> y crea un proyecto (p. ej. "Mis finanzas").
2. **APIs y servicios → Biblioteca**: habilita **Google Drive API**.
3. **Pantalla de consentimiento de OAuth**: tipo *Externo*, estado *En prueba*.
   Agrega tu Gmail en **Usuarios de prueba**.
4. **Credenciales → Crear credenciales → ID de cliente de OAuth**:
   - **Android**: nombre del paquete `pe.jeff.finanzas_jeff` y la huella SHA-1 de
     tu llave de depuración:
     ```bash
     keytool -list -v -alias androiddebugkey \
       -keystore ~/.android/debug.keystore -storepass android -keypass android
     ```
   - **Aplicación web**: créalo también (no se configura nada más). Copia su
     *ID de cliente*.
5. Pega el ID del cliente **web** en `lib/core/config/app_config.dart`:
   ```dart
   static const String serverClientId = 'XXXX.apps.googleusercontent.com';
   ```

**iPhone (opcional):** crea también un ID de cliente tipo *iOS* con el bundle id
que genere Flutter, pégalo en `iosClientId` y agrega en `ios/Runner/Info.plist`
la clave `GIDClientID` y el *URL scheme* invertido
(`com.googleusercontent.apps.XXXX`).

### Ejecuta

```bash
flutter run
```

La primera vez: inicias sesión con Google, tocas **Dar acceso** a Drive y la app
crea `Finanzas_Jeff.xlsx` en tu Drive a partir de la plantilla de `assets/`.

### Pruebas

```bash
flutter test
```

## Sobre el Excel

- La app usa el permiso `drive.file`: **solo ve los archivos que ella misma crea**.
  Por eso crea su propio `Finanzas_Jeff.xlsx`. Si subes uno a mano, la app no lo
  verá. Edita el que ella crea (desde Drive o descargándolo).
- Las columnas se leen por el nombre del encabezado. Puedes reordenarlas, pero no
  cambies los nombres de hojas ni de columnas.
- Hojas: `Flujo`, `Deudas`, `Plan`, `Gastos`, `Presupuesto`, `Pagos`, `HistorialDeudas`, `Leeme`.
- Al guardar, la app reescribe el archivo con el paquete `excel`: se conservan los
  datos, pero se pueden perder formatos avanzados (colores condicionales, gráficos).
- Si editas el Excel en la compu y en la app casi al mismo tiempo, gana el último
  en guardar.
