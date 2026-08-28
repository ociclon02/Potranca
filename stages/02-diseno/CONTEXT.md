# 02 — Diseño

Decidir las pantallas y los flujos antes de escribir widgets. El criterio es la mesa:
se usa parado, con ruido, a veces con una mano y un vaso en la otra.

## Inputs

| Archivo | Qué leer |
|---|---|
| `stages/01-reglas/output/maquina-de-estados.md` | Los outcomes, para saber qué tiene que poder mostrar la UI. |
| `_config/ui.md` | Paleta, tipografía, tono. |
| `_config/reglas.md` | Solo la tabla de puntajes, para la pantalla Reglas. |

## Process

1. Inventariar las pantallas y qué pregunta contesta cada una.
2. Diseñar el **flujo de anotar un turno** — el camino que se recorre 60 veces por partida.
   Tiene que ser: un toque para abrir, teclear, un toque para confirmar.
3. Definir el pad numérico propio (no el teclado del sistema) y su feedback en vivo:
   antes de confirmar, el jugador tiene que ver si se pasa, si no llega a la apertura, o
   si gana.
4. Definir la planilla y su edición: tocar una celda la corrige.
5. **Audit.** Por cada `TurnOutcome` de la stage 01, confirmar que hay un lugar en la UI
   donde el jugador lo ve y lo entiende sin explicación. Si falta uno, volver al paso 1.

## Outputs

| Archivo | Qué contiene |
|---|---|
| `output/flujos.md` | El flujo de anotar, el de corregir, el de terminar la partida. |
| `output/pantallas.md` | Inventario de pantallas con su contenido y jerarquía visual. |
