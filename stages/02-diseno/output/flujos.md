# Flujos

## Anotar un turno — el que se recorre 60 veces

```
Partida → [Anotar] → pad → teclear → [Plantar] → Partida (turno pasa solo)
```

Tres toques y un número. Nada más. El turno pasa al siguiente jugador automáticamente al
confirmar: nadie tiene que acordarse de tocar "siguiente".

Variantes que salen del mismo pad:
- **Pifia** → `[Anotar]` → `[Pifia]` → listo. Dos toques, sin teclear.
- **Cinco 1** → `[Anotar]` → `[Cinco 1]` → pantalla de victoria.

Si al confirmar el jugador llega a la meta, en vez de volver a Partida va a **Victoria**.

## Corregir

```
Partida → planilla → tocar la celda → pad → corregir → [Plantar] → planilla recalculada
```

Y el atajo para el error recién cometido: **deshacer** en la pantalla de partida borra el
último turno y devuelve el turno a quien lo tenía. Es el caso del 90% (se tecleó 500 en
vez de 550 hace dos segundos) y no debería obligar a ir a la planilla.

## Terminar

Victoria dispara sola desde `applyTurn`. Desde ahí, **Revancha** vuelve a Partida con los
mismos jugadores y reglas y la planilla en blanco.

## Reanudar

No hay flujo: al abrir la app, si hay una partida guardada se entra directo a ella. La
pantalla de Nueva partida solo aparece si no hay nada en curso, o si se pide explícitamente.
Se guarda en cada turno — si el teléfono se muere en mitad del asado, no se perdió nada.

## Cobertura de outcomes

| Outcome | Dónde lo ve el jugador |
|---|---|
| `anotado` | Preview del pad ("Total: 3.150") + celda normal en la planilla. |
| `pifia` | Botón rojo dedicado + celda roja en la planilla. |
| `noAbrio` | Preview ("No llega a la apertura — suma 0") + chip "sin abrir" en la tarjeta + celda tenue. |
| `sePaso` | Preview ("Te pasás por 400 — suma 0") + celda tachada. |
| `victoria` | Preview en dorado ("Ganás") + pantalla de Victoria. |

Los cinco tienen lugar. Audit de la stage 02 pasada.
