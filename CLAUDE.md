# La Potranca — contador de puntos

Este workspace produce un **APK Android** que hace de planilla para *La Potranca*
(también llamado Diez Mil), el juego de dados que Octavio juega en la mesa con amigos.
La app reemplaza la hoja de papel: nadie tira dados en el teléfono, se anota lo que
cada jugador plantó y la app lleva las cuentas.

Está organizado con la **Interpretable Context Methodology** (`ICM.pdf`): las carpetas
son la arquitectura. Cada stage tiene un contrato Inputs → Process → Outputs, lee
solamente hacia atrás, y su output es la superficie que se edita.

## El juego, en dos párrafos

Se juega **siempre con 5 dados**. Cada jugador tira, aparta al menos un dado que sume,
y decide: **plantarse** (los puntos del turno van a la planilla) o **volver a tirar** con
los dados que quedan. Si una tirada no da ningún 1, ningún 5 ni combinación, es una
**pifia**: pierde todo lo acumulado en ese turno. Si los 5 dados apartados suman, es
**mesa limpia** y vuelve a tirar los 5.

Para empezar a anotar hay que **abrir** con una mano de 750 o más. Gana el primero que
llega a la meta pactada. Las reglas de puntaje completas y canónicas están en
[`_config/reglas.md`](_config/reglas.md) — no las repitas en otro lado.

## Dónde está cada cosa

| Ruta | Layer | Qué es |
|---|---|---|
| `CLAUDE.md` | 0 | Este archivo. Dónde estoy. |
| `CONTEXT.md` | 1 | Tabla de ruteo: qué tarea va a qué stage. |
| `stages/NN-*/CONTEXT.md` | 2 | El contrato de esa stage. |
| `_config/`, `stages/*/references/` | 3 | La receta: reglas, stack, tokens de UI. Estable. |
| `stages/*/output/`, `app/` | 4 | Los ingredientes: lo que cambia en cada corrida. |

`app/` vive en la raíz, fuera de `stages/`, aunque sea el output de `03-app`.
Es el mismo criterio que usó *Fitness Tracker*, y está declarado en el contrato de esa stage.

## Reglas que siempre valen

1. **Solo planilla.** La app nunca calcula el valor de una tirada. Se teclea el total del
   turno. Si aparece una idea de "dados virtuales" o "calculadora de combinaciones",
   está fuera de alcance.
2. **Las reglas del juego se leen de `_config/reglas.md`.** Fuente única. Si una regla
   cambia, cambia ahí y se propaga.
3. **El motor de puntaje no toca Flutter.** `app/lib/logic/` es Dart puro y testeado.
   Los widgets consumen el motor, nunca reimplementan una regla.
4. **Español rioplatense en toda la UI.** "Plantar", "pifia", "mesa limpia", "sin abrir".
   Nada de "bank", "bust", ni español neutro.
5. **La planilla es editable.** Alguien siempre cuenta mal. Tocar una celda la corrige y
   los totales se recalculan en cascada.
6. **El APK se firma con el debug keystore.** Es lo que lo hace instalable por sideload
   sin trámite de firma. Ver [`_config/tech.md`](_config/tech.md).
