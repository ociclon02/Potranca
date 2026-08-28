# Decisiones de arranque — 2026-08-28

El template de ICM pide un cuestionario de 50+ preguntas en tandas de 15. Octavio dijo
"tampoco te mates", así que se hicieron **4 preguntas** que eran las que realmente
bifurcaban el trabajo. El resto se resolvió con los defaults del pedido original.

| Pregunta | Respuesta |
|---|---|
| ¿Alcance de la app? | **Solo planilla.** Se teclea el puntaje del turno. Sin calculadora de tirada ni dados virtuales. |
| ¿Las reglas se fijan o se eligen? | **Configurables al crear la partida**: meta, apertura, cierre exacto, cinco 1. |
| ¿Cuánta ceremonia ICM? | **Workspace adaptado**, sin el cuestionario largo. |
| ¿Estética? | **Paño verde de mesa** — verde profundo, dados marfil, acento dorado. |

## Corrección posterior

Octavio corrigió sobre la marcha: *"la escalera es 500, pero 1500 si es servida"*.
No es un ajuste elegible entre 500 y 1.500 como decía el pedido original: es una regla
fija con dos casos. Se sacó del panel de configuración (que bajó de cinco ajustes a
cuatro) y quedó en la tabla de puntajes de `_config/reglas.md` y en la pantalla Reglas.

## Del pedido original, sin preguntar

- 5 dados siempre.
- Apertura 750 por default.
- Meta elegible por el jugador.
- Español rioplatense.

## Supuesto abierto

"Servida" se glosó como *la escalera sale en la primera tirada del turno, con los 5 dados
juntos*. Es una lectura, no una confirmación. Como la app no calcula tiradas, si la mesa
lo entiende distinto se corrige el texto de `_config/reglas.md` y no se toca código.
