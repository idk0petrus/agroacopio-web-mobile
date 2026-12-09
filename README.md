# AgroAcopio

AgroAcopio es una plataforma de gestión para el centro de acopio de una cooperativa agropecuaria, desarrollada como proyecto final integrador de **Programación Web** y **Programación para Dispositivos Móviles** (3er año de Ingeniería Informática).

Reemplaza las libretas y papeles sueltos del almacén con tres piezas independientes que trabajan sobre los mismos datos a través del servidor central, sin comunicarse directamente entre sí:

```text
┌─────────────────────────┐          ┌────────────────────────────┐          ┌─────────────────────────┐
│ App Android (mobile/)   │  ─────▶  │ Servidor PocketBase        │  ◀─────  │ Panel Web (web/)        │
│ Productor agropecuario  │  ◀─────  │ Datos, historial y reglas  │  ─────▶  │ Personal del centro     │
└─────────────────────────┘          └────────────────────────────┘          └─────────────────────────┘
```

| Pieza | Quién la usa | Qué permite hacer | Qué no permite desde esa interfaz |
| :--- | :--- | :--- | :--- |
| **App Android (`mobile/`)** | Productor | Entrar con su código, anunciar entregas con hasta 3 fotos, seguir sus lotes, cancelar un anuncio pendiente, revisar su cuenta y consultar precios. | Pesar lotes, aceptar o rechazar cosechas, despachar almacén, registrar pagos o editar catálogos. |
| **Panel Web (`web/`)** | Personal del centro | Registrar productores, mantener productos y puntos de venta, recibir cosechas con o sin aviso previo, pesarlas, clasificarlas, despachar bajo regla FIFO y liquidar pagos. | Saltarse etapas, despachar lotes vencidos o pagar por encima del saldo real validado por el servidor. |
| **PocketBase (`backend/`)** | Ambas aplicaciones | Guardar registros, generar códigos únicos, calcular pesos/valores/saldos, aplicar las reglas del centro y escribir automáticamente el historial de eventos. | Distinguir identidades personales o roles, ya que esta versión opera sin contraseñas ni cuentas de usuario. |

---

## Cómo recorre sus etapas cada entrega

Cada entrega corresponde a un lote de un solo producto. Todo cambio de etapa queda anotado automáticamente con su fecha en la colección `eventos`:

```text
ANUNCIADO ──▶ RECIBIDO ──▶ EN CONTROL ──▶ ACEPTADO ──▶ Disponible en almacén para despacho
    │                             │
    ▼                             ▼
CANCELADO                     RECHAZADO
(solo antes de llegar)        (con motivo registrado, no se acredita)
```

### Glosario rápido del centro

| Término | Significado práctico en el sistema |
| :--- | :--- |
| **Lote** | Una entrega individual de un producto identificada por el servidor (por ejemplo `LOT-2026-0001`). |
| **Peso neto** | `peso_bruto - peso_recipiente` (descontando cajas, jabas o sacos). Se calcula en el servidor, no se guarda. |
| **Calidad A, B o C** | Factor que se aplica sobre el precio por kilo al aceptar: **A = 100 %**, **B = 70 %** y **C = 40 %**. |
| **Valor congelado** | Al aceptar un lote se copia el `precio_kilo` vigente; si mañana sube o baja el catálogo, los lotes ya aceptados no cambian. |
| **Primero vence, primero sale** | No se permite despachar un lote mientras exista otro del mismo producto con stock disponible y vencimiento anterior, ni despachar lotes vencidos. |
| **Respaldo sin conexión** | Copia SQLite local (Drift) en el teléfono que conserva lotes, eventos, pagos y precios para consulta cuando se pierde la señal, mostrando un aviso claro. |

---

## Versiones e identificadores del proyecto

- **PocketBase**: `v0.40.6` (binario descargable en `backend/`, no versionado en Git; carpeta `backend/pb_data/` sí incluida con la semilla cargada)
- **Flutter / Dart**: canal `stable` (`Dart ^3.8.0`, compilación Android SDK `36`, `minSdk 24`, Java `17` Temurin)
- **Entorno Web**: Node.js `20+` (`20 LTS` / `22`), Vite `6`, React `18.3`, React Router `7`
- **Application ID de Android**: `com.agroacopio.app`

---

## Estructura de carpetas

