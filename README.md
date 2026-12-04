# Mis finanzas (Flutter + BLoC)

App para controlar gastos y deudas. La base de datos es un Excel
(`Finanzas_Jeff.xlsx`) guardado en tu Google Drive.

## Qué hace

- **Resumen**: cuánto te queda en el mes, presupuesto por categoría, aviso si usaste
  tarjetas de crédito, y los tres escenarios (Actual, Reestructurado, Vender lote).
- **Gastos**: registra cada gasto (monto, categoría, método de pago, fecha). Mantén
  presionado uno para eliminarlo.
- **Deudas**: tarjetas y créditos ordenados por prioridad, con los pagos que registres.
- **Plan**: las acciones del plan, con casillas que se guardan en el Excel.

Cada cambio descarga la versión más reciente del Excel en Drive, aplica el cambio
y lo vuelve a subir. Si no tienes conexión, la app muestra tu última copia local.

## Arquitectura

```
lib/
├── main.dart                     # Inicializa intl y arranca la app
├── app.dart                      # Inyección de dependencias, BlocProviders, tema, AuthGate
├── core/
│   ├── config/app_config.dart    # Client IDs, nombre del archivo, métodos de pago
│   ├── theme/app_theme.dart
│   └── utils/formatters.dart     # Soles, fechas, porcentajes
├── data/
│   ├── models/                   # Gasto, Deuda, Pago, FlujoItem, PlanItem, FinanzasData
│   ├── datasources/              # Google Sign-In, Drive, caché local
│   ├── mappers/                  # Excel <-> modelos (por nombre de columna)
│   └── repositories/             # AuthRepository, FinanzasRepository
└── presentation/
    ├── blocs/
    │   ├── auth/                 # AuthBloc: sesión con Google
    │   └── finanzas/             # FinanzasBloc: datos, mes, escenario, guardado
    ├── pages/                    # Login, Home (navegación), Resumen, Gastos, Deudas, Plan
    └── widgets/
        ├── common/               # Componentes reutilizables (ver abajo)
        ├── gastos/               # GastoTile, GastoForm
        └── deudas/               # DeudaCard, PagoForm, Pill
```

Componentes reutilizables en `widgets/common/`:
`MoneyText`, `SummaryCard`, `BudgetProgressTile`, `MonthSelector`, `SectionHeader`,
`EmptyState`, `AlertBanner`, `SyncStatusBar`, `AmountField`, `AppTextField`,
`ChoiceChipsField`, `DateField`, `PrimaryButton`, `mostrarHojaFormulario()` y `confirmar()`.

## Con Docker (sin instalar Flutter en tu Mac)

Docker compila, analiza, prueba y genera el APK. La app corre en tu celular,
no dentro del contenedor.

```bash
./dev.sh build    # construye la imagen (solo la primera vez)
./dev.sh check    # flutter pub get + analyze + test
./dev.sh sha1     # SHA-1 para el ID de cliente Android en Google Cloud
./dev.sh apk      # genera dist/finanzas_jeff-debug.apk
```

Antes de `./dev.sh apk`, haz el paso 2 de abajo (Google Cloud) usando el SHA-1 que
te da `./dev.sh sha1`, y pega el ID de cliente web en `app_config.dart`. La llave
de depuración se guarda en un volumen de Docker, así que el SHA-1 no cambia.

Para instalar el APK: pásalo al celular (Drive, WhatsApp, cable) y ábrelo
permitiendo "instalar apps desconocidas", o con `./dev.sh install` si tienes `adb`.

`./dev.sh apk` genera `android/` e `ios/` la primera vez y sube `minSdk` a 23 por ti.
Para iPhone necesitas Xcode en la Mac: Docker no puede compilar para iOS.

## Puesta en marcha sin Docker

### 1. Genera las carpetas de plataforma

El proyecto trae `lib/`, `assets/` y `pubspec.yaml`. Genera `android/` e `ios/`
dentro de esta carpeta (no sobrescribe lo que ya existe):

```bash
cd finanzas_jeff
flutter create --org pe.jeff --project-name finanzas_jeff --platforms android,ios .
flutter pub get
```

En `android/app/build.gradle.kts` (o `build.gradle`) sube el mínimo de Android:

```kotlin
defaultConfig {
    minSdk = 23
}
```

### 2. Configura Google Cloud (una sola vez)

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
`pe.jeff.finanzasJeff` que genere Flutter, pégalo en `iosClientId` y agrega en
`ios/Runner/Info.plist` la clave `GIDClientID` y el *URL scheme* invertido
(`com.googleusercontent.apps.XXXX`).

### 3. Ejecuta

```bash
flutter run
```

La primera vez: inicias sesión con Google, tocas **Dar acceso** a Drive y la app
crea `Finanzas_Jeff.xlsx` en tu Drive a partir de la plantilla de `assets/`.

## Sobre el Excel

- La app usa el permiso `drive.file`: **solo ve los archivos que ella misma crea**.
  Por eso crea su propio `Finanzas_Jeff.xlsx`. Si subes uno a mano, la app no lo
  verá. Edita el que ella crea (desde Drive o descargándolo).
- Las columnas se leen por el nombre del encabezado. Puedes reordenarlas, pero no
  cambies los nombres de hojas ni de columnas.
- Hojas: `Flujo`, `Deudas`, `Plan`, `Gastos`, `Presupuesto`, `Pagos`, `Leeme`.
- Al guardar, la app reescribe el archivo con el paquete `excel`: se conservan los
  datos, pero se pueden perder formatos avanzados (colores condicionales, gráficos).
- Si editas el Excel en la compu y en la app casi al mismo tiempo, gana el último
  en guardar.
