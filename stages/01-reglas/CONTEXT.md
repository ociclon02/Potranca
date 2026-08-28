# 01 — Reglas

Traducir las reglas de mesa de La Potranca a una máquina de estados que se pueda
programar sin ambigüedad. Esta stage no escribe código: escribe la especificación
que `03-app` implementa.

## Inputs

| Archivo | Qué leer |
|---|---|
| `_config/reglas.md` | Todo. Es la fuente canónica. |
| `setup/answers.md` | La sección "Supuesto abierto" y la corrección de la escalera. |

## Process

1. Listar los estados de una partida: sin empezar → en curso → terminada.
2. Listar los estados de un jugador: sin abrir → abierto → ganador.
3. Definir `applyTurn(estado, puntos, esPifia) → resultado`: la única función que decide
   qué le pasa al total de un jugador cuando termina su turno.
4. Enumerar los `TurnOutcome` y la condición exacta de cada uno, en orden de precedencia
   (importa: una pifia sin abrir es `pifia`, no `noAbrio`).
5. Definir qué pasa al **editar un turno viejo**: los totales se recalculan desde cero
   reproduciendo la partida turno por turno, no aplicando un delta. Es la única forma de
   que el estado "abierto" y la victoria queden bien.
6. **Audit.** Recorrer la tabla de `_config/reglas.md` fila por fila y confirmar que cada
   una está cubierta o explícitamente marcada como "no aplica" (la app no calcula tiradas,
   así que la tabla de puntajes es consulta, no cálculo). Si falta una, volver al paso 1.

## Outputs

| Archivo | Qué contiene |
|---|---|
| `output/maquina-de-estados.md` | Estados, transiciones, precedencia de outcomes, y la regla de recálculo por reproducción. |
