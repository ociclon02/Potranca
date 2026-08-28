# La Potranca — contador de puntos

Planilla en Android para **La Potranca** (también conocido como Diez Mil), el juego de
dados de mesa. Reemplaza la hoja de papel: nadie tira dados en el teléfono, se anota lo
que cada jugador plantó y la app lleva las cuentas.

<p align="center">
  <img src="stages/04-apk/output/capturas/1-partida.png" width="30%" alt="Partida en curso">
  <img src="stages/04-apk/output/capturas/4-planilla.png" width="30%" alt="Planilla editable">
  <img src="stages/04-apk/output/capturas/6-victoria.png" width="30%" alt="Pantalla de victoria">
</p>

## Qué hace

- Lleva la planilla de una partida de 2 o más jugadores hasta la meta pactada.
- Valida la **apertura**: no se anota nada hasta plantar una mano de 750 o más.
- Marca **pifia** y **mesa limpia** desde el pad de anotación.
- Exige **cierre exacto**: pasarse de la meta no gana.
- La planilla es **editable**. Alguien siempre cuenta mal: tocás una celda, la corregís
  y los totales se recalculan en cascada.
- Guarda la partida en curso, así que cerrar la app no pierde el puntaje.

Lo que **no** hace: no tira dados ni calcula el valor de una tirada. Es una planilla, no
un simulador.

Las reglas de puntaje completas y canónicas están en [`_config/reglas.md`](_config/reglas.md).

## Cómo se compila

Todo pasa por Flutter. El detalle del stack y de la firma está en
[`_config/tech.md`](_config/tech.md).

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
cd app
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Sale un APK universal (arm64-v8a · armeabi-v7a · x86_64) en
`app/build/app/outputs/flutter-apk/app-release.apk`, listo para instalar por sideload.

El bloque `release` se firma **a propósito con el debug keystore**: es lo que hace que el
APK se instale sin trámite de firma. No hay keystore en el repo ni hace falta uno.

El APK compilado no se versiona — pesa 48 MB y se regenera con el comando de arriba.

## Cómo está organizado

El workspace sigue la **Interpretable Context Methodology**: las carpetas *son* la
arquitectura. Cada stage tiene un contrato Inputs → Process → Outputs, lee solamente
hacia atrás, y su output es la superficie que se edita.

| Ruta | Qué es |
|---|---|
| [`CONTEXT.md`](CONTEXT.md) | Tabla de ruteo: qué tarea va a qué stage. |
| [`stages/01-reglas/`](stages/01-reglas/CONTEXT.md) | Las reglas de mesa traducidas a una máquina de estados. No escribe código. |
| [`stages/02-diseno/`](stages/02-diseno/CONTEXT.md) | Pantallas, flujos, el pad de anotación, el paño verde. |
| [`stages/03-app/`](stages/03-app/CONTEXT.md) | El código Flutter. Su output es `app/`, no `stages/03-app/output/`. |
| [`stages/04-apk/`](stages/04-apk/CONTEXT.md) | Compilar, firmar, verificar y entregar el APK. |
| [`_config/`](_config/) | Configuración estable: reglas del juego, stack, tokens de UI. |

`app/` vive en la raíz, fuera de `stages/`, aunque sea el output de `03-app`: un proyecto
Flutter necesita su propia carpeta con `pubspec.yaml` para que las herramientas lo
encuentren. La excepción está declarada en el contrato de esa stage.

## El código

```
app/lib/
├── logic/        Dart puro, sin Flutter: modelos, puntaje, máquina de la partida
├── storage/      persistencia en JSON (shared_preferences)
├── screens/      nueva partida · partida · planilla · reglas · victoria
├── widgets/      el pad de anotación
└── theme/        paño verde, tipografía
```

El motor de puntaje ([`app/lib/logic/`](app/lib/logic/)) es Dart puro y testeado: 17
tests en [`app/test/scoring_test.dart`](app/test/scoring_test.dart). Los widgets consumen
el motor y nunca reimplementan una regla.

Toda la UI está en español rioplatense: *plantar*, *pifia*, *mesa limpia*, *sin abrir*.
