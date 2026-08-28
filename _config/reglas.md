# Reglas de La Potranca — fuente canónica

Si una regla se contradice en otro archivo, gana esta. Cambiala acá y se propaga.

## Constantes

- **5 dados**, siempre.
- **Apertura: 750** puntos en una sola mano para empezar a anotar. Configurable por partida
  (0 la desactiva), pero 750 es el default de la mesa de Octavio.
- **Meta**: la elige el jugador al crear la partida. Presets 5.000 y 10.000, o libre.

## Tabla de puntajes

| Combinación | Puntaje |
|---|---|
| Cada 1 individual | 100 |
| Cada 5 individual | 50 |
| Tres 1 | 1.000 |
| Tres 2 / 3 / 4 / 5 / 6 | número del dado × 100 (tres 4 = 400) |
| Cuatro iguales | el trío × 2 |
| Cinco iguales | el trío × 4 |
| Cinco 1 | victoria instantánea (si la regla está activa) |
| Escalera 1-2-3-4-5 o 2-3-4-5-6 | **500** |
| Escalera **servida** | **1.500** |

Los 2, 3, 4 y 6 no suman nada sueltos: solo en trío o escalera.
Las combinaciones valen dentro de **una misma tirada**.

**Servida** = la escalera sale en la primera tirada del turno, con los 5 dados juntos.

> Nota: esta glosa de "servida" es una lectura. Si en la mesa una escalera después de
> mesa limpia también cuenta como servida, se corrige esta línea y listo — la app no
> calcula tiradas, así que el cambio es de texto, no de código.

## Dinámica del turno

1. **Tirar y apartar.** Tirás los 5 dados. Para seguir tenés que apartar al menos un dado
   o combinación que sume.
2. **Decidir.** *Plantarse* (los puntos del turno van a la planilla, pasa el turno) o
   *volver a tirar* solo con los dados que quedan.
3. **Pifia.** Si una tirada no da ningún 1, ningún 5 ni combinación válida, perdés todo lo
   acumulado en ese turno y se termina tu ronda.
4. **Mesa limpia (dados vivos).** Si los 5 dados apartados suman, volvés a tirar los 5 y
   seguís acumulando sobre lo que ya tenías.

## Reglas de mesa configurables

| Regla | Default | Qué hace |
|---|---|---|
| `apertura` | 750 | Mano mínima para anotar por primera vez. Debajo de eso, el turno suma 0 y el jugador sigue sin abrir. |
| `cierreExacto` | activo | Hay que llegar a la meta **justo**. Si el total + los puntos del turno se pasan, el turno se invalida (suma 0). |
| `cincoUnosGana` | activo | Cinco 1 en una tirada es victoria instantánea, sin importar el puntaje. |
| `meta` | 10.000 | Puntaje objetivo. |

La **escalera no es configurable**: 500, y 1.500 si es servida. Regla fija.

## Resultados posibles de un turno (`TurnOutcome`)

| Outcome | Cuándo | Efecto en el total |
|---|---|---|
| `anotado` | Turno normal, se plantó | suma los puntos |
| `pifia` | Tirada nula | suma 0 |
| `noAbrio` | Sin abrir todavía y la mano quedó por debajo de la apertura | suma 0, sigue sin abrir |
| `sePaso` | Cierre exacto activo y total + puntos > meta | suma 0 |
| `victoria` | Total + puntos == meta (o ≥ meta sin cierre exacto), o cinco 1 con la regla activa | suma los puntos, termina la partida |
