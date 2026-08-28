# Ruteo

Cuatro stages, en orden. Cada una lee las anteriores, ninguna lee las que siguen.

| Si la tarea es… | Andá a |
|---|---|
| Definir o corregir una regla del juego, la máquina de estados de un turno, qué pasa con una pifia o el cierre exacto | [`stages/01-reglas/`](stages/01-reglas/CONTEXT.md) |
| Diseñar pantallas, flujos, el pad de anotación, el paño verde | [`stages/02-diseno/`](stages/02-diseno/CONTEXT.md) |
| Escribir o cambiar código Dart/Flutter, tests, persistencia | [`stages/03-app/`](stages/03-app/CONTEXT.md) |
| Compilar, firmar, verificar o entregar el APK | [`stages/04-apk/`](stages/04-apk/CONTEXT.md) |

Las reglas del juego, el stack y los tokens visuales son **configuración**, no stage:
están en [`_config/`](_config/) y se leen desde donde haga falta.