```text
agroacopio/
├── backend/
│   ├── pb_migrations/     Esquema de las 7 colecciones y carga inicial con fechas relativas
│   ├── pb_hooks/          Validaciones del servidor, máquina de estados, FIFO, pagos y rutas propias
│   ├── pb_data/           Base de datos SQLite lista con los datos de prueba ya cargados
│   ├── pb_public/         Página auxiliar para descargar agroacopio.apk dentro de la red local
│   └── bruno/             Colección Bruno para comprobar endpoints y rechazos de reglas
├── web/
│   └── src/
│       ├── componentes/   Marco general del panel e insignias de etapa
│       ├── hooks/         Sincronización automática de vistas sin recargar la página
│       ├── paginas/       Resumen, Lotes, Inventario, Despachos, Cuentas, Historiales y Catálogos
│       ├── servicios/     Cliente SDK oficial hacia PocketBase
│       └── utilidades/    Formatos de moneda, kilos y fechas
├── mobile/
│   ├── android/           Configuración Gradle de Android (com.agroacopio.app)
│   ├── assets/            Icono de la app (tractor + grano, listo para lanzar en Android)
│   └── lib/
│       ├── data/          Tablas locales Drift (SQLite), AppDatabase y repositorio SDK de PocketBase
│       ├── providers/     Gestión de estado reactivo con Riverpod
│       ├── screens/       Acceso, MarcoPrincipal, Lotes, DetalleLote, AnunciarEntrega, Cuenta y Precios
│       ├── theme/         Temas claro y oscuro en Material 3
│       └── widgets/       Etiquetas de estado y franja de aviso sin conexión
└── .github/workflows/
    └── mobile-android.yml Compilación automática del APK release y verificación web en GitHub Actions
```

---

## Tiempo real sin refrescar (SDK oficial de PocketBase + SSE)

Tanto el panel web como la app móvil usan el **SDK oficial de PocketBase** (`pocketbase` ^0.21.4 en web, `pocketbase` ^0.26.0 en móvil) junto con **Server-Sent Events (SSE)**. Eso significa que cualquier cambio de etapa de un lote —por ejemplo que el personal del centro pase una entrega de `recibido` a `aceptado`— se refleja al instante en la pantalla del productor sin que éste tenga que refrescar ni volver a entrar a la vista.

- **Web (`web/src/servicios/pocketbase-realtime.js` + `web/src/hooks/useSincronizacionViva.js`)**: mantiene una suscripción SSE a la colección `lotes` y avisa al hook de sincronización viva cada vez que hay un cambio, para que la vista se actualice en caliente.
- **Móvil (`mobile/lib/data/pocketbase_realtime.dart` + `mobile/lib/providers/acopio_providers.dart`)**: abre el cliente de PocketBase, suscribe los lotes del productor conectado y, al recibir un evento, refresca automáticamente los datos locales de Drift SQLite y las pantallas abiertas.

Las lecturas y escrituras utilizan los SDK oficiales de PocketBase; las rutas propias se invocan con `send` y las fotos se adjuntan mediante el SDK Dart. El SDK también gestiona el canal en tiempo real.

---

## Identidad visual Cooperativa Moderna (claro y oscuro)

La aplicación móvil y el panel web comparten una identidad verde bosque, dorado y crema. La app utiliza el tema claro para que los textos y tarjetas mantengan un contraste coherente:

- **Colores**: verde tierra y verde bosque como base, naranja sol para acentos y botones de acción, crema amanecer y pizarra noche como fondos.
- **Modo claro**: fondos blancos y crema con texto negro, pensado para leer bajo el sol del campo.
- **Logo e iconos**: tractor, surcos y cultivos como identidad visual; indicadores para estados y acciones.

Cada etapa de un lote tiene su propio color e insignia (anunciado, recibido, en control, aceptado, rechazado, cancelado), y las tarjetas, botones y barras de navegación siguen la misma paleta en ambos temas.

---

## Levantar el proyecto desde cero en una máquina limpia

Respeta este orden al arrancar: **1) Servidor PocketBase → 2) Panel Web → 3) Aplicación Móvil**.

### Paso 1 — Arrancar el servidor PocketBase (`backend/`)

El ejecutable de PocketBase no se sube a Git. Descarga la versión `0.40.6` para tu sistema y colócala en `backend/`:

