---
name: estudio-offline
description: Preparar un paquete de estudio para trabajar sin conexión (viaje en tren, avión, zonas sin cobertura) dentro del flujo de estudio-asentar, y reconciliarlo al volver la conexión. Usar cuando el usuario diga que va a estar sin conexión o con conexión intermitente, pida dejar ejercicios con soluciones para estudiar fuera de línea o «modo offline/tren», o cuando al abrir una sesión de estudio haya una carpeta `offline/` con trabajo sin revisar.
---

# Estudio sin conexión

Complemento de `estudio-asentar` (léela antes: principios, importancia, bucle por bloque y formato del progreso siguen valiendo). Tiene dos momentos: **preparar** antes de quedarse sin conexión y **reconciliar** al volver. Sin ti, él estudia con el paquete y con `tutor-local` (modelo local que solo contesta dudas); la corrección y los veredictos siguen siendo tuyos, al volver.

## Preparar

### 1. Preguntas (siempre, juntas en un `AskUserQuestion`)

Antes, lee `estudio-progreso.md`, `estudio-asignatura.md` y `estudio-plan estado <proyecto>` para proponer opciones concretas, no genéricas:

- **Bloques**: multiselección con los siguientes bloques pendientes del plan (nombre y horas), más «repaso de flojos y vueltas pendientes» si hay.
- **Tiempo máximo sin conexión**: por ejemplo 2 h, 4 h, 1 día, varios días.
- **De ese tiempo, cuánto estudiará** (horas reales), si no es evidente.
- **Modelo local**: si quiere usar `tutor-local` para dudas (gasta batería) o solo el paquete.

Con las respuestas, calcula la carga: horas de los bloques elegidos más práctica y repaso, hasta cubrir las horas de estudio con un margen de un 20 % (mejor que sobre a que falte). Si los bloques elegidos no llenan ese tiempo, propón añadir el siguiente; si lo superan, dilo y que elija. Enséñale el reparto en 3-4 líneas antes de generar.

### 2. Generar `offline/` en la carpeta del tema

Lee del PDF todo lo que entra, igual que en la Fase 0 (paso 6), y genera, en Typst si sus apuntes son `.typ` (si no, Markdown):

- `offline/guia.typ`: la sesión entera en orden, bloque a bloque, para seguirla sin ti:
  1. Lectura por apartados (número y nombre de inicio y fin, fichero y páginas).
  2. Paso activo según el tipo, con las instrucciones de `estudio-asentar` copiadas en corto: en conceptual, la ronda de memoria (PDF cerrado, 3 min como mucho, las preguntas guía del bloque) y la ronda de estructura en `apuntes.typ`; en procedimental, las dos líneas de memoria.
  3. **Autocomprobación** del esquema: tras la ronda de estructura, abre `offline/claves/b<N>.typ` y anota en `log.md` qué ideas clave le faltaron en cada ronda.
  4. Ejercicios: enunciados completos, en el estilo y la notación del PDF, en la cantidad que marque su importancia (en importancia 1, solo las ideas clave de memoria, sin ejercicios). Uno de «elige el método» si hay dos o más métodos vistos.
  5. Si hay vueltas pendientes o flojos: preguntas de repaso nuevas (no repetidas del Registro), al principio de la sesión.
  6. Al final de cada bloque: «Apunta en `log.md`: hora, qué hiciste, qué no entendiste».
- `offline/claves/b<N>.typ`: tus ideas clave del bloque con página (las del paso 4 del bucle).
- `offline/pistas/b<N>-ej<M>.typ`: la escalera de pistas del ejercicio en secciones numeradas (pregunta guía, pista del método, siguiente paso), para abrir de una en una tras un intento real.
- `offline/soluciones/b<N>-ej<M>.typ`: solución resuelta y comentada: el porqué de cada paso, el error típico y cómo detectarlo, y con qué página repasar. Una por ejercicio, para que abrir una no destape las demás. Calcula o ejecuta tú (R, Python) cada resultado antes de escribirlo.
- `offline/repaso.typ` (si hay repaso): las preguntas sin respuesta; las respuestas modelo en `offline/soluciones/repaso.typ`.
- `offline/contexto/b<N>.txt`: el texto de las páginas del bloque para `tutor-local`, una marca `=== p. X ===` (página impresa) antes de cada página: `pdftotext -layout -f I -l F` página a página. Si una fórmula sale mal en el texto, añádela en Typst o en palabras tras la marca de su página.
- `offline/log.md`: plantilla vacía con estas secciones por bloque: hora de inicio y fin, ronda de memoria hecha (sí/no), ideas que faltaron según `claves/`, por cada ejercicio «intento: `intentos/b<N>-ej<M>.typ` · pistas abiertas: 0-3 · miré la solución antes de terminar: sí/no · ¿bien según la solución?», y dudas abiertas.
- `offline/intentos/`: vacía; ahí van sus intentos de ejercicios (uno por fichero).

