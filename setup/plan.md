# La Potranca — contador de puntos (APK Android)

## Context

Octavio juega a *La Potranca* (Diez Mil) con 5 dados y quiere dejar de llevar la cuenta en papel.
Pide un APK Android que sea **solo el contador**: una planilla digital donde se anota lo que
cada jugador planta por turno, con meta configurable y apertura de 750.

El proyecto arranca vacío salvo `ICM.pdf`. El pedido de "usá ICM.pdf para crear este proyecto"
significa montar el workspace con la **Interpretable Context Methodology** — la misma estructura
que ya usa `~/Desktop/Projects/Project_Template` (CLAUDE.md / CONTEXT.md / `stages/NN-*/` con
contratos Inputs–Process–Outputs) y que `~/Desktop/Projects/Fitness Tracker` ya aplicó a un
entregable Flutter. Este proyecto sigue ese precedente.

Resultado esperado: un APK instalable por sideload, y un workspace ICM legible que explique
por qué la app quedó como quedó.

### Decisiones tomadas (2026-08-28)

| Tema | Decisión |
|---|---|
| Alcance | **Solo planilla.** Se teclea el puntaje del turno. Sin calculadora de tirada, sin dados virtuales. |
| Reglas | **Configurables al crear la partida** (meta, apertura, cierre exacto, cinco 1). |
| Escalera | **No es configurable**: vale 500, y 1.500 si es **servida**. Regla fija. |
| ICM | **Workspace adaptado**, sin el cuestionario de 50+ preguntas del template ("no te mates"). |
| Estética | **Paño verde de mesa** — verde profundo, dados marfil, acento dorado. |

### Supuesto a confirmar durante la ejecución

Al ser *solo planilla*, la app nunca calcula el valor de una tirada, así que la escalera no
entra en ningún cálculo: vive únicamente en la pantalla **Reglas** (la chuleta consultable en
mitad de la partida), como dos líneas de la tabla de puntajes.

La chuleta va a decir *"servida = te sale en la primera tirada del turno, los 5 dados juntos"*.
Esa glosa es mi lectura de "servida"; si en tu mesa una escalera después de mesa limpia también
cuenta como servida, es cambiar una línea de texto en `_config/reglas.md`.

---

## Entorno (ya verificado, no hay que instalar nada)

| Pieza | Estado |
|---|---|
| Flutter | 3.47.1 stable · Dart 3.13.1 · `~/development/flutter/bin` (no está en PATH: exportarlo) |
| Android SDK | `~/Android/sdk` — platforms 35/36, build-tools 35/36, licencias aceptadas |
| JDK | `~/development/jdk-21.0.12.1+1` (ya configurado en `~/.config/flutter/settings`) |
| Gradle | 9.3.1 cacheado en `~/.gradle/wrapper/dists` + AGP 8.x/9.1.0 en caché |
| pub-cache | `shared_preferences 2.5.5` y `path_provider` ya descargados |
| Firma | `~/.android/debug.keystore` — mismo camino que usó Fitness Tracker para su APK release |
| Emulador | AVD `fitness_test` (android-35) disponible para smoke test |
| Íconos | PIL 12.2.0 en `python3` (miniconda) para generar los mipmaps |

---

## Estructura a crear

```
Potranca/
├── CLAUDE.md                    Layer 0 — qué es este workspace, el juego, reglas invariantes
├── CONTEXT.md                   Layer 1 — tabla de ruteo tarea → stage
├── ICM.pdf                      (ya está)
├── _config/
│   ├── reglas.md                Fuente canónica de las reglas de La Potranca
│   ├── tech.md                  Stack, versiones, rutas, comandos de build
│   └── ui.md                    Tokens del paño verde, tipografía, tono rioplatense
├── setup/
│   ├── plan.md                  Este plan
│   ├── answers.md               Las 4 decisiones + el supuesto de la escalera
│   └── workspace-adapted.md     Registro de la adaptación
├── stages/
│   ├── 01-reglas/               → output/maquina-de-estados.md
│   ├── 02-diseno/               → output/flujos.md, output/pantallas.md
│   ├── 03-app/                  → app/ (declarado en el contrato)
│   └── 04-apk/                  → output/potranca-v1.0.0.apk + notas-de-build.md
└── app/                         Proyecto Flutter (precedente: Fitness Tracker/app)
```

Cada `stages/NN-*/` lleva `CONTEXT.md` + `references/` + `output/`, con contratos **específicos
de este proyecto** — el template avisa que el lenguaje genérico es un failure state.

Excepción declarada: el output de `03-app` es el árbol `app/`, no `stages/03-app/output/`.
Es el mismo criterio con el que Fitness Tracker sacó `hub/` y `app/` fuera de las stages.
Se documenta explícitamente en el contrato de la stage para no romper la trazabilidad.

---

## La app

### Modelo de reglas (`app/lib/logic/`)

Motor puro, sin Flutter adentro, testeable de a un caso:

