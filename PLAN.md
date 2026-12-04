# LG Remote: plan y especificación técnica

Control remoto para televisores **LG webOS** hecho en **Flutter** que funciona por dos caminos:

1. **Infrarrojo (IR)**: el celular emite la señal igual que el control original. No necesita red, pero el celular debe tener emisor IR.
2. **Wi‑Fi (red local)**: el celular habla con el TV por la API de webOS (WebSocket) cuando ambos están en la misma red.
3. **Modo híbrido**: la app detecta qué canales hay disponibles y elige el mejor para cada comando.

> **Para quien implemente (persona o IA):** este documento es la especificación. Sigue la estructura, los nombres y las tablas tal como están. Si algo no se puede cumplir, actualiza este archivo en el mismo commit y explica el motivo.
>
> Estado actual: proyecto Flutter recién creado (`com.repluis.lg_remote`, Dart SDK ^3.13, Android con Gradle Kotlin DSL). Todavía no hay código propio.

---

## Índice

1. Decisión de tecnologías
2. Limitaciones y checklist previo
3. Herramientas y extensiones a instalar
4. Dependencias del proyecto
5. Permisos del celular
6. Arquitectura (Clean Architecture por features)
7. Catálogo de botones: códigos IR de LG y comandos Wi‑Fi
8. Protocolo infrarrojo (NEC) en detalle
9. Protocolo Wi‑Fi (webOS SSAP) en detalle
10. Modo híbrido: reglas de enrutamiento
11. Vistas (pantallas) y diseño de botones
12. Estrategia de pruebas
13. Fases de desarrollo y criterios de aceptación
14. Riesgos y mitigaciones
15. Reglas para la IA o la persona que implemente

---

## 1. Decisión de tecnologías

| Pieza | Tecnología | Por qué |
|---|---|---|
| UI y lógica | **Flutter / Dart** | El proyecto ya existe. Una sola base de código para Android e iOS. |
| Wi‑Fi (webOS) | **Dart puro** (`dart:io` WebSocket + UDP) | WebSocket, SSDP y Wake‑on‑LAN funcionan en Dart sin código nativo. |
| Infrarrojo | **Kotlin** (MethodChannel) | El emisor IR solo se usa desde la API de Android `ConsumerIrManager`. |
| Estado + inyección de dependencias | **Riverpod** (`flutter_riverpod`, sin generación de código) | Simple y testeable. Permite reemplazar implementaciones en los tests. |
| Navegación | **go_router** | Rutas declarativas y deep links. |
| Persistencia | `shared_preferences` + `flutter_secure_storage` | Guardar TVs y ajustes. La `client-key` va en almacenamiento seguro. |
| Inmutabilidad | `freezed` + `json_serializable` | Entidades, estados y DTOs sin código repetitivo. |
| Idiomas | `flutter_localizations` + `gen-l10n` | Español (por defecto) e inglés. |

**Rust: fuera del alcance.** En este proyecto no resuelve ningún problema: el IR obliga a usar Kotlin, el protocolo webOS es JSON por WebSocket (Dart lo maneja bien) y no hay cálculo pesado. **No se usará Rust.**

---

## 2. Limitaciones y checklist previo

### Infrarrojo
- **Solo Android, y solo algunos celulares** traen emisor IR: casi todos los Xiaomi/Redmi/POCO, algunos Huawei/Honor, Samsung antiguos (hasta el S6) y algunos Vivo/Realme.
- **iPhone no tiene IR.** En iOS la app funciona solo por Wi‑Fi y oculta todo lo relacionado con IR.
- **El emulador de Android no tiene IR.** Para probar IR hace falta un celular físico.
- IR es **unidireccional**: no se sabe si el TV recibió el comando ni en qué estado está.
- Casi todos los LG webOS aceptan IR, aunque vengan con Magic Remote. Igual hay que comprobarlo con tu modelo.

### Wi‑Fi
- Celular y TV en **la misma red local**.
- En el TV hay que activar *Configuración → General → Dispositivos → Ajustes de TV externo → **LG Connect Apps***. El nombre cambia según la versión de webOS.
- Para **encender** por red hay que activar *"Encender TV con Wi‑Fi / Mobile TV On"* o *Quick Start+*.
- La **primera conexión** muestra en el TV un aviso de "¿Permitir?" que se acepta con el control físico. Después se guarda la `client-key`.
- Los firmwares recientes usan **`wss://IP:3001`** (certificado autofirmado) y los antiguos **`ws://IP:3000`**. Hay que soportar ambos.

### Checklist antes de programar
- [ ] Modelo exacto del TV y versión de webOS (*Configuración → Soporte → Información del TV*).
- [ ] ¿Tu celular tiene emisor IR? (se comprueba en la pantalla de diagnóstico de la fase 2).
- [ ] IP del TV en tu red (para las pruebas con IP manual).
- [ ] LG Connect Apps y Mobile TV On activados en el TV.

---

## 3. Herramientas y extensiones a instalar

### 3.1 Software base

| Herramienta | Versión | Para qué |
|---|---|---|
| Flutter SDK | estable más reciente (Dart ≥ 3.13) | Compilar la app. `flutter doctor` sin errores. |
| Android Studio | estable | SDK de Android, emulador, Logcat y edición/depuración del código Kotlin. |
| Android SDK | API 34+ instalada | Compilar. `minSdk` = el de Flutter (21+). `ConsumerIrManager` existe desde la API 19. |
| JDK | 17 | Ya está configurado en `build.gradle.kts` (`JVM_17`). |
| Git | cualquiera | Control de versiones. |
| Xcode (solo en Mac) | estable | Solo si se compila para iOS. |
| scrcpy (opcional) | — | Ver y controlar el celular desde la PC mientras pruebas frente al TV. |

### 3.2 Extensiones de VS Code

Se recomiendan en el archivo `.vscode/extensions.json`, que se crea en la fase 0:

| Extensión | ID | Para qué |
|---|---|---|
| Dart | `Dart-Code.dart-code` | Lenguaje Dart, analizador y depurador. |
| Flutter | `Dart-Code.flutter` | Ejecutar, hot reload y DevTools. |
| Flutter Riverpod Snippets | `robert-brunhage.flutter-riverpod-snippets` | Plantillas de providers y notifiers. |
| Awesome Flutter Snippets | `nash.awesome-flutter-snippets` | Plantillas de widgets. |
| Error Lens | `usernamehw.errorlens` | Muestra los errores del analizador en la misma línea. |
| Coverage Gutters | `ryanluker.vscode-coverage-gutters` | Muestra la cobertura de `coverage/lcov.info` en el editor. |
| Kotlin | `fwcd.kotlin` | Resaltado de sintaxis para `IrPlugin.kt`. Para depurar Kotlin, usar Android Studio. |
| XML | `redhat.vscode-xml` | Editar `AndroidManifest.xml` y `network_security_config.xml`. |
| GitLens | `eamodio.gitlens` | Historial y blame. |
| GitHub Actions | `github.vscode-github-actions` | Editar y ver el flujo de CI. |

```json
// .vscode/extensions.json
{
  "recommendations": [
    "Dart-Code.dart-code",
    "Dart-Code.flutter",
    "robert-brunhage.flutter-riverpod-snippets",
    "nash.awesome-flutter-snippets",
    "usernamehw.errorlens",
    "ryanluker.vscode-coverage-gutters",
    "fwcd.kotlin",
    "redhat.vscode-xml",
    "eamodio.gitlens",
    "github.vscode-github-actions"
  ]
}
```

---

## 4. Dependencias del proyecto

Se instalan con `flutter pub add` para obtener la última versión estable compatible:

```bash
# Producción
flutter pub add flutter_riverpod go_router shared_preferences flutter_secure_storage \
  network_info_plus fpdart freezed_annotation json_annotation equatable uuid intl
flutter pub add flutter_localizations --sdk=flutter

# Desarrollo
flutter pub add --dev build_runner freezed json_serializable mocktail
flutter pub add --dev integration_test --sdk=flutter
```

| Paquete | Uso |
|---|---|
| `flutter_riverpod` | Estado e inyección de dependencias. |
| `go_router` | Navegación. |
| `shared_preferences` | Lista de TVs y ajustes. |
| `flutter_secure_storage` | `client-key` de cada TV. |
| `network_info_plus` | IP del celular, para calcular la subred y la dirección de broadcast. |
| `fpdart` | `Either<Failure, T>` como tipo `Result`. |
| `freezed` / `freezed_annotation` | Entidades y estados inmutables, sealed classes. |
| `json_serializable` / `json_annotation` | DTOs de SSAP y persistencia. |
| `equatable` | Igualdad en objetos simples. |
| `uuid` | IDs de las peticiones SSAP y de los TVs agregados a mano. |
| `intl` + `flutter_localizations` | Idiomas. |
| `mocktail` | Mocks en los tests. |
| `integration_test` | Pruebas end‑to‑end en emulador o dispositivo. |