- **Windows (`PowerShell`)**: descarga `pocketbase_0.40.6_windows_amd64.zip` desde [github.com/pocketbase/pocketbase/releases](https://github.com/pocketbase/pocketbase/releases/tag/v0.40.6) y extrae `pocketbase.exe` dentro de `backend/`.
- **Linux (`bash`)**:
  ```bash
  cd backend
  curl -L -o pb.zip https://github.com/pocketbase/pocketbase/releases/download/v0.40.6/pocketbase_0.40.6_linux_amd64.zip
  unzip pb.zip pocketbase && chmod +x pocketbase && rm pb.zip
  cd ..
  ```

Arranca el servidor escuchando en `0.0.0.0:8090` para que responda tanto en tu PC como a un teléfono en la misma red Wi-Fi:

```powershell
cd backend
.\pocketbase.exe serve --http=0.0.0.0:8090
```

*(En Linux/macOS: `./pocketbase serve --http=0.0.0.0:8090`).*

Deja esa ventana abierta. Puedes comprobar en otra terminal que el servidor está sano y con los datos cargados:

```powershell
Invoke-RestMethod http://127.0.0.1:8090/api/acopio/salud
```

> `backend/pb_data/` ya trae la base precargada lista para usar. Si quieres regenerar todas las fechas relativas tomando exactamente el día actual, detén PocketBase, borra `backend/pb_data` y vuelve a arrancar el comando anterior.

---

### Paso 2 — Arrancar el panel de administración web (`web/`)

Abre una segunda terminal en la carpeta `web/`:

```powershell
cd web
npm install
npm run dev
```

Abre `http://localhost:5173` en el navegador. El panel apunta por defecto a `http://127.0.0.1:8090` (también puedes cambiar la dirección haciendo clic sobre el botón **Conectado** en la esquina superior derecha o definiendo `VITE_PB_URL` en `web/.env.local`).

Para compilar y previsualizar la versión de producción:

```powershell
cd web
npm run build
npm run preview
```

---

### Paso 3 — Generar y probar la aplicación móvil Android (`mobile/`)

#### Opción A: Compilar el APK release localmente
Si tienes Flutter (`stable`), JDK 17 y Android SDK configurados en la máquina:

```powershell
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --release --dart-define=PB_URL=http://10.0.2.2:8090
```

El instalador queda generado en:
`mobile/build/app/outputs/flutter-apk/app-release.apk`

El icono del lanzador es el diseño de la cooperativa (tractor + grano) definido en `mobile/assets/logo_agroacopio.png` y configurado mediante `flutter_launcher_icons` en `mobile/pubspec.yaml`; los recursos nativos ya están generados bajo `mobile/android/app/src/main/res/mipmap-*`.

#### Opción B: Compilar y descargar el APK desde GitHub Actions
Si prefieres no instalar Android Studio en la PC, el flujo `.github/workflows/mobile-android.yml` compila el APK release en la nube:

1. Sube el repositorio a GitHub en la rama `main`.
2. Entra en la pestaña **Actions** y abre la ejecución de **Android APK & Web Check** (o lánzala manualmente con **Run workflow**).
3. Al finalizar en verde, baja hasta **Artifacts** y descarga **`agroacopio-app-release-apk`**.
4. Descomprime el archivo descargado; si copias `agroacopio.apk` dentro de `backend/pb_public/agroacopio.apk`, cualquier teléfono conectado a tu Wi-Fi podrá bajarlo directamente entrando desde su navegador a `http://TU_IP_LOCAL:8090`.

#### Conectar desde emulador o desde un teléfono físico
1. Averigua la IP local de tu PC en Wi-Fi o zona portátil (`ipconfig` en Windows o `hostname -I` en Linux, por ejemplo `192.168.1.45`).
2. Abre la app **AgroAcopio** y toca el ícono de servidor arriba a la derecha:
   - **Teléfono físico en la misma red Wi-Fi / hotspot**: `http://192.168.1.45:8090` *(no uses `localhost` ni `10.0.2.2` en un teléfono real)*.
   - **Emulador de Android en la misma PC**: `http://10.0.2.2:8090`.
3. Escribe uno de los códigos de productor de prueba; la app lo guarda en el teléfono para las próximas veces.

---

## Productores y datos de prueba incluidos

La semilla inicial incluye **4 productos** con vidas útiles distintas (Mango Bizcochuelo `3` días, Tomate Vivero `5` días, Plátano Vianda `10` días y Calabaza Criolla `30` días), **3 puntos de venta**, **12 lotes** repartidos en todas las etapas y calidades, despachos y pagos:

| Código | Productor | Teléfono | Qué permite demostrar en vivo |
| :--- | :--- | :--- | :--- |
| `PRD-0001` | Ramón Valdés Cabrera | `52418901` | Lotes aceptados con despachos parciales, un lote en control, abonos parciales y saldo pendiente. |
| `PRD-0002` | Caridad Mendoza Ríos | `53190422` | Dos lotes aceptados con distinto vencimiento (prueba de despacho FIFO), uno recibido y un anuncio activo. |
| `PRD-0003` | Ernesto Padrón Linares | `54882310` | Un lote aceptado ya vencido (bloqueado para despacho), otro vigente y saldo a favor. |
| `PRD-0004` | Mireya Quintana Gómez | `58126734` | Lote aceptado pagado por completo (**saldo cero**) y lote rechazado con su motivo visible. |
| `PRD-0005` | Osvaldo Benítez Cruz | `59034178` | Un anuncio pendiente (listo para probar cancelación desde el móvil) y un lote ya cancelado. |
| `PRD-0006` | Lucía Hernández Montes | `55719046` | Productora registrada **sin lotes asociados** (útil para probar qué catálogos deja borrar el servidor y cuáles protege). |

---

## Endpoints y verificación de garantías del servidor

Además de las colecciones estándar en `/api/collections/<coleccion>/records` (`productores`, `productos`, `puntos_venta`, `lotes`, `eventos`, `despachos`, `pagos`), los hooks exponen endpoints operativos y validan todas las reglas aunque se llame directamente a la API fuera de las interfaces:

| Método y ruta | Propósito / regla verificada |
| :--- | :--- |
| `GET /api/acopio/salud` | Estado del servidor PocketBase. |
| `GET /api/acopio/verificar-semilla` | Comprueba automáticamente que la base cumpla todos los requisitos del enunciado (`ok: true`). |
| `GET /api/acopio/resumen` | Totales por etapa, kilos por producto, lotes próximos a vencer y deuda total con productores. |
| `GET /api/acopio/inventario` | Lotes aceptados con existencia ordenados por el que vence primero. |
| `POST /api/acopio/recibir-directo` | Registra una entrega que llega al centro sin anuncio previo y anota sus eventos iniciales. |
| `POST /api/acopio/despachar` | Despacha validando existencias reales, bloqueo de vencidos y orden estricto de vencimiento. |
| `POST /api/acopio/pagar` | Registra un pago comprobando en transacción que nunca supere el saldo pendiente del productor. |

En `backend/bruno/` tienes lista una colección de **Bruno** para probar de un clic las respuestas `400` cuando alguien intenta saltarse etapas (por ejemplo pasar de `anunciado` a `aceptado`) o registrar un pago mayor a la deuda real.

---

## Si algo falla durante la prueba

| Síntoma | Qué revisar |
| :--- | :--- |
| El panel web o el teléfono dicen **Sin conexión** | Confirma que la terminal de PocketBase sigue abierta y que lo arrancaste con `--http=0.0.0.0:8090`. En Windows, permite el acceso cuando salte el aviso del firewall. |
| El teléfono físico no conecta con `10.0.2.2` | `10.0.2.2` solo funciona dentro del emulador de Android Studio. En un celular real pon la IP Wi-Fi de tu PC (`http://192.168.x.x:8090`) tocando el ícono de servidor arriba a la derecha. |
| Código de productor no encontrado | Verifica que estés usando el formato `PRD-0001` hasta `PRD-0006`. |
| Aparece la franja de **Sin conexión** en el móvil | El teléfono perdió acceso al servidor: puedes seguir consultando lotes, eventos, pagos y precios guardados localmente, pero anunciar o cancelar se reactivarán al recuperar red. |

---

## Limitación conocida de seguridad

Tal como establece el alcance del proyecto, **no existe autenticación, inicio de sesión, contraseñas ni roles** en ninguna de las tres piezas. Por esa razón, el servidor valida todas las reglas del centro pero no puede distinguir quién envía cada petición HTTP: cualquier persona conectada a la misma red que conozca la URL del servidor y el código `PRD-XXXX` de otro productor puede leer sus entregas y su saldo, y una petición armada manualmente contra la API podría ejecutar operaciones propias del personal (como pesar, clasificar un lote o registrar un pago).

El código de productor funciona aquí como comodidad operativa y barrera mínima, no como control de seguridad. **Para cerrar esta brecha en producción**, habría que añadir autenticación mediante tokens firmados (colección Auth en PocketBase) y permisos diferenciados por rol (`personal_centro` y `productor`), restringiendo en las reglas de colección y en `pb_hooks` que cada productor autenticado únicamente consulte sus propios registros, cree anuncios vinculados a su cuenta y cancele los suyos mientras estén en `anunciado`, dejando las recepciones, controles de calidad, despachos, pagos y catálogos reservados al personal autorizado (junto con tráfico HTTPS).


### Pruebas de integración (usar una copia de los datos)

Las pruebas de integración crean y modifican datos. Ejecutarlas **solamente contra una copia** de `pb_data`, nunca contra datos de producción. Con un servidor de prueba iniciado en `http://127.0.0.1:8092`:

```powershell
cd mobile
flutter test --dart-define=PB_INTEGRATION_URL=http://127.0.0.1:8092
cd ..\web
$env:PB_TEST_URL = "http://127.0.0.1:8092"
node test/prueba-integracion.mjs
```

Las fechas de los datos de ejemplo se calculan cuando se genera la semilla, no se actualizan automáticamente en una base ya existente. Para preparar una base de demostración con fechas relativas a hoy, detener PocketBase, guardar una copia completa de `backend/pb_data` y crear otra carpeta `pb_data` vacía antes de reiniciar. Esta operación crea datos nuevos y no conserva las operaciones anteriores; no sustituir nunca una base importante sin respaldo.
