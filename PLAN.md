# LG Remote: plan de desarrollo

Control remoto para televisores **LG webOS** hecho en **Flutter** que funciona por dos caminos:

1. **Infrarrojo (IR)**: el celular emite la señal como el control original. No necesita red, pero el celular debe tener emisor IR.
2. **Wi‑Fi (red local)**: el celular habla con el TV por la API de webOS (WebSocket) cuando ambos están en la misma red.
3. **Modo híbrido**: la app detecta qué canales hay y elige el mejor para cada comando.

> Estado actual: proyecto Flutter recién creado (`com.repluis.lg_remote`, Dart SDK ^3.13, Android con Kotlin DSL). Todavía no hay código propio.

---

## 1. Decisión de tecnologías

| Pieza | Tecnología | Por qué |
|---|---|---|
| UI y lógica de la app | **Flutter / Dart** | Ya está el proyecto. Una sola base de código. |
| Wi‑Fi (webOS) | **Dart puro** (`dart:io` WebSocket + UDP) | WebSocket, SSDP y Wake‑on‑LAN se hacen en Dart sin código nativo. |
| Infrarrojo | **Kotlin** (Platform Channel) | La única forma de usar el emisor IR es la API de Android `ConsumerIrManager`, que solo existe del lado nativo. |
| Estado | **Riverpod** | Simple, se puede testear y sirve para inyectar los transportes (IR / Wi‑Fi / mock). |
| Persistencia | `shared_preferences` + `flutter_secure_storage` | Guardar TVs conocidos y la `client-key` de emparejamiento. |
| Rust | **No por ahora** (opcional en la fase 6) | Ver abajo. |

### ¿Y Rust?

Rust está de moda y es excelente, pero **en este proyecto no resuelve ningún problema real**:

- El IR **obliga** a usar Kotlin, porque la API es de Android. Rust no puede llamar al emisor IR sin pasar igual por Kotlin/JNI.
- El protocolo webOS es JSON por WebSocket, y Dart lo maneja perfecto.
- No hay cálculo pesado: codificar un pulso IR son unas 70 operaciones.

Meter Rust (vía `flutter_rust_bridge`) añade compilación cruzada por arquitectura, NDK, un toolchain extra y un build más lento. **Recomendación:** arrancar con Flutter + Kotlin. Si después quieres lucirlo en el portafolio, en la fase 6 se puede mover a Rust el núcleo "puro" (codificador NEC y constructor de mensajes SSAP) como una librería con tests, sin tocar la arquitectura, porque va detrás de interfaces.

---

## 2. Limitaciones que hay que conocer antes

### Infrarrojo
- **Solo Android, y solo algunos celulares** traen emisor IR: la mayoría de Xiaomi/Redmi/POCO, algunos Huawei/Honor, Samsung antiguos (hasta el S6) y algunos Vivo/Realme.
- **iPhone no tiene IR.** En iOS la app funcionará solo por Wi‑Fi.
- El TV debe tener receptor IR. Casi todos los LG webOS lo tienen (los "Magic Remote" son RF/Bluetooth pero el TV *también* acepta IR). Hay que confirmarlo con tu modelo.
- IR es **unidireccional**: no sabemos si el TV recibió el comando ni en qué estado está (volumen, app abierta, encendido).

### Wi‑Fi
- Celular y TV en **la misma red local**.
- En el TV hay que activar:
  - *Configuración → General → Dispositivos → Ajustes de TV externo → **LG Connect Apps*** (el nombre cambia según la versión de webOS: "Mobile TV On", "Encender con Wi‑Fi", etc.).
  - Para **encender** por red: *"Encender TV con Wi‑Fi / Mobile TV On"* o *Quick Start+*. Si no, el TV apagado no responde.
- La **primera conexión** muestra en el TV un aviso de "¿Permitir este dispositivo?" que hay que aceptar con el control. Después guardamos la `client-key` y ya no vuelve a preguntar.
- Firmwares recientes exigen **`wss://IP:3001`** (TLS con certificado autofirmado). Los antiguos usan `ws://IP:3000`. Hay que soportar ambos.