**Sin paquetes extra para:** WebSocket (`dart:io WebSocket`), SSDP/Wake‑on‑LAN (`dart:io RawDatagramSocket`) y vibración (`HapticFeedback` de Flutter).

Después de cambiar modelos `freezed`:
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## 5. Permisos del celular

### 5.1 Android

**La app no muestra ningún diálogo de permisos al usuario.** Todos los permisos que usa son "normales" en Android: se conceden al instalar.

| Permiso (`AndroidManifest.xml`) | Tipo | Para qué | ¿Diálogo? |
|---|---|---|---|
| `android.permission.TRANSMIT_IR` | Normal | Usar el emisor IR. | No |
| `android.permission.INTERNET` | Normal | WebSocket con el TV, SSDP, Wake‑on‑LAN. | No |
| `android.permission.ACCESS_NETWORK_STATE` | Normal | Saber si hay conexión y de qué tipo. | No |
| `android.permission.ACCESS_WIFI_STATE` | Normal | Leer la IP del celular en el Wi‑Fi. | No |
| `android.permission.CHANGE_WIFI_MULTICAST_STATE` | Normal | Tomar un `MulticastLock` para recibir las respuestas SSDP. | No |

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.TRANSMIT_IR"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE"/>
<uses-permission android:name="android.permission.CHANGE_WIFI_MULTICAST_STATE"/>

<!-- required=false: la app se instala también en celulares sin IR -->
<uses-feature android:name="android.hardware.consumerir" android:required="false"/>

<application
    android:networkSecurityConfig="@xml/network_security_config"
    ...>
```

```xml
<!-- android/app/src/main/res/xml/network_security_config.xml -->
<!-- Permite ws:// (sin TLS) hacia el TV en la red local -->
<network-security-config>
    <base-config cleartextTrafficPermitted="true"/>
</network-security-config>
```

**Permisos que NO se piden, a propósito:**
- **Ubicación** (`ACCESS_FINE_LOCATION`): solo haría falta para leer el nombre (SSID) del Wi‑Fi. No se lee el SSID, así que no se pide.
- **`NEARBY_WIFI_DEVICES`** (Android 13+): solo hace falta para escanear redes o usar Wi‑Fi Direct. No se usa.
- **`VIBRATE`**: `HapticFeedback` no lo necesita.
- **`POST_NOTIFICATIONS`**: solo se pediría si en el futuro se agregan controles en la notificación. Fuera del alcance actual.

### 5.2 iOS (solo Wi‑Fi)

| Clave / capacidad | Para qué | ¿Diálogo? |
|---|---|---|
| `NSLocalNetworkUsageDescription` | Conectarse al TV en la red local. | **Sí**, iOS lo muestra la primera vez que se accede a la red local. |
| `NSBonjourServices` | Requerido junto al anterior. | — |
| Entitlement `com.apple.developer.networking.multicast` | SSDP (multicast). Apple lo aprueba a pedido. | — |

```xml
<!-- ios/Runner/Info.plist -->
<key>NSLocalNetworkUsageDescription</key>
<string>LG Remote necesita acceder a tu red local para encontrar y controlar tu televisor.</string>
<key>NSBonjourServices</key>
<array><string>_lgtv._tcp</string></array>
```

Mientras Apple no apruebe el entitlement de multicast, en iOS se usa la IP manual y el escaneo del puerto 3001 en la subred.

### 5.3 Cómo se le explica al usuario

- Android no muestra diálogos. Si el celular **no tiene IR**, la app lo indica en los ajustes y en la pantalla de diagnóstico (no es un permiso negado, es hardware que falta).
- En iOS, antes del diálogo del sistema se muestra una pantalla propia: *"Para controlar tu TV necesitamos acceder a tu red local"* con el botón **Continuar**. Si el usuario lo deniega, se muestra cómo activarlo en *Ajustes → Privacidad → Red local*.

---

## 6. Arquitectura: Clean Architecture organizada por features

### 6.1 Capas y regla de dependencias

```
┌──────────────────────────────────────────────┐
│ PRESENTATION  (widgets, Notifiers, estado)   │  → depende de Domain
├──────────────────────────────────────────────┤
│ DOMAIN  (Dart puro: entidades, casos de uso, │  → no depende de nadie
│          contratos, reglas)                  │
├──────────────────────────────────────────────┤
│ DATA  (implementación de repositorios,       │  → implementa Domain
│        datasources, DTOs, encoders)          │
├──────────────────────────────────────────────┤
│ PLATFORM  (Kotlin IR, dart:io, storage)      │  → detalles externos
└──────────────────────────────────────────────┘
```

**Reglas:**
- `domain/` **no importa** `package:flutter`, `dart:io` ni paquetes de terceros, salvo `fpdart`, `equatable`, `freezed_annotation` y `meta`.
- `presentation/` **no importa nada de `data/`**. Recibe casos de uso por Riverpod.
- Una feature no importa la capa `data/` ni `presentation/` de otra feature. Solo puede usar su `domain/`.

### 6.2 Responsabilidad de cada capa

| Capa | Contiene | Ejemplos |
|---|---|---|
| Domain / entities | Objetos de negocio inmutables | `TvDevice`, `RemoteKey`, `ChannelKind`, `ChannelStatus`, `ControlMode`, `VolumeState`, `TvApp` |
| Domain / repositories | Contratos | `RemoteChannel`, `TvDeviceRepository`, `SettingsRepository`, `TvAppsRepository` |
| Domain / services | Reglas puras | `CommandRoutingPolicy` |
| Domain / usecases | Una acción por clase | `SendRemoteKey`, `PowerOnTv`, `PairTv`, `DiscoverTvs`, `LaunchApp`, `SendText`, `WatchVolume`, `WatchChannelStatus` |
| Data / datasources | E/S real | `IrPlatformDataSource`, `WebOsSocketDataSource`, `PointerSocketDataSource`, `SsdpDataSource`, `WolDataSource`, `LocalStorageDataSource`, `SecureStorageDataSource` |
| Data / models | DTOs | `SsapMessageModel`, `TvDeviceModel`, `TvAppModel` |
| Data / encoders & mappers | Traducciones puras | `NecEncoder`, `LgIrCodeTable`, `SsapKeyMapper` |
| Data / repositories | Implementaciones | `IrRemoteChannel`, `WebOsRemoteChannel`, `TvDeviceRepositoryImpl` |
| Presentation | UI y estado | `RemotePage`, `RemoteController`, `DevicesPage`, `PairingPage`… |

### 6.3 Estructura de carpetas

```
lib/
├── main.dart                               # ProviderScope + runApp
├── app/
│   ├── app.dart                            # MaterialApp.router, tema, l10n
│   ├── router.dart                         # rutas (sección 11.1)
│   ├── theme/ (app_theme.dart, app_colors.dart)
│   └── l10n/  (app_es.arb, app_en.arb)
├── core/
│   ├── error/ (failures.dart, exceptions.dart)
│   ├── result/result.dart                  # typedef Result<T> = Either<Failure, T>
│   ├── usecase/usecase.dart
│   ├── platform/channels.dart              # 'lg_remote/ir'
│   └── utils/ (logger.dart, debouncer.dart)
└── features/
    ├── remote_control/
    │   ├── domain/
    │   │   ├── entities/ (remote_key.dart, channel_kind.dart, channel_status.dart,
    │   │   │              control_mode.dart, volume_state.dart, tv_app.dart)
    │   │   ├── repositories/ (remote_channel.dart, tv_apps_repository.dart)
    │   │   ├── services/command_routing_policy.dart
    │   │   └── usecases/ (send_remote_key.dart, power_on_tv.dart, launch_app.dart,
    │   │                  send_text.dart, watch_volume.dart, watch_channel_status.dart,
    │   │                  send_pointer_event.dart)
    │   ├── data/
    │   │   ├── datasources/ (ir_platform_datasource.dart, webos_socket_datasource.dart,
    │   │   │                 pointer_socket_datasource.dart, wol_datasource.dart)
    │   │   ├── encoders/ (nec_encoder.dart, lg_ir_code_table.dart)
    │   │   ├── mappers/ssap_key_mapper.dart
    │   │   ├── models/ (ssap_message_model.dart, tv_app_model.dart)
    │   │   └── repositories/ (ir_remote_channel.dart, webos_remote_channel.dart,
    │   │                      tv_apps_repository_impl.dart)
    │   └── presentation/
    │       ├── providers/remote_providers.dart
    │       ├── controllers/ (remote_controller.dart, apps_controller.dart, touchpad_controller.dart)
    │       ├── state/remote_state.dart
    │       ├── pages/ (remote_page.dart, control_tab.dart, touchpad_tab.dart, apps_tab.dart)
    │       └── widgets/ (dpad.dart, rocker_button.dart, remote_button.dart, channel_chips.dart,
    │                     numpad_sheet.dart, keyboard_sheet.dart, media_row.dart, color_keys_row.dart)
    ├── devices/
    │   ├── domain/ (tv_device.dart, tv_device_repository.dart, discover_tvs.dart, pair_tv.dart,
    │   │           add_manual_tv.dart, select_tv.dart, remove_tv.dart)
    │   ├── data/   (ssdp_datasource.dart, local_storage_datasource.dart,
    │   │           secure_storage_datasource.dart, tv_device_model.dart, tv_device_repository_impl.dart)
    │   └── presentation/ (devices_page.dart, add_tv_sheet.dart, pairing_page.dart, devices_controller.dart)
    ├── settings/
    │   ├── domain/ (app_settings.dart, settings_repository.dart, ...)
    │   ├── data/
    │   └── presentation/ (settings_page.dart, settings_controller.dart)
    └── diagnostics/
        └── presentation/ (ir_diagnostics_page.dart)   # usa usecases de remote_control

