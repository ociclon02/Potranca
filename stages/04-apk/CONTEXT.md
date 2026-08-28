# 04 — APK

Compilar, firmar, verificar y entregar el APK instalable.

## Inputs

| Archivo | Qué leer |
|---|---|
| `_config/tech.md` | Comandos, identidad de la app, bloque de firma. |
| `app/` | El proyecto a compilar. |

## Process

1. Configurar `android/app/build.gradle.kts`: `applicationId`, `versionName`, y el bloque
   `release` firmado con el debug keystore.
2. Poner el label **La Potranca** en `AndroidManifest.xml`.
3. Generar los íconos de launcher con Python + PIL: un dado marfil sobre paño verde en los
   `mipmap-*/ic_launcher.png`. **No bloqueante**: si falla, queda el ícono default de
   Flutter y se avisa.
4. `flutter build apk --release` — APK universal, sin split por ABI.
5. Copiar el APK a `output/` con el nombre versionado.
6. **Audit.** `aapt dump badging` tiene que reportar el applicationId y el label correctos,
   y el APK tiene que estar firmado. Si no, volver al paso 1.

## Checkpoint

Smoke test en el AVD `fitness_test`: una partida corta de punta a punta — abrir con una
mano corta (rechazada), abrir bien, una pifia, corregir una celda, alguien se pasa,
alguien gana clavado. Y matar la app con partida en curso para confirmar que vuelve.

## Outputs

| Archivo | Qué contiene |
|---|---|
| `output/potranca-v1.0.0.apk` | El APK instalable. |
| `output/notas-de-build.md` | Tamaño, SHA256, resultado del smoke test. |
