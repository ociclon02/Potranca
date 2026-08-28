# Tokens visuales — paño verde de mesa

La app tiene que parecer la mesa donde se juega, no una app de productividad.

## Paleta

| Token | Hex | Uso |
|---|---|---|
| `pano` | `#0E3B2E` | Fondo. Verde profundo de paño. |
| `panoClaro` | `#14513D` | Superficies elevadas, tarjetas. |
| `panoBorde` | `#1C6B4F` | Bordes, separadores. |
| `marfil` | `#F3EAD8` | Texto principal, cara de los dados. |
| `marfilTenue` | `#A8B8AC` | Texto secundario, labels. |
| `dorado` | `#D9A741` | Líder, ganador, acentos, botón principal. |
| `rojo` | `#B4472F` | Pifia, destructivo. |

## Tipografía

- Familia: la del sistema (sin fuentes externas — no vale la pena el peso).
- **Los números siempre con `fontFeatures: [FontFeature.tabularFigures()]`.** Un total que
  baila al cambiar de 990 a 1.000 se ve mal en una planilla.
- Totales: grandes, peso 700. Labels: chicos, `marfilTenue`, con letter-spacing.
- Separador de miles: punto (1.000, 10.000). Formato rioplatense.

## Tono

Rioplatense, seco, sin signos de exclamación de más.

| En vez de | Va |
|---|---|
| Guardar puntos | **Plantar** |
| Turno fallido | **Pifia** |
| No calificó | **Sin abrir** |
| Nueva partida | **Nueva partida** |
| Jugar de nuevo | **Revancha** |

## Densidad

Se usa parado, alrededor de una mesa, a veces con una mano. Objetivos táctiles grandes:
el botón *Anotar* ocupa el ancho, el pad numérico tiene teclas de 64dp. Nada de menús
escondidos.