android/app/src/main/kotlin/com/repluis/lg_remote/
├── MainActivity.kt                        # registra IrPlugin
└── ir/IrPlugin.kt

tool/
└── fake_webos_tv.dart                     # servidor SSAP falso (sección 12.4)

test/                                      # espejo de lib/
integration_test/
.github/workflows/ci.yml
```

### 6.4 Contratos clave (Domain)

```dart
enum ChannelKind { ir, wifi }

sealed class ChannelStatus { /* Available, Connecting, Unavailable(reason) */ }

enum ControlMode { auto, irOnly, wifiOnly }

abstract interface class RemoteChannel {
  ChannelKind get kind;
  Stream<ChannelStatus> watchStatus();
  bool supports(RemoteKey key);
  Future<Result<Unit>> send(RemoteKey key);
}

class CommandRoutingPolicy {
  /// Devuelve los canales a intentar, en orden. Lista vacía = no se puede enviar.
  List<ChannelKind> orderFor(RemoteKey key, ControlMode mode,
      {required bool irUp, required bool wifiUp});
}

sealed class Failure {
  // NoChannelAvailable, IrNotSupported, TvNotReachable, TvRejectedPairing,
  // NotPaired, Timeout(ChannelKind), UnsupportedKey(RemoteKey, ChannelKind), Unexpected(msg)
}
```

### 6.5 Flujo de un botón ("Volumen +")

```
RockerButton
  → RemoteController.press(RemoteKey.volumeUp)          [presentation]
    → SendRemoteKey(volumeUp)                           [domain]
      → CommandRoutingPolicy.orderFor → [wifi, ir]
      → WebOsRemoteChannel.send                         [data]
          → SsapKeyMapper → request ssap://audio/volumeUp
          → WebOsSocketDataSource
      ✗ Timeout(1500 ms) → IrRemoteChannel.send         [data]
          → LgIrCodeTable[volumeUp] = 0x02 → NecEncoder → pulsos
          → IrPlatformDataSource → Kotlin transmit()
  ← Result → RemoteState (vibración, snackbar "Enviado por IR")
```

### 6.6 Convenciones
- Data lanza `Exception`s y los repositorios las convierten en `Failure`. La UI solo ve `Failure`.
- Entidades y estados con `freezed`.
- Un archivo `*_providers.dart` por feature con toda la inyección de dependencias. Los tests usan `ProviderScope(overrides: [...])`.
- Nombres: archivos en `snake_case`, clases en `PascalCase`, una clase pública por archivo.
- `analysis_options.yaml`: `flutter_lints` + `prefer_final_locals`, `always_declare_return_types`, `avoid_dynamic_calls`, `require_trailing_commas`, `prefer_const_constructors`.

---

## 7. Catálogo de botones: códigos IR de LG y comandos Wi‑Fi

Esta es la tabla maestra. **Cada fila es un valor del enum `RemoteKey`.**

### 7.1 Cómo leer los códigos IR

Los TV LG usan el protocolo **NEC** con **dirección `0x04`**. Cada botón tiene un **código de comando** de 1 byte. En internet (LIRC, IRremote, bases de datos IR) el mismo botón suele aparecer como un número de 32 bits, por ejemplo **Power = `0x20DF10EF`**. Las dos formas son equivalentes:

```
dirección 0x04  →  bits invertidos  → 0x20
~dirección 0xFB →  bits invertidos  → 0xDF
comando   0x08  →  bits invertidos  → 0x10
~comando  0xF7  →  bits invertidos  → 0xEF
                                       = 0x20DF10EF
```

La app guarda **solo el byte de comando** (`LgIrCodeTable`), y `NecEncoder` arma la trama. La columna "NEC 32 bits" sirve como **vector de prueba** en los tests y para comparar con otras fuentes.

Columna **Verif.**: ✅ = código estándar LG ampliamente documentado. ⚠️ = varía según el modelo o el año: probarlo en la pantalla de diagnóstico y corregir la tabla si no funciona.

En los comandos Wi‑Fi: **`ptr:NOMBRE`** = botón enviado por el *pointer socket* (`type:button\nname:NOMBRE\n\n`). **`ssap://…`** = petición SSAP normal.

### 7.2 Tabla maestra

