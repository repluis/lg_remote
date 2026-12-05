# Bitácora del proyecto LG Remote

Registro vivo del trabajo. **Toda IA o persona que trabaje en el proyecto debe leerla al empezar y actualizarla al terminar.**

- Especificación: [PLAN.md](PLAN.md) (manda sobre esta bitácora).
- Guía de OpenCode + NVIDIA: `C:\Users\antoc\OneDrive\Escritorio\ias\opencode-nvidia-y-orquestacion.md`

---

## Roles

| Quién | Rol |
|---|---|
| **Claude (Claude Code)** | **Orquestador.** No escribe el código de las fases: prepara la instrucción, la delega a OpenCode, revisa el resultado (diff, `flutter analyze`, `flutter test`) y actualiza esta bitácora. Solo corrige él mismo si la corrección es mínima. |
| **OpenCode** (`nvidia/nvidia/nemotron-3-ultra-550b-a55b`) | **Implementador.** Ejecuta una fase o subfase por encargo, en su rama, y **hace un commit por cada `feat`/`fix`** según la convención de abajo. |
| **Luis (usuario)** | Decide, prueba en el TV y celular reales, hace o aprueba los commits y el merge a `main`. |

---

## Convención de commits (obligatoria)

- **En inglés**, con [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `test:`, `refactor:`, `chore:`, `docs:`, `ci:`. Scope opcional: `feat(remote): ...`.
- **Un commit por cada funcionalidad (`feat`) o corrección (`fix`)**, no un único commit gigante por fase. Ejemplo para la fase 0: `chore: add dependencies and lints`, `feat(core): add failures and result type`, `feat(remote): add command routing policy`, `test(remote): cover routing policy rules`.
- **Sin marca de agua:** nada de `Co-Authored-By`, `Generated with ...`, `🤖`, ni ninguna mención a IA, Claude, OpenCode o modelos en el mensaje.
- El autor es el usuario git configurado (`luis2000`). No cambiar `user.name` ni `user.email`.
- Commits **solo en la rama de la fase** (`feat/phase-N`), nunca directo en `main`.
- Antes de cada commit: `dart format .` y `flutter analyze` sin errores. Los tests de lo que se commitea deben pasar.
- No hacer `push`, `merge` ni `rebase`. Eso lo decide Luis después de la revisión de Claude.

---

## Estado general

| Fase | Descripción (PLAN.md §13) | Estado | Rama | Responsable |
|---|---|---|---|---|
| Plan | Especificación completa en PLAN.md | ✅ Hecho | `main` | Claude |
| 0 | Base: estructura, dependencias, lints, CI, l10n, tema, domain, routing policy | ✅ Hecho (en `main`) | `feat/phase-0` | OpenCode |
| 1 | Wi‑Fi con IP manual + TV falso | ✅ Hecho (en `main`), falta prueba con TV real | `feat/phase-1` | OpenCode + Claude |
| 2 | Infrarrojo (Kotlin + NEC) + diagnóstico | ✅ Hecho (en `main`), falta probar con celular con IR | `feat/phase-2` | OpenCode + Claude |
| 3 | Modo híbrido + Wake‑on‑LAN | ✅ Hecho (en `main`), falta checklist manual 5‑7 con TV real | `feat/phase-3` | Claude |
| 4 | Descubrimiento SSDP + multi‑TV | ⏳ Siguiente | — | — |
| 5 | UI completa, extras, integración | ⏳ Pendiente | — | — |

Leyenda: ⏳ pendiente · 🔄 en curso · 👀 en revisión · 🔧 con correcciones · ✅ hecho (merge a `main`) · ⛔ bloqueado

---

## Tarea actual

- **Siguiente: fase 4** (descubrimiento SSDP + multi‑TV + reconexión por ciclo de vida).
- **Luis:** probar con el TV real (IP del TV + LG Connect Apps + "Encender con Wi‑Fi"/Mobile TV On) los puntos 2, 3, 6 y 7 del checklist §12.6.

---

## Checklist por fase

### Fase 0: Base
- [x] Estructura de carpetas (§6.3)
- [x] Dependencias (§4) y `flutter pub get`
- [x] `analysis_options.yaml` (§6.6)
- [x] `.vscode/extensions.json` (§3.2)
- [x] CI `.github/workflows/ci.yml` (§12.7)
- [x] l10n es/en con gen-l10n
- [x] Tema Material 3 claro/oscuro (§11.8)
- [x] `core/`: Failure, exceptions, Result, UseCase, logger
- [x] Domain: `RemoteKey` completo (§7.2), `ChannelKind`, `ChannelStatus`, `ControlMode`, `RemoteChannel`
- [x] `CommandRoutingPolicy` (§10) + tests
- [x] `SendRemoteKey` con fallback + tests
- [x] `FakeRemoteChannel` + `RemotePage` provisional (estado con `Notifier`) + widget tests
- [x] `dart format`, `flutter analyze --fatal-infos` (0 avisos), `flutter test` (26/26) en verde
- [x] Revisión de Claude
- [x] Commits
- [x] Push + merge a `main`

### Fase 1: Wi‑Fi con IP manual
- [x] `tool/fake_webos_tv.dart` (§12.4)
- [x] `WebOsSocketDataSource`: wss:3001 → ws:3000, registro, peticiones por id, suscripciones, reconexión (§9.2–9.4)
- [x] `webos_manifest.dart` con el manifiesto firmado y su test (§9.3.1)
- [x] `PointerSocketDataSource` (§9.5)
- [x] `SsapKeyMapper` + tests (tabla §7.2)
- [x] `WebOsRemoteChannel`
- [x] Feature `devices`: AddTvSheet (IP manual), PairingPage, `client-key` en almacenamiento seguro
- [x] Pestaña Control funcional por Wi‑Fi + barra de volumen
- [x] Prueba con el TV falso
- [ ] Prueba con el TV real (Luis): emparejar, volumen, navegación, reabrir sin volver a emparejar
- [ ] Revisión + commit + merge

### Fase 2: Infrarrojo
- [x] Permisos en `AndroidManifest.xml` (§5.1)
- [x] `IrPlugin.kt` + `MethodChannel` (§8.3) + test JVM
- [x] `NecEncoder` + vectores de prueba (§8.2)
- [x] `LgIrCodeTable` (§7.2) con soporte de overrides
- [x] `IrRemoteChannel`
- [x] `IrDiagnosticsPage` (§11.7)
- [ ] Validar en el TV real los códigos ⚠️ (Luis, con un celular con IR)
- [ ] Revisión + commit + merge

### Fase 3: Modo híbrido
- [x] Reglas de `power` (§10): la política devuelve pasos (canal + tecla exacta, o WoL)
- [x] `WolDataSource` + MAC (lectura automática con `getinfo` y edición en Ajustes)
- [x] Chips de estado en vivo, selector de modo, botones deshabilitados con su motivo
- [x] Fake TV: `turnOff` lo apaga de verdad y despierta con el paquete mágico (UDP 9)
- [ ] Checklist manual 5, 6 y 7 (§12.6) con TV real (Luis)
- [x] Revisión + commit + merge

### Fase 4: Descubrimiento y multi‑TV
- [ ] `SsdpDataSource` + `MulticastLock`
- [ ] Escaneo de subred como respaldo
- [ ] DevicesPage completa (renombrar, olvidar, seleccionar)
- [ ] Reconexión por ciclo de vida de la app y por cambio de red
- [ ] Revisión + commit + merge

### Fase 5: UI completa y extras
- [ ] Diseño final de la §11 (D‑pad, rockers, repetición al mantener, animaciones)
- [ ] Onboarding, Touchpad, Apps, Numpad, Keyboard, Inputs
- [ ] Accesibilidad, modo oscuro, pantalla siempre encendida
- [ ] Pruebas de integración (§12.5)
- [ ] Checklist manual completo (§12.6) y cobertura ≥ 80 %
- [ ] Revisión + commit + merge

---

## Pendientes de Luis (necesitan una persona o el hardware)

- [ ] Modelo exacto del TV y versión de webOS
- [x] ¿El celular tiene emisor IR? → **No.** TECNO KJ7 (Android 14) no tiene `consumerir`. Para probar la fase 2 hace falta otro equipo con IR.
- [ ] IP del TV en la red (el celular está en `192.168.0.x`, IP `192.168.0.106`)
- [ ] Activar *LG Connect Apps* y *Mobile TV On* en el TV
- [ ] Revocar el token de GitHub que está en `.git/config` (quedó expuesto en el chat) y quitarlo de la URL del remoto
- [ ] Generar una clave nueva de NVIDIA cuando se termine de configurar (la actual quedó escrita en el chat)
- [ ] Cambiar el modelo por defecto en `~/.config/opencode/opencode.jsonc` (`z-ai/glm-5.3` fue retirado)

---

## Decisiones tomadas

| Fecha | Decisión | Motivo |
|---|---|---|
| 2026-12-04 | Flutter + Kotlin, **sin Rust** | Rust no resuelve ningún problema aquí (PLAN.md §1). |
| 2026-12-04 | Clean Architecture por features + Riverpod | PLAN.md §6. |
| 2026-12-04 | Manifiesto firmado copiado de aiowebostv (Apache‑2.0) | No se puede generar; es público (PLAN.md §9.3.1). |
| 2026-12-04 | Claude solo orquesta y revisa; OpenCode implementa | Ahorrar tokens de Claude. |
| 2026-12-04 | Modelo de OpenCode: `nemotron-3-ultra-550b-a55b` | `kimi-k3.1-pro` saturado (503); `glm-5.3` y `nemotron-3-super` retirados. |

---

## Registro (más reciente arriba)

### 2026-12-04
- **Claude (fase 3, sin OpenCode por pedido de Luis):** ✅ `analyze --fatal-infos` 0 · ✅ 200 tests Dart.
  - **Diseño:** `CommandRoutingPolicy.routeFor` devuelve `RouteStep` (`ChannelStep(canal, tecla)` o `WakeOnLanStep`), porque `power` envía teclas distintas según el paso (Wi‑Fi `powerOff` → IR `0xC5`; IR `0xC4` → WoL). Si en el diagnóstico IR se marcó `powerOn`/`powerOff` como "no funciona", usa `0x08`. `disabledReason` da el motivo del botón gris.
  - **Bugs de la fase 1 corregidos:** (1) el WebSocket se daba por "conectado" sin esperar el handshake (con el TV apagado parecía conectado y nunca caía a `ws:3000`); (2) tras una reconexión automática el canal **no se volvía a registrar**; (3) el estado Wi‑Fi era "activo" antes de registrarse; (4) `WatchSelectedTv` no emitía cuando cambiaban los datos del TV (renombrar/MAC); (5) cambiar la MAC recreaba la conexión Wi‑Fi.
  - **UI:** chips verde/gris/ámbar parpadeante con "Reintentar"; botones deshabilitados al 38 % con tooltip; snackbar de respaldo solo la primera vez; error legible en vez de `toString()`; tras encender (IR o WoL) reintenta Wi‑Fi cada 2 s durante 20 s. El selector de modo quedó solo en Ajustes.
  - **Pendiente real:** probar WoL con el TV real (requiere "Encender con Wi‑Fi"). El campo exacto de `getinfo` (§9.6 ⚠️) se lee de `wiredInfo`/`wifiInfo`/`macAddress`; si no viene, se escribe a mano.
- **Claude (cierre fase 2):** ✅ `analyze --fatal-infos` 0 · ✅ 174 tests Dart · ✅ 7 tests Kotlin (`:app:testDebugUnitTest`) · ✅ APK instalado y abre en el TECNO KJ7 · 10 commits sin marca de agua.
  - OpenCode (`super-vl`) dejó el plugin, el encoder y el canal **sin compilar ni probar**. Luis pidió detenerlo y Claude terminó la fase.
  - **Bugs corregidos:** import incorrecto `android.hardware.consumerir` (no compilaba), getters de frecuencia mal nombrados, `transmit` devolvía éxito **sin enviar nada** cuando no hay emisor (ahora `NO_IR_EMITTER`), tabla IR con mapa `const` inválido, faltaba `<uses-feature consumerir required=false>`, el canal nativo ausente (iOS/tests) rompía en vez de significar "sin IR".
  - **Verificado:** los 37 códigos ✅ de §7.2 coinciden bit por bit con lo que genera `NecEncoder`.
  - **Nuevo:** Ajustes (modo de control persistido) y Diagnóstico IR (probar cada código, marcas ✓/✗, código personalizado, overrides con pulsación larga). En un celular sin IR la entrada de diagnóstico se oculta.
  - **Desviación:** los overrides IR son globales, no por TV (el plan decía por TV). Se ajusta en la fase 4 (multi‑TV).
- **Claude (hotfix arranque, en `main`):** la app se quedaba **cargando para siempre**. Causas: (1) la pantalla de inicio nunca navegaba; (2) `SharedPreferences` nunca se inicializaba; (3) los streams de TVs eran *broadcast* y perdían el valor inicial; (4) nadie creaba el canal Wi‑Fi del TV seleccionado; (5) al reconectar, el canal **no se registraba con la client‑key** (el TV habría rechazado todo). Hecho en un `git worktree` aparte para no chocar con OpenCode.
- **Claude (cierre fase 1):** ✅ `flutter analyze --fatal-infos` 0 avisos · ✅ 118/118 tests · ✅ APK debug compila · ✅ firma del manifiesto verificada carácter por carácter (445/445) · 13 commits sin marca de agua. Fusionada a `main`.
  - **Cómo fue:** `nemotron-3-ultra` escribió el código pero se atascó con ~400 avisos de `analyze`. `nemotron-3.5-super-vl` (misma sesión) bajó a 14 en ~50 min y se estancó. **Claude intervino** y terminó.
  - **Bugs reales que corrigió Claude:** (1) `RemotePage` modificaba un provider dentro de `build()` (excepción de Riverpod en ejecución). (2) `TabBar` sin `DefaultTabController` (la pantalla del control no abría). (3) El canal mapeaba `SocketException` a error *inesperado* en vez de *TV no alcanzable*. (4) Las teclas no soportadas abrían una conexión antes de rechazarse. (5) El TV falso devolvía la ruta del puntero con la IP del cliente. (6) El botón Conectar no se activaba con una IP inválida y nunca se veía el error de validación. (7) `PairingPage` creaba el WebSocket directo (violación de capas): ahora usa `pairingChannelFactoryProvider`.
  - **Tests rehechos:** de `RemotePage` (fase 0, obsoletos) y de `RemotePage` con Wi‑Fi. Los tests de `devices` no tenían router inicial ni textos en español.
  - ⚠️ **Incidente:** al detener `opencode run` con TaskStop, **la sesión siguió corriendo en el servicio de fondo de OpenCode** y sobrescribió un archivo de Claude. Hubo que detener el proceso `opencode.exe` del servicio. **Lección:** para cortar un agente hay que detener también su servicio.
  - **Deuda técnica (para fase 5):** `TvDeviceRepository` devuelve `Either<Exception, …>` en vez de `Failure`. Los casos de uso de `devices` están todos en `tv_device.dart`. `PairingPage` todavía referencia el tipo `WebOsRemoteChannel`. Las etiquetas de los botones están en inglés y con poco contraste.
- **Claude:** prueba de modelos NVIDIA (misma tarea, verificada con Dart): más rápidos `laguna-xs-2.1` (1,7 s) y `nemotron-3.5-super-vl` (9,6 s); `nemotron-3-ultra` 28 s; `mistral-large-4` no respondió; `gpt-oss-20b` retirado.
- **Claude → OpenCode:** fase 1 delegada en `feat/phase-1`.
- **Claude:** fase 0 subida a `origin/main` (`e519a44`). Se agregó `.gitattributes` (LF en el repo) para eliminar los cambios "fantasma" por finales de línea (`59ababb`).
- **Claude:** celular de pruebas detectado: TECNO KJ7, Android 14, sin IR. Instalación del APK debug en curso.
- **Claude (cierre fase 0):** OpenCode aplicó las correcciones. `flutter analyze --fatal-infos` → *No issues found*. `flutter test` → 26/26 (nuevo test: YouTube deshabilitado sin Wi‑Fi). Estado con `Notifier` de Riverpod 3. 9 commits en inglés, sin marca de agua, autor `luis2000`. Los commits 5 y 6 del plan quedaron unidos en `fe5aa53`; se acepta.
  - ⚠️ **Incidente:** OpenCode ejecutó `git restore PLAN.md` porque la orden "do NOT modify PLAN.md" la interpretó como "deja PLAN.md igual que en git". Se perdieron los cambios sin commit de PLAN.md. **Claude los recuperó** del snapshot interno de OpenCode (`~/.local/share/opencode/snapshot/...`, blob `1a421d6`, hash verificado) y los commiteó en `docs:`.
  - **Lección para las próximas instrucciones:** commitear siempre PLAN.md y BITACORA.md **antes** de delegar, y agregar a cada instrucción: *"Never run git restore/checkout/reset/stash/clean on files you did not change."*
- **Claude (revisión fase 0):** OpenCode terminó la fase 0. ✅ 25/25 tests. ✅ Domain sin Flutter ni `dart:io`. ❌ `flutter analyze`: 8 warnings + 76 infos (la CI usa `--fatal-infos`). ❌ El estado de Riverpod usaba clases mutables en `Provider` (la UI no se redibuja). Se devolvieron las correcciones a OpenCode (misma sesión) junto con el pedido de commits separados. Estado: 🔧.
  - Desviaciones aceptadas: `ChannelKind` vive en `core/error/failures.dart` (lo usa `Failure`) y se re‑exporta desde domain. Se usa `unit` de fpdart. El archivo de providers importa `data/` porque es el punto de armado de dependencias (permitido por §6.6).
- **Luis:** decidió que las IAs hagan commits en inglés, uno por cada feat/fix, sin marca de agua (ver Convención de commits).
- **Claude:** creó la bitácora y la guía de OpenCode y NVIDIA en `Escritorio\ias`.
- **Claude → OpenCode:** fase 0 delegada en `feat/phase-0` con `nemotron-3-ultra`. En curso.
- **Claude:** resolvió el "Authorization failed" de OpenCode. La clave vieja seguía guardada en `opencode.db`; Luis la reemplazó con `opencode auth login nvidia`.
- **Claude:** primer intento con `kimi-k3.1-pro`: falló por la clave vencida. No se cambió nada en el repo.
- **Claude:** PLAN.md ampliado a especificación completa (§1–§15) + manifiesto firmado (§9.3.1).
- **Luis:** commit inicial `3dc6305` (proyecto Flutter + PLAN.md).

---

## Cómo actualizar esta bitácora (obligatorio para cada IA)

1. **Al empezar:** leer PLAN.md y esta bitácora. Marcar la fase como 🔄 y poner la rama y el responsable.
2. **Al terminar:**
   - Marcar los ítems hechos `[x]` en el checklist.
   - Agregar una entrada en **Registro** con la fecha, quién, qué se hizo, el resultado de `analyze`/`test` y las desviaciones del plan.
3. **Si algo bloquea:** marcar ⛔, explicar en Registro y, si necesita a una persona, agregarlo a **Pendientes de Luis**.
4. **No borrar entradas antiguas del Registro.** Solo agregar.
5. Las decisiones nuevas van a **Decisiones tomadas**. Si contradicen PLAN.md, actualizar también PLAN.md.