### Checklist antes de programar
- [ ] Modelo exacto del TV y versión de webOS (Configuración → Soporte → Información del TV).
- [ ] ¿Tu celular tiene emisor IR? (lo verificaremos en la fase 2 con `hasIrEmitter()`).
- [ ] IP del TV en tu red (para pruebas manuales antes del autodescubrimiento).
- [ ] Activar LG Connect Apps / Mobile TV On en el TV.

---

## 3. Cómo funciona cada canal

### 3.1 Infrarrojo: protocolo NEC de LG

LG usa **NEC a 38 kHz**. Cada botón = dirección + comando:

```
Dirección LG: 0x04  (se envía 0x04, 0xFB)
Trama: [9000 µs ON][4500 µs OFF] + 32 bits + [562 µs ON]
  bit 0 → 562 µs ON + 562 µs OFF
  bit 1 → 562 µs ON + 1687 µs OFF
Orden: address, ~address, command, ~command (LSB primero)
```

Códigos de comando de referencia (se validan contra el TV real en la fase 2):

| Botón | Cmd | Botón | Cmd |
|---|---|---|---|
| Power | `0x08` | OK | `0x44` |
| Vol + | `0x02` | Arriba | `0x40` |
| Vol − | `0x03` | Abajo | `0x41` |
| Mute | `0x09` | Izquierda | `0x07` |
| Canal + | `0x00` | Derecha | `0x06` |
| Canal − | `0x01` | Atrás | `0x28` |
| Input | `0x0B` | Home | `0x7C` |
| Ajustes | `0x43` | 0–9 | `0x10`–`0x19` |

Flujo: **Dart** codifica el comando a un arreglo de pulsos (`List<int>` en µs) → **MethodChannel** → **Kotlin** llama `ConsumerIrManager.transmit(38000, pattern)`.

La codificación se hace **en Dart** (no en Kotlin) para poder testearla con tests unitarios normales y dejar Kotlin como un "puente tonto" de 30 líneas.

### 3.2 Wi‑Fi: API SSAP de webOS

1. **Descubrimiento (SSDP)**: enviar `M-SEARCH` por UDP multicast a `239.255.255.250:1900` con `ST: urn:lge-com:service:webos-second-screen:1`. El TV responde con su IP. Si falla, ingresar la IP a mano.
2. **Conexión**: WebSocket a `wss://IP:3001` (aceptando el certificado autofirmado *solo para esa IP*) con respaldo a `ws://IP:3000`.
3. **Registro**: mensaje `register` con un manifiesto de permisos. Primera vez: el TV pide confirmación y devuelve `client-key`. Siguientes veces: se manda la `client-key` guardada.
4. **Comandos** (`request` + URI):

| Acción | URI SSAP |
|---|---|
| Subir/bajar volumen | `ssap://audio/volumeUp` / `volumeDown` |
| Mute | `ssap://audio/setMute` |
| Leer volumen (feedback) | `ssap://audio/getVolume` (suscripción) |
| Apagar | `ssap://system/turnOff` |
| Canal ± | `ssap://tv/channelUp` / `channelDown` |
| Listar / abrir apps | `ssap://com.webos.applicationManager/listApps`, `ssap://system.launcher/launch` |
| Cambiar entrada | `ssap://tv/switchInput` |
| Escribir texto | `ssap://com.webos.service.ime/insertText` |
| Notificación | `ssap://system.notifications/createToast` |

5. **Flechas, OK, Atrás, Home y touchpad**: pedir `ssap://com.webos.service.networkinput/getPointerInputSocket`. Devuelve un *segundo* WebSocket donde se mandan mensajes de texto plano:
   ```
   type:button\nname:UP\n\n
   type:move\ndx:10\ndy:-4\ndown:0\n\n
   type:click\n\n
   ```
6. **Encender**: con el TV apagado el WebSocket no existe. Se usa **Wake‑on‑LAN**: paquete mágico UDP a la MAC del TV (la MAC se guarda en la primera conexión exitosa).

---

## 4. Modo híbrido: qué canal usar para cada cosa

La app mantiene el estado de ambos canales (`irAvailable`, `wifiConnected`) y un **router de comandos** decide:

| Comando | 1ª opción | Respaldo | Motivo |
|---|---|---|---|
| Encender | IR | Wake‑on‑LAN | IR enciende siempre. WoL depende de la configuración del TV. |
| Apagar | Wi‑Fi | IR | Wi‑Fi confirma la acción. IR es un *toggle* (podría encender por error). |
| Volumen / Mute | Wi‑Fi | IR | Wi‑Fi devuelve el nivel actual para mostrarlo en la UI. |
| Flechas / OK / Atrás / Home | Wi‑Fi | IR | Latencia similar. Wi‑Fi no requiere apuntar al TV. |
| Canales, números, input | Wi‑Fi | IR | |
| Abrir app, teclado, touchpad, toast | Wi‑Fi | — (se deshabilita) | No existe en IR. |

El usuario además puede **forzar** un modo (Auto / Solo IR / Solo Wi‑Fi) desde ajustes. Si el canal elegido falla (timeout de 1,5 s en Wi‑Fi), se reintenta por el otro y se muestra un aviso discreto.

---

## 5. Arquitectura: Clean Architecture organizada por features

Para este proyecto la mejor opción es **Clean Architecture *feature‑first*** con **Riverpod** como inyección de dependencias y estado. Es el estándar más usado hoy en Flutter profesional. Encaja muy bien aquí porque el corazón de la app ("enviar un comando al TV") **no debe saber** si sale por IR, Wi‑Fi o, en el futuro, Rust.

### 5.1 Capas y regla de dependencias

```
┌──────────────────────────────────────────────┐
│ PRESENTATION  (Flutter: widgets, Notifiers)  │  ← conoce Domain
├──────────────────────────────────────────────┤
│ DOMAIN  (Dart puro: entidades, casos de uso, │  ← NO conoce a nadie
│          contratos de repositorio)           │
├──────────────────────────────────────────────┤
│ DATA  (repositorios impl., datasources,      │  ← implementa Domain
│        modelos/DTO, mappers)                 │
├──────────────────────────────────────────────┤
│ PLATFORM  (Kotlin IR, dart:io WebSocket/UDP, │  ← detalles externos
│            storage, futuro Rust)             │
└──────────────────────────────────────────────┘
```

**Regla de oro:** las dependencias solo apuntan **hacia Domain**. Domain es Dart puro: sin `flutter`, sin `dart:io` y sin paquetes de terceros (salvo utilidades como `equatable`/`fpdart`). Así:
- Todo Domain se testea con tests unitarios rápidos, sin dispositivo.
- Cambiar IR de Kotlin a Rust, o `ws` por `wss`, solo toca **Data**.
- La UI nunca importa nada de Data: recibe casos de uso por Riverpod.

### 5.2 Responsabilidad de cada capa

| Capa | Contiene | Ejemplos en este proyecto |
|---|---|---|
| **Domain / entities** | Objetos de negocio inmutables | `TvDevice`, `RemoteKey`, `ChannelStatus`, `ControlMode`, `VolumeState` |
| **Domain / repositories** | Contratos (interfaces) | `RemoteChannel` (IR / Wi‑Fi), `TvDeviceRepository`, `SettingsRepository` |
| **Domain / usecases** | Una acción de negocio por clase | `SendRemoteKey`, `PowerOnTv`, `PairTv`, `DiscoverTvs`, `LaunchApp`, `WatchVolume` |
| **Domain / services** | Reglas puras que no son de un solo repo | `CommandRoutingPolicy` (tabla híbrida de la sección 4) |
| **Data / datasources** | Hablan con el mundo exterior | `IrPlatformDataSource` (MethodChannel), `WebOsSocketDataSource`, `SsdpDataSource`, `WolDataSource`, `SecureStorageDataSource` |
| **Data / models** | DTO + `fromJson`/`toJson` | `SsapRequestModel`, `SsapResponseModel`, `TvDeviceModel` |
| **Data / mappers / encoders** | Traducciones puras | `NecEncoder`, `LgIrCodeTable`, `SsapCommandMapper` |
| **Data / repositories** | Implementan contratos de Domain | `IrRemoteChannel`, `WebOsRemoteChannel`, `TvDeviceRepositoryImpl` |
| **Presentation** | Widgets + `Notifier`/`AsyncNotifier` + estado de pantalla | `RemotePage`, `RemoteController`, `DevicesPage`, `PairingDialog` |