Las soluciones y claves en ficheros que él puede abrir son la excepción a la regla de `estudio-asentar` («nunca escribas soluciones en ficheros que él pueda abrir»): solo en `offline/`, y se archivan al reconciliar. En `guia.typ` deja escrito el orden: intento → pistas de una en una → solución.

### 3. Comprobar y cerrar

1. Compila los `.typ` con `typst compile` y corrige lo que falle (luego borra los PDF generados salvo `guia.pdf`, cómodo para el móvil).
2. Si usará el modelo local: comprueba que `llama-server` existe y que el modelo está en `~/models` (ver `tutor-local --help`); si nunca se ha probado, que ejecute `! tutor-local --check` antes de salir. Explícale en dos líneas: `tutor-local -b N` desde la carpeta del tema (al abrir un bloque tarda unos 2 min en leerlo: que lo abra antes de empezar la lectura; luego, 20-40 s por duda), solo para dudas, todo queda en `offline/log-local.md`, `/salir` para pararlo y ahorrar batería.
3. En el progreso: Registro «preparado offline AAAA-MM-DD: bloques …, preguntas de repaso …» (los enunciados breves, para no repetirlos), y `## Preferencias` sin cambios.
4. Cierra con: qué hay en `offline/`, por dónde empezar, cuántas horas cubre, y que al volver te diga «ya tengo conexión» o abra la sesión del tema.

## Reconciliar (al volver la conexión)

Se lanza cuando lo dice o cuando, al abrir una sesión de estudio, existe `offline/log.md` con contenido y sin `offline/REVISADO`.

1. Lee `offline/log.md`, `offline/log-local.md`, `offline/intentos/*`, y lo que cambió en `apuntes.typ` (diff con git si el tema está versionado; si no, las secciones de los bloques del paquete).
2. **Modelo local primero**: repasa cada respuesta de `log-local.md` contra el PDF. Dile en una lista corta solo lo que explicó mal, incompleto o inventado, con la versión correcta y la página; lo correcto, en una línea («el resto, bien»). Lo que el modelo no supo contestar o él dejó como duda, contéstalo ahora.
3. **Por bloque**, el paso 4 del bucle de `estudio-asentar` (feedback y veredicto sobre el esquema de `apuntes.typ`, con la lista de ideas que faltaron en la ronda de memoria, que va a Flojos) y la corrección de cada intento con la escalera hecha a la inversa: señala dónde se rompió el razonamiento aunque él ya haya visto la solución.
4. **Pase**: aplica el de su importancia, con estas reglas: un ejercicio cuenta como resuelto solo si no miró la solución antes de terminar (pistas sí valen, y cuentan como «con pistas»); lo que no tenga intento escrito no cuenta. Si el pase no se cumple, el bloque queda `flojo` y propones, ahora o en el repaso, lo que falta (un ejercicio nuevo, no uno del paquete). Si se saltó la ronda de memoria, el bloque queda `no asentado`.
5. Actualiza el progreso: Plan, Repasos (fecha de estudio = la del log), Flojos, Deuda (bloques sin estudiar, con motivo «sin hacer offline»; los ejercicios sin hacer, a Flojos), y Registro (las preguntas del paquete). Recuérdale cerrar en gv los bloques asentados.
6. Archiva: renombra `offline/` a `offline-AAAA-MM-DD/` (fecha de preparación) y crea dentro `REVISADO`. Esos ficheros con soluciones no se usan para repasos posteriores: las preguntas de repaso siempre nuevas.
7. Sigue con el bucle normal en el siguiente bloque pendiente.

Si la reconciliación se interrumpe (vuelve a quedarse sin conexión), anota en el progreso hasta qué bloque se revisó y retoma desde ahí.
