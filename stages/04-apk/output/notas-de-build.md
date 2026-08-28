# Notas de build — 2026-08-28

## El artefacto

| Campo | Valor |
|---|---|
| Archivo | `potranca-v1.0.0.apk` |
| Tamaño | 48M |
| SHA256 | `69473e76a445ac253bf8395468683506addaae55204be517e8b9e2897f0aa24c` |
| applicationId | `com.octavio.potranca` |
| Label | La Potranca |
| versionName / versionCode | 1.0.0 / 1 |
| ABIs | arm64-v8a · armeabi-v7a · x86_64 (APK universal) |
| Firma | debug keystore (`~/.android/debug.keystore`), verificada con `apksigner` |

APK universal a propósito: pesa más que un split por ABI, pero se instala en cualquier
teléfono sin tener que elegir arquitectura.

## Íconos

Generados con [`../references/icono.py`](../references/icono.py) (Python + PIL): un dado
marfil con cinco puntos sobre paño verde, el del centro dorado. Escribe los cinco
`mipmap-*/ic_launcher.png`. No es parte del build de Gradle: se corre a mano si el ícono
cambia.

## Verificación

| Chequeo | Resultado |
|---|---|
| `flutter analyze` | sin issues |
| `flutter test` | 17 tests, todos en verde |
| `aapt2 dump badging` | applicationId y label correctos |
| `apksigner verify` | firmado, `CN=Android Debug` |

## Smoke test — AVD `fitness_test` (android-35)

Partida completa de 3 jugadores (Octa, Colo, Tincho), meta 5.000, apertura 750, cierre
exacto y cinco 1 activos:

| Paso | Resultado |
|---|---|
| Octa intenta abrir con 500 | preview en rojo *"No llega a la apertura de 750 — suma 0"*, total sigue en 0, chip **sin abrir** |
| Colo abre con 800 | anota, pierde el chip, pasa a líder en dorado |
| Tincho pifia | celda **pifia** en rojo, total 0 |
| Corregir la celda de Octa (500 → 900) | Octa abre con 900 y los totales se recalculan en cascada |
| Colo intenta 5.000 estando en 800 | preview *"Se pasa por 800 — suma 0"*, el turno se invalida |
| Octa clava 1.100 sobre 3.900 | preview en dorado, pantalla de **Victoria** con 5.000 justos |
| Revancha | mismos jugadores y reglas, planilla en blanco |
| Matar la app y reabrirla | vuelve a la misma partida, misma vuelta, mismos totales |

Dos bugs visuales encontrados y corregidos en el camino:

1. Los chips no seleccionados salían en negro (el default del tema oscuro de Material) en
   vez del paño. Se agregó `chipTheme` a `potrancaTheme()`.
2. En la planilla, la tabla no ocupaba el ancho con pocos jugadores y la fila de totales
   quedaba debajo de la barra de gestos. Las columnas ahora se estiran hasta llenar la
   pantalla y la fila de totales respeta el inset de abajo.

## Para instalar en el teléfono

Pasar el APK y abrirlo. Android va a pedir permiso para instalar de origen desconocido una
sola vez. No hace falta desinstalar nada previo: el applicationId es nuevo.