- `GameConfig` — `meta` (5.000 / 10.000 / libre), `apertura` (750 por defecto, 0 = desactivada),
  `cierreExacto` (bool), `cincoUnosGana` (bool). Cuatro ajustes, los cuatro funcionales.
- `Player` — nombre, total, `abierto` (bool).
- `TurnEntry` — jugador, puntos anotados, `TurnOutcome`, timestamp.
- `TurnOutcome` — `anotado` · `pifia` · `noAbrio` (< apertura y todavía sin abrir → suma 0)
  · `sePaso` (cierre exacto activo y total + puntos > meta → suma 0) · `victoria`.

`applyTurn(state, points) → TurnResult` resuelve el outcome y devuelve el estado nuevo.
Nada de esto vive en un widget.

### Pantallas (`app/lib/screens/`)

1. **Nueva partida** — jugadores (agregar, renombrar, reordenar por drag, recordar los últimos
   usados) + panel de reglas con los cuatro ajustes.
2. **Partida** (principal) — tarjetas por jugador con total, barra de progreso hacia la meta,
   chip "sin abrir", y la tarjeta del turno activo destacada. Botón grande **Anotar**.
3. **Pad de anotación** (bottom sheet) — teclado numérico propio (dígitos + `00` + borrar), no
   el teclado del sistema: objetivos más grandes y no tapa la mesa. Botones **Plantar** y
   **Pifia**. Muestra en vivo el resultado del turno antes de confirmar ("te pasás por 150",
   "no llegás a la apertura").
4. **Planilla** — la hoja de papel: filas de turno, columnas por jugador. **Tocar una celda la
   edita** (alguien siempre cuenta mal) y recalcula los totales en cascada. Deshacer el último
   turno desde la pantalla de partida.
5. **Reglas** — chuleta de combinaciones: cada 1 = 100, cada 5 = 50, tres 1 = 1.000, tres N =
   N×100, cuatro/cinco iguales duplicando por dado extra, **escalera 500 · servida 1.500**,
   más los recordatorios de pifia y mesa limpia.
6. **Victoria** — podio, planilla final, botón **Revancha** (mismos jugadores y reglas).

### Persistencia (`app/lib/storage/`)

`shared_preferences` con la partida serializada a JSON. Se guarda en cada turno: si se cierra la
app en mitad del asado, al abrirla vuelve donde estaba. Guarda también los últimos nombres usados.

### Tema (`app/lib/theme/`)

Un `ThemeData` central con los tokens de `_config/ui.md`: paño verde profundo de fondo, superficies
en verde más claro, marfil para texto y dados, dorado para el líder/ganador. Números grandes con
tabular figures (que no bailen al cambiar). Todo en español rioplatense — "plantar", "pifia",
"mesa limpia", "sin abrir".

### Tests (`app/test/scoring_test.dart`)

Sobre el motor puro, no sobre la UI. Casos que importan:
apertura no alcanzada · apertura justa (750) · cierre exacto pasándose por poco · cierre exacto
clavado · pifia sin abrir · victoria por meta · cinco 1 con la regla prendida y apagada ·
edición retroactiva de una celda y recálculo de totales.

---

## Build del APK

1. `flutter create` en `app/` con org `com.octavio`, nombre `potranca`.
2. `applicationId = com.octavio.potranca`, label **La Potranca**, `versionName 1.0.0`.
3. Íconos: script Python + PIL que dibuja un dado marfil sobre paño verde y escribe los
   `mipmap-*/ic_launcher.png`. Si algo falla ahí, queda el ícono default de Flutter y se avisa —
   no bloquea el APK.
4. `release` firmado con el debug keystore (`signingConfig = signingConfigs.getByName("debug")`),
   igual que Fitness Tracker. Es lo que hace que el APK se pueda instalar por sideload sin
   trámite de firma.
5. `flutter build apk --release` (APK universal, no split por ABI — así anda en cualquier
   teléfono sin elegir arquitectura).
6. Copiar a `stages/04-apk/output/potranca-v1.0.0.apk` y anotar tamaño y SHA en
   `notas-de-build.md`.

---

## Verificación

1. `flutter analyze` sin issues.
2. `flutter test` — el motor de reglas en verde, con los casos de arriba.
3. Levantar el AVD `fitness_test`, `flutter install --release`, y jugar una partida corta de
   punta a punta: crear partida de 3 jugadores con meta 5.000 y cierre exacto prendido →
   uno intenta abrir con 500 (rechazado) → abre con 800 → pifia → editar una celda mal cargada →
   alguien se pasa de la meta → alguien gana clavado. Screenshot de la pantalla de partida y
   de la planilla.
4. Confirmar que el APK existe, pesa lo razonable, y que `aapt dump badging` reporta el
   applicationId y el label correctos.
5. Matar la app con partida en curso y reabrirla: tiene que volver al mismo estado.

Entrega final: ruta del APK + las screenshots, para que lo pase al teléfono.