### 5.3 Estructura de carpetas

```
lib/
├── main.dart                          # ProviderScope + bootstrap
├── app/
│   ├── app.dart                       # MaterialApp.router
│   ├── router.dart                    # go_router
│   └── theme/
├── core/                              # compartido, sin lógica de features
│   ├── error/
│   │   ├── failures.dart              # sealed class Failure (Domain)
│   │   └── exceptions.dart            # excepciones de Data
│   ├── result/result.dart             # Either<Failure, T> (fpdart) o Result propio
│   ├── usecase/usecase.dart           # abstract class UseCase<T, Params>
│   ├── platform/channels.dart         # nombres de MethodChannel
│   └── utils/logger.dart
│
└── features/
    ├── remote_control/                # ← feature principal
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── remote_key.dart
    │   │   │   ├── channel_status.dart
    │   │   │   └── control_mode.dart  # auto | irOnly | wifiOnly
    │   │   ├── repositories/
    │   │   │   └── remote_channel.dart        # contrato común IR/Wi‑Fi
    │   │   ├── services/
    │   │   │   └── command_routing_policy.dart
    │   │   └── usecases/
    │   │       ├── send_remote_key.dart       # usa la policy + fallback
    │   │       ├── power_on_tv.dart           # IR → WoL
    │   │       ├── watch_channel_status.dart
    │   │       ├── launch_app.dart
    │   │       └── send_text.dart
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── ir_platform_datasource.dart     # MethodChannel 'lg_remote/ir'
    │   │   │   ├── webos_socket_datasource.dart    # WebSocket SSAP + registro
    │   │   │   ├── pointer_socket_datasource.dart  # flechas / touchpad
    │   │   │   └── wol_datasource.dart
    │   │   ├── encoders/
    │   │   │   ├── nec_encoder.dart
    │   │   │   └── lg_ir_code_table.dart
    │   │   ├── mappers/ssap_command_mapper.dart
    │   │   ├── models/ssap_message_model.dart
    │   │   └── repositories/
    │   │       ├── ir_remote_channel.dart
    │   │       └── webos_remote_channel.dart
    │   └── presentation/
    │       ├── providers/remote_providers.dart     # wiring DI
    │       ├── controllers/remote_controller.dart  # Notifier<RemoteState>
    │       ├── state/remote_state.dart
    │       ├── pages/remote_page.dart
    │       └── widgets/ (dpad.dart, volume_rocker.dart, touchpad.dart, channel_chips.dart)
    │
    ├── devices/                       # descubrir, emparejar, elegir TV
    │   ├── domain/   (TvDevice, TvDeviceRepository, DiscoverTvs, PairTv, SelectTv)
    │   ├── data/     (SsdpDataSource, SecureStorageDataSource, TvDeviceRepositoryImpl)
    │   └── presentation/ (DevicesPage, PairingDialog, DevicesController)
    │
    └── settings/                      # modo Auto/IR/Wi‑Fi, vibración, tema
        ├── domain/
        ├── data/
        └── presentation/

android/app/src/main/kotlin/com/repluis/lg_remote/
├── MainActivity.kt                    # registra IrPlugin
└── ir/IrPlugin.kt                     # hasIrEmitter(), getCarrierFrequencies(), transmit()

test/                                  # espejo de lib/
├── features/remote_control/domain/...      # casos de uso + policy (mocks)
├── features/remote_control/data/...        # NecEncoder, mapper, datasources fake
└── features/remote_control/presentation/...# widget tests
```

### 5.4 Contratos clave (Domain)

```dart
// domain/repositories/remote_channel.dart
abstract interface class RemoteChannel {
  ChannelKind get kind;                         // ir | wifi
  Stream<ChannelStatus> watchStatus();          // available / connecting / unavailable
  bool supports(RemoteKey key);
  Future<Result<void>> send(RemoteKey key);
}

// domain/services/command_routing_policy.dart  (puro, 100% testeable)
class CommandRoutingPolicy {
  List<ChannelKind> orderFor(RemoteKey key, ControlMode mode,
                             {required bool irUp, required bool wifiUp});
}

// domain/usecases/send_remote_key.dart
class SendRemoteKey implements UseCase<void, RemoteKey> {
  SendRemoteKey(this._channels, this._policy, this._settings);
  // 1. pide el orden a la policy  2. intenta canal 1  3. si falla → canal 2
  // 4. devuelve Failure tipado (NoChannelAvailable, TvRejected, Timeout…)
}
```

