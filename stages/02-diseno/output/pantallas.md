# Pantallas

Seis. Cada una contesta una pregunta.

## 1. Nueva partida — *"¿Con quién y hasta cuánto?"*

Jugadores arriba (agregar, renombrar, borrar, reordenar arrastrando), reglas abajo.
Recuerda los últimos nombres usados: la misma barra juega siempre, no tiene sentido
teclear cuatro nombres cada vez.

Panel de reglas, cuatro ajustes:
- **Meta** — chips 5.000 / 10.000 / Otra (abre un campo).
- **Apertura** — chips 750 / 500 / Sin apertura.
- **Cierre exacto** — switch.
- **Cinco 1 gana** — switch.

La escalera **no está acá**: no es configurable. Vive en la pantalla Reglas.

## 2. Partida — *"¿Cómo venimos?"*

La pantalla donde vive la app. Una tarjeta por jugador, ordenadas como se sientan (no por
puntaje: hay que encontrarse rápido).

Cada tarjeta: nombre, total grande con tabular figures, barra fina de progreso hacia la
meta, y el estado — chip **sin abrir** en marfil tenue, o borde dorado si es el líder.
La tarjeta del turno activo se despega: fondo `panoClaro`, borde dorado, y arriba el
nombre en grande con "es tu turno".

Abajo, fijo, el botón **Anotar** a lo ancho, dorado. Al lado, deshacer el último turno.
En la barra superior: planilla y reglas.

## 3. Pad de anotación — *"¿Cuánto hiciste?"*

Bottom sheet, no pantalla completa: se sigue viendo la mesa detrás.

Teclado numérico propio, teclas de 64dp, dígitos + `00` + borrar. El teclado del sistema
no sirve acá: teclas chicas, tapa media pantalla, y ofrece caracteres que no van.

Arriba del pad, el **preview en vivo** — cambia mientras se teclea:
- `950` → "Total: 3.150"
- `400` estando sin abrir → "No llega a la apertura — suma 0"
- `1.200` con cierre exacto y faltando 800 → "Te pasás por 400 — suma 0"
- `800` faltando 800 → "**Ganás**" en dorado

Tres botones: **Plantar** (dorado, confirma), **Pifia** (rojo, anota 0 sin teclear nada),
y **Cinco 1** (solo si la regla está activa, dorado, victoria directa).

El preview es el corazón de la pantalla: el jugador ve la consecuencia antes de confirmar,
así no hay sorpresas ni discusiones.

## 4. Planilla — *"¿Quién anotó qué?"*

La hoja de papel. Columnas por jugador, filas por vuelta. Scroll horizontal si hay muchos
jugadores, con la columna de vuelta fija.

Cada celda: los puntos, y debajo chico el total acumulado hasta ahí. Las celdas de outcome
raro se marcan — pifia en rojo, sin abrir en tenue, se pasó tachado.

**Tocar una celda la edita.** Abre el mismo pad, corrige, y los totales se recalculan en
cascada por reproducción. Fila de totales fija al pie.

## 5. Reglas — *"¿Cuánto valían tres 4?"*

Chuleta consultable en mitad de la partida, sin salir de la mesa. La tabla de puntajes
completa de `_config/reglas.md`, con **escalera 500 · servida 1.500** y la glosa de qué
es servida, más los recordatorios de pifia y mesa limpia, y abajo las reglas de mesa
elegidas para *esta* partida.

## 6. Victoria — *"¿Quién ganó?"*

Podio con el ganador en dorado, el resto abajo con sus totales. Planilla final a un toque.
Dos botones: **Revancha** (mismos jugadores, mismas reglas, planilla en blanco) y
**Nueva partida**.
