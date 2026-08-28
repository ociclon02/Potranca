# Stack y build

Todo esto ya está instalado en la máquina. No hay que instalar nada.

| Pieza | Versión / ruta |
|---|---|
| Flutter | 3.47.1 stable · `~/development/flutter/bin` — **no está en PATH**, hay que exportarlo |
| Dart | 3.13.1 |
| Android SDK | `~/Android/sdk` — platforms 35/36, build-tools 35/36, licencias aceptadas |
| JDK | `~/development/jdk-21.0.12.1+1` (ya apuntado desde `~/.config/flutter/settings`) |
| Gradle | 9.3.1 cacheado + AGP en caché |
| Firma | `~/.android/debug.keystore` |
| Emulador | AVD `fitness_test` (android-35) |

## Prefijo obligatorio de todo comando

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
```

## Identidad de la app

| Campo | Valor |
|---|---|
| applicationId | `com.octavio.potranca` |
| Label | La Potranca |
| versionName | 1.0.0 |
| minSdk / targetSdk | los defaults de Flutter |

## Firma release

El bloque `release` usa el **debug keystore**:

```kotlin
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("debug")
    }
}
```

Sin esto el APK release sale sin firmar y Android no lo instala por sideload.
Mismo camino que usó *Fitness Tracker* para su APK.

## Comandos

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
cd app
flutter analyze
flutter test
flutter build apk --release        # APK universal, sin split por ABI
```

APK universal a propósito: pesa un poco más pero anda en cualquier teléfono sin tener
que elegir arquitectura.

## Dependencias

- `shared_preferences` — persistencia de la partida en JSON. Ya está en el pub-cache.

Nada más. Sin gestor de estado externo: `setState` + una clase de estado alcanza para
una planilla.