| `RemoteKey` | Etiqueta | Icono Material | IR cmd | NEC 32 bits | Verif. | Wi‑Fi | Preferido |
|---|---|---|---|---|---|---|---|
| **Encendido** |||||||
| `power` | Encender/Apagar | `power_settings_new` | `0x08` | `20DF10EF` | ✅ | apagar: `ssap://system/turnOff` | ver §10 |
| `powerOn` (interno) | — | — | `0xC4` | `20DF23DC` | ⚠️ | Wake‑on‑LAN | IR |
| `powerOff` (interno) | — | — | `0xC5` | `20DFA35C` | ⚠️ | `ssap://system/turnOff` | Wi‑Fi |
| **Volumen y canales** |||||||
| `volumeUp` | Vol + | `add` | `0x02` | `20DF40BF` | ✅ | `ssap://audio/volumeUp` | Wi‑Fi |
| `volumeDown` | Vol − | `remove` | `0x03` | `20DFC03F` | ✅ | `ssap://audio/volumeDown` | Wi‑Fi |
| `mute` | Silencio | `volume_off` | `0x09` | `20DF906F` | ✅ | `ssap://audio/setMute` `{"mute":!actual}` | Wi‑Fi |
| `channelUp` | CH ▲ | `keyboard_arrow_up` | `0x00` | `20DF00FF` | ✅ | `ssap://tv/channelUp` | Wi‑Fi |
| `channelDown` | CH ▼ | `keyboard_arrow_down` | `0x01` | `20DF807F` | ✅ | `ssap://tv/channelDown` | Wi‑Fi |
| **Navegación** |||||||
| `up` | ▲ | `keyboard_arrow_up` | `0x40` | `20DF02FD` | ✅ | `ptr:UP` | Wi‑Fi |
| `down` | ▼ | `keyboard_arrow_down` | `0x41` | `20DF827D` | ✅ | `ptr:DOWN` | Wi‑Fi |
| `left` | ◀ | `keyboard_arrow_left` | `0x07` | `20DFE01F` | ✅ | `ptr:LEFT` | Wi‑Fi |
| `right` | ▶ | `keyboard_arrow_right` | `0x06` | `20DF609F` | ✅ | `ptr:RIGHT` | Wi‑Fi |
| `ok` | OK | — (texto) | `0x44` | `20DF22DD` | ✅ | `ptr:ENTER` | Wi‑Fi |
| `back` | Atrás | `arrow_back` | `0x28` | `20DF14EB` | ✅ | `ptr:BACK` | Wi‑Fi |
| `home` | Inicio | `home` | `0x7C` | `20DF3EC1` | ✅ | `ptr:HOME` | Wi‑Fi |
| `exit` | Salir | `close` | `0x5B` | `20DFDA25` | ✅ | `ptr:EXIT` | Wi‑Fi |
| `settings` | Ajustes | `settings` | `0x43` | `20DFC23D` | ✅ | `ptr:MENU` | Wi‑Fi |
| `quickMenu` | Menú rápido | `tune` | `0x45` | `20DFA25D` | ⚠️ | `ptr:QMENU` | Wi‑Fi |
| `info` | Info | `info_outline` | `0xAA` | `20DF55AA` | ✅ | `ptr:INFO` | Wi‑Fi |
| `guide` | Guía | `list_alt` | `0xAB` | `20DFD52A` | ✅ | `ptr:GUIDE` | Wi‑Fi |
| `input` | Entrada | `input` | `0x0B` | `20DFD02F` | ✅ | abrir selector: `ssap://tv/getExternalInputList` | Wi‑Fi |
| `subtitles` | Subtítulos | `closed_caption` | `0x39` | `20DF9C63` | ⚠️ | `ptr:CC` | Wi‑Fi |
| **Números** |||||||
| `digit0` … `digit9` | 0–9 | — (texto) | `0x10`–`0x19` | `20DF08F7` (0), `20DF8877` (1), `20DF48B7` (2), `20DFC837` (3), `20DF28D7` (4), `20DFA857` (5), `20DF6897` (6), `20DFE817` (7), `20DF18E7` (8), `20DF9867` (9) | ✅ | `ptr:0` … `ptr:9` | Wi‑Fi |
| `dash` | – | — | `0x4C` | `20DF32CD` | ⚠️ | `ptr:DASH` | Wi‑Fi |
| **Multimedia** |||||||
| `play` | Reproducir | `play_arrow` | `0xB0` | `20DF0DF2` | ✅ | `ssap://media.controls/play` | Wi‑Fi |
| `pause` | Pausa | `pause` | `0xBA` | `20DF5DA2` | ✅ | `ssap://media.controls/pause` | Wi‑Fi |
| `stop` | Detener | `stop` | `0xB1` | `20DF8D72` | ✅ | `ssap://media.controls/stop` | Wi‑Fi |
| `rewind` | Retroceder | `fast_rewind` | `0x8F` | `20DFF10E` | ✅ | `ssap://media.controls/rewind` | Wi‑Fi |
| `fastForward` | Adelantar | `fast_forward` | `0x8E` | `20DF718E` | ✅ | `ssap://media.controls/fastForward` | Wi‑Fi |
| **Teclas de color** |||||||
| `red` | Rojo | círculo rojo | `0x72` | `20DF4EB1` | ✅ | `ptr:RED` | Wi‑Fi |
| `green` | Verde | círculo verde | `0x71` | `20DF8E71` | ✅ | `ptr:GREEN` | Wi‑Fi |
| `yellow` | Amarillo | círculo amarillo | `0x63` | `20DFC639` | ✅ | `ptr:YELLOW` | Wi‑Fi |
| `blue` | Azul | círculo azul | `0x61` | `20DF8679` | ✅ | `ptr:BLUE` | Wi‑Fi |
| **Entradas directas** (selector de entradas) |||||||
| `hdmi1` | HDMI 1 | `settings_input_hdmi` | `0xCE` | `20DF738C` | ⚠️ | `ssap://tv/switchInput` `{"inputId":"HDMI_1"}` | Wi‑Fi |
| `hdmi2` | HDMI 2 | `settings_input_hdmi` | `0xCC` | `20DF33CC` | ⚠️ | `{"inputId":"HDMI_2"}` | Wi‑Fi |
| `hdmi3` | HDMI 3 | `settings_input_hdmi` | `0xE9` | `20DF9768` | ⚠️ | `{"inputId":"HDMI_3"}` | Wi‑Fi |
| `liveTv` | TV | `live_tv` | `0xD6` | `20DF6B94` | ⚠️ | `ssap://system.launcher/launch` `{"id":"com.webos.app.livetv"}` | Wi‑Fi |
| **Accesos directos a apps** |||||||
| `netflix` | Netflix | logo | `0x56` | `20DF6A95` | ⚠️ | `launch` `{"id":"netflix"}` | Wi‑Fi |
| `primeVideo` | Prime Video | logo | `0x5C` | `20DF3AC5` | ⚠️ | `launch` `{"id":"amazon"}` | Wi‑Fi |
| `youtube` | YouTube | logo | — | — | — | `launch` `{"id":"youtube.leanback.v4"}` | Solo Wi‑Fi |

### 7.3 Acciones que solo funcionan por Wi‑Fi (no son `RemoteKey`)

| Acción | Comando SSAP |
|---|---|
| Leer volumen y mute (suscripción) | `subscribe ssap://audio/getVolume` |
| App en primer plano | `subscribe ssap://com.webos.applicationManager/getForegroundAppInfo` |
| Listar apps | `ssap://com.webos.applicationManager/listApps` |
| Abrir app | `ssap://system.launcher/launch` `{"id": "<appId>"}` |
| Listar entradas | `ssap://tv/getExternalInputList` |
| Escribir texto | `ssap://com.webos.service.ime/insertText` `{"text":"...","replace":false}` |
| Borrar caracteres | `ssap://com.webos.service.ime/deleteCharacters` `{"count":1}` |
| Enter del teclado | `ssap://com.webos.service.ime/sendEnterKey` |
| Mostrar notificación | `ssap://system.notifications/createToast` `{"message":"..."}` |
| Fijar volumen | `ssap://audio/setVolume` `{"volume":15}` |
| Info del sistema | `ssap://system/getSystemInfo`, `ssap://com.webos.service.update/getCurrentSWInformation` |
| Mover puntero / clic / scroll | pointer socket: `type:move\ndx:..\ndy:..\ndown:0\n\n`, `type:click\n\n`, `type:scroll\ndx:0\ndy:..\n\n` |

---

## 8. Protocolo infrarrojo (NEC) en detalle

### 8.1 Trama NEC

| Parte | Marca (ON, µs) | Espacio (OFF, µs) |
|---|---|---|
| Encabezado | 9000 | 4500 |
| Bit `0` | 562 | 562 |
| Bit `1` | 562 | 1687 |
| Fin | 562 | — |
| **Código de repetición** (botón mantenido) | 9000, luego 562 | 2250 |

- Portadora: **38 000 Hz**.
- Orden de los bytes: `dirección (0x04)`, `~dirección (0xFB)`, `comando`, `~comando`. Cada byte se envía **LSB primero**.
- El patrón para Android es una lista que **alterna** ON/OFF y **empieza en ON**, con valores en microsegundos: `[9000, 4500, 562, 562, 562, 1687, ..., 562]`. Son **67 valores** en total.
- Botón mantenido (volumen, canales, flechas): reenviar la **trama completa cada 110 ms** mientras esté presionado. Es más compatible que el código de repetición.

### 8.2 `NecEncoder` (Dart, puro)

```dart
class NecEncoder {
  static const carrierHz = 38000;
  List<int> encode({required int address, required int command});
  // Devuelve 67 enteros. Valida que address y command estén entre 0 y 255.
}
```

**Vectores de prueba obligatorios:**
- `encode(address: 0x04, command: 0x08)` decodificado con MSB primero = `0x20DF10EF` (Power).
- La longitud es 67, el primer valor 9000, el segundo 4500 y el último 562.
- Cada fila ✅ de la tabla 7.2 reproduce su valor de "NEC 32 bits".

### 8.3 Puente Kotlin (`IrPlugin.kt`)

- Canal: `MethodChannel("lg_remote/ir")`.

| Método | Argumentos | Devuelve | Errores (`PlatformException.code`) |
|---|---|---|---|
| `hasIrEmitter` | — | `bool` | — |
| `getCarrierFrequencies` | — | `List<Map{min:int,max:int}>` | `NO_IR_EMITTER` |
| `transmit` | `{frequency:int, pattern:List<int>}` | `null` | `NO_IR_EMITTER`, `INVALID_PATTERN`, `TRANSMIT_FAILED` |

- Obtener el emisor con `context.getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager`. Si es `null` o `hasIrEmitter() == false`, el celular no tiene IR.
- `transmit()` **bloquea el hilo** mientras dura la señal (~70 ms). Hay que ejecutarlo en un `Executor` de un solo hilo y responder a Flutter en el hilo principal.
- `INVALID_PATTERN` si la lista está vacía o la suma supera 2 000 000 µs (límite de Android).
- Kotlin no contiene lógica de LG: solo hace de puente.

---

## 9. Protocolo Wi‑Fi (webOS SSAP) en detalle

### 9.1 Descubrimiento (SSDP)

Enviar por UDP a `239.255.255.250:1900`, tres veces con 300 ms de intervalo. Escuchar respuestas durante 4 s:

```
M-SEARCH * HTTP/1.1\r\n
HOST: 239.255.255.250:1900\r\n
MAN: "ssdp:discover"\r\n
MX: 2\r\n
ST: urn:lge-com:service:webos-second-screen:1\r\n
\r\n
```

- De cada respuesta se toma la IP del remitente, el header `USN` (ID único) y el header `LOCATION`.
- Se hace un `GET` a `LOCATION` (XML UPnP) para leer `friendlyName` y `modelName`.
- En Android hay que adquirir un `WifiManager.MulticastLock` antes y liberarlo después. Se expone con un método extra en el MethodChannel: `acquireMulticastLock` / `releaseMulticastLock`.
- **Respaldos:** IP manual, o escaneo de la subred `/24` probando TCP 3001 y 3000 con 300 ms de timeout y 20 conexiones en paralelo.

