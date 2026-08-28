# Registro de adaptación

Punto de partida: carpeta vacía con `ICM.pdf`. Referencias usadas:
`~/Desktop/Projects/Project_Template` (template ICM genérico) y
`~/Desktop/Projects/Fitness Tracker` (workspace ICM ya adaptado a un entregable Flutter).

## Qué se cambió respecto del template

| Template | Acá | Por qué |
|---|---|---|
| 3 stages genéricas (`01-planning`, `02-execution`, `03-delivery`) | 4 stages nombradas por su trabajo: `01-reglas`, `02-diseno`, `03-app`, `04-apk` | El template avisa que el lenguaje genérico es un failure state. Estas cuatro son los cuatro trabajos reales. |
| Cuestionario de 50+ preguntas | 4 preguntas | Pedido explícito de Octavio. Registrado en `answers.md`. |
| `skills/` | no existe | No hay procedimiento repetible que valga empaquetar. |
| output de cada stage en `stages/NN/output/` | `03-app` produce `app/` en la raíz | Precedente de Fitness Tracker, que sacó `hub/` y `app/` fuera de las stages. Declarado en el contrato de `03-app`. |

## Numeración

Dos dígitos con huecos (01, 02, 03, 04) para poder meter una stage intermedia sin
renumerar todo.

## Layers

- **0** `CLAUDE.md` — qué es esto y las reglas invariantes.
- **1** `CONTEXT.md` — ruteo.
- **2** `stages/NN-*/CONTEXT.md` — contratos.
- **3** `_config/` + `stages/*/references/` — la receta, estable entre corridas.
- **4** `stages/*/output/` + `app/` — los ingredientes, cambian en cada corrida.
