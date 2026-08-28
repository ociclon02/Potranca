# 03 — App

Escribir la app Flutter.

## Excepción de output declarada

El output de esta stage es el árbol **`app/` en la raíz del proyecto**, no
`stages/03-app/output/`. Un proyecto Flutter tiene que estar en su propia carpeta con su
`pubspec.yaml` para que las herramientas lo encuentren, y meterlo bajo `stages/` lo
esconde. Es el mismo criterio con el que *Fitness Tracker* sacó `hub/` y `app/` fuera de
las stages. `output/` acá guarda solo las notas de implementación.

## Inputs

| Archivo | Qué leer |
|---|---|
| `stages/01-reglas/output/maquina-de-estados.md` | La especificación a implementar en `lib/logic/`. |
| `stages/02-diseno/output/pantallas.md` | Qué pantallas construir. |
| `stages/02-diseno/output/flujos.md` | Cómo se navegan. |
| `_config/ui.md` | Los tokens del tema. |
| `_config/tech.md` | Stack, dependencias, identidad de la app. |

## Process

1. `lib/logic/` primero: Dart puro, sin un solo import de Flutter. `GameConfig`, `Player`,
   `TurnEntry`, `TurnOutcome`, `GameState`, `applyTurn`.
2. `test/scoring_test.dart` sobre ese motor. Los casos están en el plan: apertura justa,
   cierre exacto clavado y pasado, pifia sin abrir, victoria, cinco 1 con la regla
   prendida y apagada, edición retroactiva.
3. `lib/theme/` con los tokens de `_config/ui.md`.
4. `lib/storage/` — serialización a JSON sobre `shared_preferences`, guardando en cada turno.
5. `lib/screens/` — las pantallas, consumiendo el motor. **Ninguna regla se reimplementa
   en un widget.**
6. **Audit.** `flutter analyze` sin issues y `flutter test` en verde. Si algo falla, se
   arregla y se vuelve a correr desde el paso 1 de la audit.

## Outputs

| Archivo | Qué contiene |
|---|---|
| `app/` (raíz) | El proyecto Flutter completo. |
| `output/notas.md` | Decisiones de implementación que no se leen del código. |