### 5.5 Flujo de un botón (ej. "Volumen +")

```
VolumeRocker (widget)
  → RemoteController.press(RemoteKey.volumeUp)        [presentation]
    → SendRemoteKey(volumeUp)                         [domain]
      → CommandRoutingPolicy → [wifi, ir]             [domain]
      → WebOsRemoteChannel.send()                     [data]
          → SsapCommandMapper → ssap://audio/volumeUp
          → WebOsSocketDataSource (WebSocket)         [platform]
      ✗ timeout → IrRemoteChannel.send()              [data]
          → NecEncoder(0x04, 0x02) → pulsos µs
          → IrPlatformDataSource → Kotlin transmit()  [platform]
  ← Result → RemoteState (vibración, aviso "enviado por IR")
```

### 5.6 Convenciones

- **Errores:** Data lanza `Exception`s. El repositorio las captura y devuelve `Failure` (sealed class). La UI solo ve `Failure`, nunca excepciones crudas.
- **Inmutabilidad:** entidades y estados con `freezed` (o `final` + `equatable`).
- **DI:** un archivo `*_providers.dart` por feature. Los tests sobreescriben providers con `ProviderScope(overrides: [...])`.
- **Features independientes:** `remote_control` no importa la capa `data` de `devices`. Solo usa sus contratos de Domain (p. ej. `TvDeviceRepository.selected`).
- **Lints:** `flutter_lints` + reglas extra (`always_declare_return_types`, `prefer_final_locals`, `avoid_dynamic_calls`) y, opcionalmente, `import_lint` para bloquear imports que rompan las capas.
- **Rust (fase 6):** sería solo otra implementación dentro de `data/encoders` o `data/datasources`. Domain y Presentation no cambian.

---

## 6. Dependencias previstas

```yaml
dependencies:
  flutter_riverpod: ^2.x
  shared_preferences: ^2.x
  flutter_secure_storage: ^9.x
  network_info_plus: ^6.x      # IP/subred del celular
  wake_on_lan: ^4.x            # o implementación propia (~20 líneas)
  go_router: ^14.x             # navegación
  fpdart: ^1.x                 # Either/Result para Failures (o Result propio)
  freezed_annotation: ^2.x     # entidades/estados inmutables
  json_annotation: ^4.x
dev_dependencies:
  mocktail: ^1.x
  build_runner: ^2.x
  freezed: ^2.x
  json_serializable: ^6.x
```

(WebSocket y UDP salen de `dart:io`, sin paquetes extra. Las versiones exactas se fijan al instalar.)

### Configuración nativa

**Android (`AndroidManifest.xml`)**
```xml
<uses-permission android:name="android.permission.TRANSMIT_IR"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE"/>
<uses-permission android:name="android.permission.CHANGE_WIFI_MULTICAST_STATE"/>
<uses-feature android:name="android.hardware.consumerir" android:required="false"/>
```
- `required="false"` para que la app se pueda instalar en celulares sin IR.
- `network_security_config.xml` permitiendo tráfico en claro (`ws://`) para la red local.
- Tomar un `MulticastLock` mientras dura el SSDP. Sin él, Android descarta las respuestas multicast.

**iOS (`Info.plist`)**
- `NSLocalNetworkUsageDescription` y `NSBonjourServices`.
- El multicast (SSDP) en iOS requiere el entitlement `com.apple.developer.networking.multicast`, que Apple aprueba a pedido. Mientras tanto: ingreso de IP manual o escaneo del puerto 3001 en la subred.

---

## 7. Fases de desarrollo

### Fase 0: Base del proyecto (½ día)
- Estructura Clean Architecture de la sección 5 (`core/` + features), Riverpod, go_router, tema, `flutter_lints` estricto.
- `RemoteKey`, contrato `RemoteChannel`, `CommandRoutingPolicy` con tests, `FakeRemoteChannel` que solo hace log.
- **Entregable:** la app corre y la UI de botones mínima imprime en consola.

