# Máquina de estados

## Estados de la partida

```
enCurso ──(un jugador alcanza la meta, o cinco 1)──> terminada
```

No hay estado "sin empezar": la partida se crea ya en curso, con la lista de jugadores
y la config congelada. La config **no se puede cambiar con la partida empezada** — si se
cambia la meta a mitad de camino, la planilla deja de significar algo.

## Estados del jugador

```
sinAbrir ──(un turno con puntos >= apertura)──> abierto ──(alcanza la meta)──> ganador
```

- **sinAbrir**: su total es 0 y sigue en 0 hasta que haga una mano de `apertura` o más.
  Anotar 400 estando sin abrir no suma nada: el turno queda registrado con outcome
  `noAbrio` y el total sigue en 0.
- **abierto**: sus turnos suman normal.
- Si `apertura == 0`, todos arrancan abiertos.

## `applyTurn`

Entrada: el estado actual, el jugador del turno, los puntos tecleados, y si fue pifia.

Precedencia de los outcomes — **en este orden, el primero que aplica gana**:

| # | Condición | Outcome | Suma |
|---|---|---|---|
| 1 | El jugador marcó pifia | `pifia` | 0 |
| 2 | `cincoUnosGana` y se marcó cinco 1 | `victoria` | 0 (gana por regla, no por puntaje) |
| 3 | Jugador sin abrir y `puntos < apertura` | `noAbrio` | 0 |
| 4 | `cierreExacto` y `total + puntos > meta` | `sePaso` | 0 |
| 5 | `total + puntos >= meta` | `victoria` | puntos |
| 6 | resto | `anotado` | puntos |

La precedencia importa:

- **Una pifia sin abrir es `pifia`, no `noAbrio`.** Los dos suman 0, pero se leen distinto
  en la planilla y el jugador tiene que ver cuál de las dos cosas le pasó.
- **Cinco 1 gana aunque el jugador esté sin abrir.** Es la excepción de la regla.
- **Pasarse se evalúa antes que ganar**, o con cierre exacto activo nadie se pasaría nunca.
- Con `cierreExacto` apagado, la fila 4 no aplica y la 5 dispara con `>=`.

Un turno con outcome `noAbrio` **no abre al jugador**. Un turno `anotado` o `victoria` sí.

## Recálculo por reproducción

Cuando se edita un turno viejo de la planilla, **no se aplica un delta**. Se reproduce la
partida entera desde cero: totales en 0, todos sin abrir, y se pasa `applyTurn` sobre la
lista de turnos en orden.

Es la única forma correcta. Ejemplo: un jugador abrió con 800; si esa celda se corrige a
400, el jugador nunca abrió, y todos los turnos que anotó después tampoco valen. Un delta
no puede saber eso; una reproducción sí.

Lo mismo con la victoria: si se corrige el turno ganador hacia abajo, la partida vuelve a
estar en curso. Si una corrección hace que otro jugador llegue antes a la meta, la
reproducción se corta ahí y ese es el ganador.

## Cobertura de `_config/reglas.md`

| Fila de la tabla de puntajes | Estado |
|---|---|
| Cada 1 / cada 5 / tríos / cuatro / cinco iguales / escaleras | **No aplica al cálculo.** La app no evalúa tiradas: el jugador teclea el total. Estas filas viven en la pantalla Reglas como chuleta consultable. |
| Cinco 1 = victoria instantánea | **Sí aplica.** Es un botón en el pad de anotación, gobernado por `cincoUnosGana`. |
| Apertura 750 | Fila 3 de la precedencia. |
| Cierre exacto | Fila 4. |
| Meta | Fila 5. |
| Pifia | Fila 1. |
| Mesa limpia | **No aplica.** Es dinámica de tirada, no de anotación. Chuleta. |