### 9.2 Conexión

1. Intentar `wss://IP:3001`. Usar un `HttpClient` con `badCertificateCallback` que devuelva `true` **solo si `host == ip del TV`**, y pasarlo a `WebSocket.connect(url, customClient: client)`.
2. Si falla, intentar `ws://IP:3000`.
3. Guardar en `TvDevice` cuál funcionó (`secure: true/false`) para empezar por ese la próxima vez.
4. Ping cada 20 s y reconexión con espera exponencial: 1 s, 2 s, 4 s… hasta 30 s.

### 9.3 Registro (emparejamiento)

```json
{
  "type": "register",
  "id": "register_0",
  "payload": {
    "forcePairing": false,
    "pairingType": "PROMPT",
    "client-key": "<si existe>",
    "manifest": { "...": "ver nota" }
  }
}
```

- **Manifiesto firmado:** ver §9.3.1.

#### 9.3.1 El manifiesto firmado: qué es y cómo se obtiene

**Qué es:** un JSON que identifica a la app ante el TV. Tiene tres partes:
- `signed`: datos de la app y permisos, **firmados por LG**.
- `signatures`: la firma RSA‑SHA256 de ese bloque, hecha con el certificado de pruebas de LG (`keyId: "test-signing-cert"`).
- `permissions`: los permisos que la app pide al TV.

**Por qué no se genera:** solo LG tiene la clave privada. **No hay que generar nada:** es un valor **público y fijo** (de 2014) que todas las librerías open source de control de LG envían igual. Si se modifica una sola letra del bloque `signed`, la firma deja de ser válida y el TV puede negar permisos (por ejemplo el pointer socket).

**De dónde se copia:**

