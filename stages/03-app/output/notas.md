# Notas de implementación

Lo que no se lee del código.

## Por qué no hay gestor de estado

`setState` en un solo widget raíz (`_Raiz` en `lib/main.dart`) y listo. La partida entera
es un objeto inmutable; cada acción devuelve una partida nueva y el árbol se reconstruye.
Meter Provider o Riverpod para una planilla sería más ceremonia que problema resuelto.

## Por qué el estado deriva y no se guarda

`Game` guarda **solo las entradas**: config, jugadores, y la lista de turnos tal como se
tecleó. Los totales, quién abrió y quién ganó **no se guardan** — salen de `standing`, que
reproduce la partida entera cada vez.

Es lo que hace que corregir una celda funcione sin código extra: `Game.editar` cambia una
entrada y todo lo demás se recalcula solo. Si los totales fueran estado guardado, cada
corrección tendría que deshacer y rehacer efectos a mano, y el estado "abierto" se
desincronizaría a la primera.

`standing` se recalcula en cada `build`. Con 3-6 jugadores y unas decenas de turnos es un
recorrido de una lista corta: no vale la pena cachearlo.

## Por qué la pantalla sale del estado y no del Navigator

`_Raiz` elige entre Nueva partida / Partida / Victoria mirando el estado, no empujando
rutas. Así la victoria aparece sola cuando `standing.ganador` deja de ser null, y
desaparece sola si se corrige el turno ganador hacia abajo desde la planilla. Con rutas
apiladas habría que acordarse de sacarlas.

Planilla y Reglas sí son rutas: son consultas, no estados de la partida.

## Por qué el pad tiene teclado propio

El teclado del sistema tiene teclas chicas, tapa media pantalla y ofrece caracteres que acá
no van. El pad propio tiene teclas de 64dp, un `00` (todos los puntajes terminan en 0 o 00)
y deja lugar al preview en vivo, que es lo que evita la discusión en la mesa.

## Por qué la config se congela

`GameConfig` se elige al crear la partida y no se puede cambiar después. Cambiar la meta a
mitad de camino haría que la planilla ya anotada signifique otra cosa.

## Turnos huérfanos

Si al corregir la planilla alguien gana antes, los turnos posteriores quedan con
`aplicados = false` y se dibujan al 35% de opacidad. No se borran: son lo que efectivamente
pasó en la mesa, aunque ya no cuenten.