### Fase 1: Wi‑Fi básico con IP manual (2–3 días)
- `WebOsClient`: conectar `wss:3001` → respaldo `ws:3000`, registro, guardar `client-key`.
- Comandos simples: volumen, mute, canal, apagar, toast de prueba.
- Socket de puntero: flechas, OK, atrás, home.
- **Entregable:** escribes la IP, aceptas en el TV y controlas volumen y navegación.
- *Se empieza por Wi‑Fi porque funciona en cualquier celular (incluido el emulador conectado a tu red) y da feedback.*

### Fase 2: Infrarrojo (1–2 días)
- `IrPlugin.kt` + `MethodChannel`.
- `NecEncoder` en Dart con tests unitarios (comparar contra tramas conocidas).
- Pantalla de diagnóstico: "¿Tiene IR? / frecuencias soportadas / probar Power".
- Validar cada código de la tabla contra tu TV y corregir los que no respondan.
- **Entregable:** con el Wi‑Fi apagado, el celular controla el TV por IR.
- *Requiere un celular físico con IR: el emulador no tiene.*

### Fase 3: Modo híbrido (1–2 días)
- `CommandRouter` con la tabla de la sección 4.
- Estado de canales en vivo (chips "IR ✓ / Wi‑Fi ✓" en la UI).
- Fallback automático + selector Auto/IR/Wi‑Fi.
- Wake‑on‑LAN para encender sin IR (guardar la MAC del TV).

### Fase 4: Descubrimiento y multi‑TV (1–2 días)
- SSDP con `MulticastLock`, lista de TVs encontrados, renombrar y elegir uno por defecto.
- Reconexión automática al volver a la app (lifecycle) y al cambiar de red.

### Fase 5: UI "premium" y extras (3–5 días)
- Diseño del control: D‑pad circular, gestos de swipe como flechas, touchpad para el puntero.
- Feedback háptico, volumen actual en pantalla, lista de apps con iconos para abrirlas.
- Teclado remoto (escribir en YouTube/Netflix desde el celular).
- Widget en pantalla de inicio / botones en notificación (Android).
- Modo oscuro, accesibilidad, i18n (es/en).

### Fase 6 (opcional): Rust para portafolio
- Crate `lg_remote_core` con `nec_encoder` + constructor/parseo de mensajes SSAP.
- Integrar con `flutter_rust_bridge` como otra implementación detrás de las mismas interfaces.
- Mantener los mismos tests y comparar resultados Dart vs Rust.

---

## 8. Estrategia de pruebas

| Qué | Cómo |
|---|---|
| `NecEncoder`, `lg_ir_codes` | Tests unitarios: trama esperada en µs. |
| `ssap_commands`, parseo de respuestas | Tests unitarios con JSON reales capturados del TV. |
| `CommandRoutingPolicy`, `SendRemoteKey` | Tests de Domain con `FakeRemoteChannel` simulando IR caído o Wi‑Fi caído. |
| `WebOsSocketDataSource` | Test de integración contra un servidor WebSocket local falso. |
| UI | Widget tests de la pantalla del control con providers sobreescritos. |
| Real | Checklist manual en TV + celular con IR + celular sin IR + iPhone. |

---

## 9. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| Mi celular no tiene IR | Fase 1 (Wi‑Fi) funciona sola. IR se prueba con otro equipo o se deja como opcional. |
| Algún código IR no coincide con mi modelo | Pantalla de diagnóstico + tabla editable/override por TV. |
| Firmware nuevo cambia puerto o TLS | Probar 3001/wss y 3000/ws. Errores claros en la UI. |
| WoL no enciende el TV | Explicar en la app qué ajuste activar. Usar IR si existe. |
| SSDP bloqueado (router o iOS) | IP manual y escaneo de subred como respaldo. |

---

## 10. Cómo lo vamos a trabajar

1. Completar el **checklist de la sección 2** (modelo de TV, ¿tu celular tiene IR?).
2. Ir **fase por fase**: cada fase termina con algo funcionando en el TV real y con sus tests.
3. Un commit o PR por fase en `main`.
4. Siguiente paso concreto: **Fase 0 + Fase 1** (estructura y control por Wi‑Fi con IP manual).