| Fuente | Archivo | Licencia |
|---|---|---|
| **aiowebostv** (Home Assistant) ← **usar esta** | [`aiowebostv/handshake.py`](https://github.com/home-assistant-libs/aiowebostv/blob/main/aiowebostv/handshake.py), constantes `SIGNATURE` y `REGISTRATION_PAYLOAD` | Apache‑2.0 |
| lgtv2 (Node) | [`pairing.json`](https://github.com/hobbyquaker/lgtv2/blob/master/pairing.json), en la raíz del repo | MIT |

Las dos fuentes tienen **la misma firma y el mismo bloque `signed`**. Solo cambia la lista `permissions` de primer nivel. Se usa la de aiowebostv porque incluye `CONTROL_INPUT_TEXT`, `CONTROL_MOUSE_AND_KEYBOARD` y `READ_INSTALLED_APPS`, que necesitan el teclado, el touchpad y la pestaña Apps.

**Cómo se implementa** (`lib/features/remote_control/data/models/webos_manifest.dart`):

```dart
// Adapted from aiowebostv (https://github.com/home-assistant-libs/aiowebostv),
// aiowebostv/handshake.py — Apache License 2.0.
// Public LG test-signing manifest. DO NOT MODIFY the `signed` block or SIGNATURE:
// any change invalidates the signature and the TV will deny permissions.

const _signature =
    'eyJhbGdvcml0aG0iOiJSU0EtU0hBMjU2Iiwia2V5SWQiOiJ0ZXN0LXNpZ25pbm'
    'ctY2VydCIsInNpZ25hdHVyZVZlcnNpb24iOjF9.hrVRgjCwXVvE2OOSpDZ58hR'
    '+59aFNwYDyjQgKk3auukd7pcegmE2CzPCa0bJ0ZsRAcKkCTJrWo5iDzNhMBWRy'
    'aMOv5zWSrthlf7G128qvIlpMT0YNY+n/FaOHE73uLrS/g7swl3/qH/BGFG2Hu4'
    'RlL48eb3lLKqTt2xKHdCs6Cd4RMfJPYnzgvI4BNrFUKsjkcu+WD4OO2A27Pq1n'
    '50cMchmcaXadJhGrOqH5YmHdOCj5NSHzJYrsW0HPlpuAx/ECMeIZYDh6RMqaFM'
    '2DXzdKX9NmmyqzJ3o/0lkk/N97gfVRLW5hA29yeAwaCViZNCP8iC9aO0q9fQoj'
    'oa7NQnAtw==';

const webOsManifest = <String, Object>{
  'manifestVersion': 1,
  'appVersion': '1.1',
  'signed': {
    'appId': 'com.lge.test',
    'created': '20140509',
    'localizedAppNames': {
      '': 'LG Remote App',
      'ko-KR': '리모컨 앱',
      'zxx-XX': 'ЛГ Rэмotэ AПП',
    },
    'localizedVendorNames': {'': 'LG Electronics'},
    'permissions': [
      'TEST_SECURE', 'CONTROL_INPUT_TEXT', 'CONTROL_MOUSE_AND_KEYBOARD',
      'READ_INSTALLED_APPS', 'READ_LGE_SDX', 'READ_NOTIFICATIONS', 'SEARCH',
      'WRITE_SETTINGS', 'WRITE_NOTIFICATION_ALERT', 'CONTROL_POWER',
      'READ_CURRENT_CHANNEL', 'READ_RUNNING_APPS', 'READ_UPDATE_INFO',
      'UPDATE_FROM_REMOTE_APP', 'READ_LGE_TV_INPUT_EVENTS', 'READ_TV_CURRENT_TIME',
    ],
    'serial': '2f930e2d2cfe083771f68e4fe7bb07',
    'vendorId': 'com.lge',
  },
  'permissions': [
    'LAUNCH', 'LAUNCH_WEBAPP', 'APP_TO_APP', 'CLOSE', 'TEST_OPEN', 'TEST_PROTECTED',
    'CONTROL_AUDIO', 'CONTROL_DISPLAY', 'CONTROL_INPUT_JOYSTICK',
    'CONTROL_INPUT_MEDIA_RECORDING', 'CONTROL_INPUT_MEDIA_PLAYBACK',
    'CONTROL_INPUT_TV', 'CONTROL_POWER', 'CONTROL_TV_SCREEN', 'READ_APP_STATUS',
    'READ_CURRENT_CHANNEL', 'READ_INPUT_DEVICE_LIST', 'READ_NETWORK_STATE',
    'READ_RUNNING_APPS', 'READ_TV_CHANNEL_LIST', 'WRITE_NOTIFICATION_TOAST',
    'READ_POWER_STATE', 'READ_COUNTRY_INFO', 'CONTROL_INPUT_TEXT',
    'CONTROL_MOUSE_AND_KEYBOARD', 'READ_INSTALLED_APPS', 'READ_SETTINGS',
  ],
  'signatures': [
    {'signatureVersion': 1, 'signature': _signature},
  ],
};
```

**Reglas:**
- El nombre "LG Remote App" y el `appId` `com.lge.test` que muestra el TV al emparejar **son parte de lo firmado y no se cambian**. El nombre de nuestra app solo aparece en el celular.
- La lista `permissions` de primer nivel sí se puede recortar (no está firmada), pero no hace falta.
- Por la licencia Apache‑2.0: dejar el comentario de atribución en el archivo y agregar la mención de aiowebostv en la pantalla *Acerca de → Licencias*.
- **Test obligatorio:** `webos_manifest_test.dart` verifica que `webOsManifest['signed']` y la firma sean idénticos al snapshot `test/helpers/fixtures/webos_manifest_signed.json`, copiado del archivo original de aiowebostv.
- **Verificación en el TV real (fase 1):** emparejar y pedir `getPointerInputSocket`. Si devuelve `socketPath`, el manifiesto funciona.
- **Respuestas del TV:**
  - `{"type":"response", "payload":{"pairingType":"PROMPT"}}` → la UI muestra *"Acepta en tu TV"*.
  - `{"type":"registered", "payload":{"client-key":"..."}}` → guardar la clave en `flutter_secure_storage` (clave `tv_<id>_client_key`).
  - `{"type":"error"}` → `Failure.tvRejectedPairing`.
  - Sin respuesta en 60 s → `Failure.timeout`.

### 9.4 Peticiones

```json
{ "type": "request",   "id": "<uuid>", "uri": "ssap://audio/volumeUp", "payload": {} }
{ "type": "subscribe", "id": "<uuid>", "uri": "ssap://audio/getVolume" }
```

- `WebOsSocketDataSource` lleva un `Map<String, Completer>` por `id` con un timeout de 1500 ms. Las suscripciones se exponen como `Stream`.
- La respuesta con `"returnValue": false` se convierte en una excepción con su `errorText`.

### 9.5 Pointer socket

1. `request ssap://com.webos.service.networkinput/getPointerInputSocket` → `{"socketPath":"wss://..."}`.
2. Abrir un **segundo** WebSocket a esa ruta, con la misma regla de certificado.
3. Enviar texto plano. Cada mensaje termina con `\n\n`:
   ```
   type:button\nname:UP\n\n
   type:move\ndx:12\ndy:-3\ndown:0\n\n
   type:click\n\n
   type:scroll\ndx:0\ndy:-5\n\n
   ```
4. Agrupar los `move` del touchpad cada 16 ms (un frame) para no saturar el socket.

### 9.6 Wake‑on‑LAN

- Paquete: `6 × 0xFF` + `16 × MAC (6 bytes)` = 102 bytes, por UDP al puerto `9` de la **dirección de broadcast de la subred** (calculada con `network_info_plus`) y además a `255.255.255.255`. Se envía 3 veces.
- **MAC del TV:** al emparejar se pide `ssap://com.webos.service.connectionmanager/getinfo` (⚠️ verificar el campo exacto en el firmware real). Si no está disponible, la MAC se escribe a mano en los ajustes del TV.
- Después del WoL, la app intenta reconectar por WebSocket cada 2 s durante 20 s.

---

## 10. Modo híbrido: reglas de enrutamiento

`CommandRoutingPolicy.orderFor(key, mode, irUp, wifiUp)`:

1. **`ControlMode.irOnly`** → `[ir]` si `irUp` y la tecla tiene código IR. Si no, `[]`.
2. **`ControlMode.wifiOnly`** → `[wifi]` si `wifiUp` y la tecla tiene comando Wi‑Fi. Si no, `[]`.
3. **`ControlMode.auto`**:
   - Ordenar según la columna **Preferido** de la tabla 7.2, con el otro canal como respaldo.
   - Quitar los canales que no están activos (`up == false`) o que no soportan la tecla.
4. Reglas especiales de **`power`**:
   - **Si Wi‑Fi está conectado** → el TV está encendido → `powerOff` por Wi‑Fi. Respaldo: `powerOff` (`0xC5`) por IR y, si ese no funciona, `power` (`0x08`).
   - **Si Wi‑Fi no está conectado** → se asume apagado → `powerOn` (`0xC4`) por IR. Respaldo: Wake‑on‑LAN. Si no hay IR ni MAC guardada → `Failure.noChannelAvailable`.
   - En modo `irOnly`, `power` envía `0x08` (alternar).

`SendRemoteKey` recorre la lista: si un canal devuelve `Timeout` o `TvNotReachable`, prueba el siguiente. **Solo se reintenta una vez por pulsación.** Si se usó un canal de respaldo, el estado lo indica (`lastChannelUsed`) y la UI muestra un snackbar discreto la primera vez.

**Botones deshabilitados:** si `orderFor` devuelve `[]`, el botón se ve gris (opacidad 0.38). Al tocarlo muestra un tooltip: *"Requiere Wi‑Fi"* o *"Requiere infrarrojo"*.

---

## 11. Vistas (pantallas) y diseño de botones

### 11.1 Mapa de navegación

```
/                → SplashPage (decide a dónde ir)
├─ /onboarding   → OnboardingPage (solo la primera vez)
├─ /devices      → DevicesPage
│   ├─ (sheet) AddTvSheet          IP manual / "Solo infrarrojo"
│   └─ /devices/pair/:id → PairingPage
├─ /remote       → RemotePage  (pantalla principal, 3 pestañas)
│   ├─ tab Control
│   ├─ tab Touchpad
│   ├─ tab Apps
│   ├─ (sheet) NumpadSheet
│   ├─ (sheet) KeyboardSheet
│   └─ (sheet) InputsSheet
├─ /settings     → SettingsPage
└─ /settings/ir-diagnostics → IrDiagnosticsPage (solo Android con IR)
```

**Lógica de `SplashPage`:** si no se completó el onboarding → `/onboarding`. Si hay un TV seleccionado (o el modo "Solo infrarrojo") → `/remote`. Si no → `/devices`.

### 11.2 OnboardingPage

Tres páginas con `PageView`, indicador de puntos y botones **Omitir** / **Siguiente**:
1. *"Controla tu LG desde el celular"*: explica los dos modos (IR y Wi‑Fi).
2. *"Prepara tu TV"*: lista de ajustes a activar (LG Connect Apps, Mobile TV On) con ilustración.
3. *"Tu celular"*: muestra en vivo si el celular tiene emisor IR (✓/✗). En iOS muestra la explicación de red local (§5.3). Botón **Empezar** → `/devices`.

### 11.3 DevicesPage

```
┌─────────────────────────────────────┐
│ Mis televisores                  ⚙ │
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │ 📺 LG Sala  ·  OLED55C3          │ │  ← TV guardado (tap = seleccionar)
│ │    192.168.1.40  · Wi‑Fi ● IR ● │ │     menú ⋮: renombrar, olvidar, MAC
│ └─────────────────────────────────┘ │
│                                     │
│ Encontrados en tu red               │
│ ┌─────────────────────────────────┐ │
│ │ 📺 [LG] webOS TV  192.168.1.52   │ │  ← tap → PairingPage
│ └─────────────────────────────────┘ │
│        (buscando… spinner)          │
│                                     │
│ [ ↻ Buscar de nuevo ]               │
├─────────────────────────────────────┤
│ [ + Agregar por IP ]  [ IR solamente ]│
└─────────────────────────────────────┘
```

- Al entrar se lanza `DiscoverTvs` (4 s). Se puede volver a buscar deslizando hacia abajo.
- **"IR solamente"**: crea un dispositivo virtual sin red (solo aparece si `hasIrEmitter`) y va a `/remote`.
- Estado vacío: ilustración + *"No encontramos TVs. Revisa que estén en la misma red Wi‑Fi"* + botón *Agregar por IP*.
- **AddTvSheet:** campo IP validado (IPv4), nombre opcional y botón **Conectar** → PairingPage.

### 11.4 PairingPage

| Estado | Lo que se ve |
|---|---|
| `connecting` | Spinner + *"Conectando con 192.168.1.52…"* |
| `waitingUser` | Ilustración del TV + *"Acepta la solicitud en tu TV con el control remoto"* + cuenta regresiva de 60 s |
| `success` | ✓ animado → navega a `/remote` en 800 ms |
| `rejected` / `timeout` / `error` | Mensaje + botones **Reintentar** y **Volver** |

### 11.5 RemotePage (pantalla principal)

**AppBar:** nombre del TV (tap → `/devices`), chips de estado **`IR ●`** y **`Wi‑Fi ●`** (verde = activo, gris = no disponible, ámbar parpadeante = conectando; tap → explicación) y botón ⚙ → `/settings`.
**NavigationBar inferior:** `Control` · `Touchpad` · `Apps`. Si Wi‑Fi no está disponible, *Touchpad* y *Apps* muestran un estado vacío explicativo.

#### Pestaña Control

```
┌─────────────────────────────────────┐
│ LG Sala ▾        [IR ●][Wi‑Fi ●] ⚙ │
├─────────────────────────────────────┤
│  (⏻)                    [⇥ Entrada]│  fila 1: power (rojo) · input
│                                     │
│  [⌂ Inicio] [⚙ Ajustes] [☰ Q.Menú] │  fila 2
│                                     │
│              ┌───┐                  │
│              │ ▲ │                  │
│         ┌───┐┌───┐┌───┐             │  D‑pad circular
│         │ ◀ ││OK ││ ▶ │             │  diámetro = min(ancho*0.7, 280dp)
│         └───┘└───┘└───┘             │
│              │ ▼ │                  │
│              └───┘                  │
│  [← Atrás]                [✕ Salir] │  fila 3
│                                     │
│  ┌───┐                     ┌───┐    │
│  │ + │      [🔇]           │ ▲ │    │  rockers verticales
│  │VOL│  ▓▓▓▓▓░░░ 18        │CH │    │  barra de volumen (solo Wi‑Fi)
│  │ − │      [123]          │ ▼ │    │  123 → NumpadSheet
│  └───┘      [⌨]            └───┘    │  ⌨  → KeyboardSheet (solo Wi‑Fi)
│                                     │
│  [⏪]  [▶]  [⏸]  [⏹]  [⏩]          │  fila multimedia
│  [●rojo][●verde][●amar.][●azul]     │  teclas de color (plegable)
│                                     │
│  [Netflix] [Prime] [YouTube]        │  accesos directos
├─────────────────────────────────────┤
│  Control  │  Touchpad  │  Apps      │
└─────────────────────────────────────┘
```

**Comportamiento de los botones (`RemoteButton`, widget base):**
- Tamaño mínimo **56×56 dp** (D‑pad: 64 dp; OK: 80 dp). Separación ≥ 8 dp.
- Al presionar: `HapticFeedback.lightImpact()` + animación de escala a 0.92 (100 ms).
- **Repetición al mantener** en `volumeUp/Down`, `channelUp/Down` y las 4 flechas: primer envío inmediato, repetición desde los 400 ms y luego cada 110 ms (IR) o 150 ms (Wi‑Fi).
- **Power:** color de error del tema y pulsación larga de 300 ms para evitar apagar por accidente. Configurable en ajustes.
- **Deshabilitado:** opacidad 0.38 + tooltip con el motivo (§10).
- **Accesibilidad:** cada botón tiene `Semantics(label: 'Subir volumen')`, etc.
- **Gesto opcional:** deslizar sobre el D‑pad = flecha en esa dirección.

**NumpadSheet:**
```
 [1] [2] [3]
 [4] [5] [6]
 [7] [8] [9]
 [–] [0] [OK]
```

**KeyboardSheet** (solo Wi‑Fi): `TextField` con foco automático. Cada cambio envía la diferencia (`insertText` / `deleteCharacters`) con un debounce de 150 ms. Botones **Enter** (`sendEnterKey`) y **Cerrar**.

**InputsSheet** (al tocar Entrada):
- Con Wi‑Fi: lista de `getExternalInputList` (nombre + icono) y tap → `switchInput`.
- Solo con IR: envía `input` (`0x0B`), que cicla entre las entradas, y muestra botones HDMI 1/2/3 (⚠️ códigos directos).

#### Pestaña Touchpad (solo Wi‑Fi)

```
┌─────────────────────────────────────┐
│                                     │
│        área táctil (gris suave)     │  arrastrar 1 dedo → move
│                                     │  tap → click
│                                     │  arrastrar 2 dedos → scroll
│                                     │  sensibilidad en ajustes (0.5x–3x)
├─────────────────────────────────────┤
│   [← Atrás]   [⌂ Inicio]   [⌨]      │
└─────────────────────────────────────┘
```

#### Pestaña Apps (solo Wi‑Fi)

- Cuadrícula de 3–4 columnas (según el ancho) con icono y nombre de cada app de `listApps`. Los iconos vienen como URL del TV y se cachean.
- Arriba: buscador. Primero las apps fijadas (pulsación larga → fijar/desfijar, se guardan en `shared_preferences`).
- Tap → `launch`. La app que está abierta (`getForegroundAppInfo`) se resalta.
- Deslizar hacia abajo para refrescar.

### 11.6 SettingsPage

| Sección | Opciones |
|---|---|
| Control | Modo: **Automático** / Solo infrarrojo / Solo Wi‑Fi · Vibración (on/off) · Pulsación larga para apagar (on/off) |
| Televisor | Nombre · IP · MAC (editable, para WoL) · Olvidar emparejamiento |
| Touchpad | Sensibilidad (slider) |
| Apariencia | Tema: sistema / claro / oscuro · Idioma: sistema / español / inglés |
| Diagnóstico | Diagnóstico de infrarrojo → `/settings/ir-diagnostics` (solo Android con IR) · Ver registros (últimos 200 eventos) |
| Acerca de | Versión · Licencias |

### 11.7 IrDiagnosticsPage (Android)

- Tarjeta de estado: *Emisor IR: Sí/No*, frecuencias soportadas (`getCarrierFrequencies`).
- Lista de **todas** las filas de la tabla 7.2 con botón **Probar** y marcas ✓ *funciona* / ✗ *no funciona*. Los resultados se guardan localmente.
- Campo "Código personalizado": dirección + comando en hex → enviar. Sirve para descubrir códigos ⚠️ de tu modelo.
- **Override por TV:** si un código ⚠️ no funciona y encuentras el correcto, se guarda en `Map<RemoteKey,int>` en los ajustes y `LgIrCodeTable` lo aplica por encima de la tabla.

### 11.8 Tema visual

- Material 3, `ColorScheme.fromSeed(seedColor: Color(0xFFA50034))` (rojo carmesí, del estilo de LG). Modo oscuro por defecto si el sistema lo usa.
- Botones del control: fondo `surfaceContainerHigh`, iconos `onSurface`. Power usa `error` y OK usa `primary`.
- Tipografía del sistema. Etiquetas de los botones de 12 sp como mínimo.
- Mantener la pantalla encendida mientras `RemotePage` esté visible: no hace falta un paquete. Se activa con `FLAG_KEEP_SCREEN_ON` mediante el mismo MethodChannel (método `setKeepScreenOn(bool)`).

---

## 12. Estrategia de pruebas

### 12.1 Pirámide y metas de cobertura

| Nivel | Herramienta | Qué cubre | Cobertura objetivo |
|---|---|---|---|
| Unitarios | `flutter_test` + `mocktail` | Domain completo, encoders, mappers, datasources (con fakes) | Domain **100 %**, Data **≥ 85 %** |
| Widget | `flutter_test` + `ProviderScope(overrides)` | Pantallas y widgets con estados simulados | Presentation **≥ 70 %** |
| Integración | `integration_test` + `tool/fake_webos_tv.dart` | Flujos completos en emulador | Flujos de la §12.5 |
| Manual | Checklist (§12.6) | TV real, IR real | 100 % del checklist antes de cada release |

**Total del proyecto: ≥ 80 %.**

### 12.2 Organización

```
test/
├── helpers/ (fakes.dart, mocks.dart, pump_app.dart, fixtures/)
│   └── fixtures/ (register_prompt.json, registered.json, list_apps.json,
│                  get_volume.json, external_inputs.json, ssdp_response.txt)
├── features/remote_control/domain/...     # *_test.dart en espejo
├── features/remote_control/data/...
├── features/remote_control/presentation/...
└── features/devices/...
integration_test/
└── app_flow_test.dart
```

- Nombres: `<archivo>_test.dart`. Agrupar con `group('NombreClase', ...)` y descripciones en inglés del tipo `'returns X when Y'`.
- Fakes reutilizables: `FakeRemoteChannel(kind, {up, supported, fails})`, `FakeIrPlatform`, `FakeWebSocket`.

### 12.3 Casos obligatorios

**`NecEncoder`**
- Power `0x08` → `0x20DF10EF`. Todas las filas ✅ de la tabla 7.2 coinciden.
- Longitud 67, encabezado `9000, 4500` y fin `562`.
- `address` o `command` fuera de 0–255 → `ArgumentError`.

**`CommandRoutingPolicy`** (tabla completa):
- `auto`, ambos activos, `volumeUp` → `[wifi, ir]`.
- `auto`, solo IR, `volumeUp` → `[ir]`.
- `auto`, solo Wi‑Fi, `youtube` → `[wifi]`. Solo IR, `youtube` → `[]`.
- `irOnly` con Wi‑Fi activo → nunca incluye `wifi`.
- `power` con Wi‑Fi conectado → `powerOff` vía Wi‑Fi primero. `power` sin Wi‑Fi → `powerOn` vía IR primero.

**`SendRemoteKey`**
- El canal 1 da timeout → usa el canal 2 y devuelve éxito con `channelUsed = ir`.
- Ambos fallan → devuelve el `Failure` del último canal.
- Lista vacía → `NoChannelAvailable` sin llamar a ningún canal.

**`SsapKeyMapper`**: cada `RemoteKey` con comando Wi‑Fi produce la URI, el payload o el mensaje `ptr:` exacto de la tabla 7.2.

**`WebOsSocketDataSource`** (con `FakeWebSocket`)
- Flujo de registro: PROMPT → registered → guarda la `client-key`.
- Correlación por `id` con respuestas desordenadas.
- Timeout a 1500 ms → `TimeoutException`.
- `returnValue:false` → excepción con `errorText`.
- Reconexión con espera exponencial (usando `fake_async`).

**`SsdpDataSource`**: parsea `ssdp_response.txt` (USN, LOCATION) e ignora respuestas que no son de LG.

**`WolDataSource`**: el paquete mide 102 bytes, empieza con 6×`0xFF` y la MAC se repite 16 veces. Una MAC inválida lanza error.

**`IrRemoteChannel`**: con `FakeIrPlatform(hasEmitter:false)` → `IrNotSupported`. Con emisor → llama a `transmit(38000, patrón esperado)`.

**Widgets**
- `RemotePage` con Wi‑Fi caído: *Touchpad* y *Apps* muestran el estado vacío y el botón YouTube está deshabilitado.
- Mantener presionado `Vol +` 1 s → se envían 6 comandos o más.
- `PairingPage` pasa por cada estado de la §11.4.
- `DevicesPage` con 0 TVs → muestra el estado vacío.

**Kotlin (`IrPlugin`)**: test unitario JVM (`android/app/src/test/`) con `ConsumerIrManager` simulado (Mockito/MockK) para `INVALID_PATTERN` y `NO_IR_EMITTER`.

### 12.4 TV falso para desarrollar sin televisor

`tool/fake_webos_tv.dart`: servidor en Dart (`dart:io HttpServer` + `WebSocketTransformer`) en el puerto 3000 que:
- Responde al `register` con PROMPT y, 2 s después, con `registered` y una clave fija.
- Responde `returnValue:true` a cualquier `request`, mantiene un volumen simulado y envía eventos a los suscriptores de `getVolume`.
- Devuelve `list_apps.json` y `external_inputs.json`.
- Expone un pointer socket que registra en consola los botones recibidos.
- Responde a M‑SEARCH en `239.255.255.250:1900`.

```bash
dart run tool/fake_webos_tv.dart
# En el emulador de Android, la PC es 10.0.2.2 → agregar el TV por IP: 10.0.2.2
```

### 12.5 Pruebas de integración (`integration_test/`)

Con el TV falso corriendo:
1. Onboarding → Devices → agregar `10.0.2.2` → emparejar → llega a Remote.
2. Tocar Vol + → el volumen mostrado pasa de 10 a 11.
3. Pestaña Apps → abrir "YouTube" → el TV falso registra el `launch`.
4. Cerrar y abrir la app → entra directo a Remote ya conectado (`client-key` guardada).

```bash
flutter test integration_test/app_flow_test.dart -d emulator-5554
```

### 12.6 Checklist manual (TV real)

| # | Prueba | Celular con IR | Celular sin IR | iPhone |
|---|---|---|---|---|
| 1 | Descubrir el TV automáticamente | ☐ | ☐ | ☐ (IP manual si no hay multicast) |
| 2 | Emparejar y reabrir sin volver a emparejar | ☐ | ☐ | ☐ |
| 3 | Todas las teclas ✅ por Wi‑Fi | ☐ | ☐ | ☐ |
| 4 | Todas las teclas ✅ por IR (Wi‑Fi del celular apagado) | ☐ | n/a | n/a |
| 5 | Encender con el TV apagado (IR) | ☐ | n/a | n/a |
| 6 | Encender con el TV apagado (WoL) | ☐ | ☐ | ☐ |
| 7 | Apagar el router del TV en medio de un uso → respaldo por IR + snackbar | ☐ | n/a | n/a |
| 8 | Mantener presionado Vol+ / flechas | ☐ | ☐ | ☐ |
| 9 | Touchpad, teclado y apps | ☐ | ☐ | ☐ |
| 10 | Modo oscuro, rotación, tamaño de fuente grande | ☐ | ☐ | ☐ |

### 12.7 Comandos y CI

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test --coverage
# Ver cobertura: abrir coverage/lcov.info con Coverage Gutters
```

`.github/workflows/ci.yml`, en cada push y PR a `main`:
1. `actions/checkout`
2. `subosito/flutter-action` (canal estable, con caché)
3. `flutter pub get`
4. `dart run build_runner build --delete-conflicting-outputs`
5. `dart format --set-exit-if-changed .`
6. `flutter analyze --fatal-infos`
7. `flutter test --coverage`
8. `cd android && ./gradlew testDebugUnitTest` (tests de Kotlin)
9. `flutter build apk --debug` (verifica que compila)

---

## 13. Fases de desarrollo y criterios de aceptación

Cada fase termina con: `flutter analyze` sin avisos, tests en verde, la cobertura de la §12.1 cumplida para el código nuevo y **un commit o PR por fase**.

### Fase 0: Base (½ día)
- Estructura de carpetas de la §6.3, dependencias (§4), `analysis_options.yaml`, `.vscode/extensions.json`, CI (§12.7), l10n es/en y tema (§11.8).
- Entidades de Domain, `RemoteKey` completo (§7.2), contrato `RemoteChannel`, `CommandRoutingPolicy` con todos sus tests y `FakeRemoteChannel`.
- **Aceptación:** la app abre una `RemotePage` provisional que imprime en el log la tecla y el canal elegido. CI en verde.

### Fase 1: Wi‑Fi con IP manual (2–3 días)
- `tool/fake_webos_tv.dart` (§12.4).
- `WebOsSocketDataSource` (wss→ws, registro, peticiones, suscripciones, reconexión), `PointerSocketDataSource`, `SsapKeyMapper`, `WebOsRemoteChannel`.
- `devices`: AddTvSheet (IP manual), PairingPage y almacenamiento seguro de la `client-key`.
- Pestaña Control funcional por Wi‑Fi + barra de volumen.
- **Aceptación:** con el TV real o el falso: emparejar, controlar volumen y navegación, cerrar y reabrir sin volver a emparejar.

### Fase 2: Infrarrojo (1–2 días)
- Permisos (§5.1), `IrPlugin.kt` (§8.3), `IrPlatformDataSource`, `NecEncoder`, `LgIrCodeTable`, `IrRemoteChannel`.
- `IrDiagnosticsPage` con prueba por tecla, código personalizado y overrides.
- **Aceptación:** en un celular con IR y sin Wi‑Fi, todas las teclas ✅ funcionan. Las ⚠️ quedan marcadas como funciona/no funciona en el diagnóstico. En un celular sin IR, la app no se rompe y oculta todo lo de IR.

### Fase 3: Modo híbrido (1–2 días)
- `SendRemoteKey` con respaldo, reglas de `power` (§10), `WolDataSource` y lectura/edición de la MAC.
- Chips de estado en vivo, selector de modo en ajustes, botones deshabilitados con su motivo.
- **Aceptación:** checklist manual 5, 6 y 7 en verde.

### Fase 4: Descubrimiento y multi‑TV (1–2 días)
- `SsdpDataSource` + `MulticastLock`, escaneo de subred de respaldo y DevicesPage completa (renombrar, olvidar, seleccionar).
- Reconexión al volver a primer plano (`AppLifecycleListener`) y al cambiar de red.
- **Aceptación:** el TV aparece solo en menos de 4 s. Con dos TVs (o TV real + falso) se puede cambiar entre ellos.

### Fase 5: UI completa y extras (3–5 días)
- Diseño final de la §11 (D‑pad circular, rockers, repetición al mantener, animaciones), Onboarding, Touchpad, Apps, NumpadSheet, KeyboardSheet, InputsSheet, accesos directos y teclas de color.
- Accesibilidad (`Semantics`, tamaños de toque, contraste), modo oscuro, pantalla siempre encendida.
- Pruebas de integración (§12.5).
- **Aceptación:** checklist manual completo (§12.6) en verde. Cobertura total ≥ 80 %.

---

## 14. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| Mi celular no tiene IR | Las fases 1, 3, 4 y 5 funcionan solo con Wi‑Fi. IR se prueba con otro equipo. |
| Un código IR ⚠️ no funciona en mi modelo | IrDiagnosticsPage + código personalizado + override por TV. |
| Un firmware nuevo cambia el puerto o el TLS | Se intenta 3001/wss y luego 3000/ws. Errores claros en la UI. |
| El TV niega el pointer socket | Usar el manifiesto firmado de una librería conocida (§9.3). Respaldo: flechas por IR. |
| WoL no enciende el TV | Explicar en la app qué ajuste activar. Usar IR si existe. |
| SSDP bloqueado (router o iOS) | IP manual + escaneo de subred. |
| `transmit()` congela la UI | Ejecutarlo en un `Executor` de Kotlin (§8.3). |

---

## 15. Reglas para la IA o la persona que implemente

1. **Seguir este documento**: nombres de clases, carpetas, rutas, tablas y textos. Si hay que desviarse, actualizar este archivo en el mismo commit y explicar por qué.
2. **Trabajar por fases** (§13), en orden. No adelantar funcionalidades de fases futuras.
3. **Respetar las capas** (§6.1): nada de Flutter ni `dart:io` en `domain/`, nada de `data/` en `presentation/`.
4. **Escribir los tests junto con el código.** Ninguna clase de Domain o Data se entrega sin su `_test.dart`.
5. **No agregar paquetes** que no estén en la §4 sin justificarlo aquí. No usar Rust.
6. **Usar los códigos IR de la tabla 7.2.** No inventar códigos nuevos: si falta uno, se agrega como ⚠️ y se valida con el diagnóstico.
7. **No pedir permisos** fuera de la §5.
8. Antes de cada commit: `dart format .`, `flutter analyze` y `flutter test` en verde.
9. Commits en inglés con Conventional Commits (`feat:`, `fix:`, `test:`, `chore:`, `docs:`, `refactor:`, `ci:`): **un commit por cada feat/fix**, en la rama de la fase, **sin marca de agua** (sin `Co-Authored-By`, sin "Generated with", sin mencionar IAs). Detalle en [BITACORA.md](BITACORA.md) → Convención de commits.
10. Textos de la UI siempre en los `.arb` (es/en), nunca escritos directamente en el código.
