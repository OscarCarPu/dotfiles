# Página de práctica (una por asignatura)

Artefacto privado donde él contesta los ejercicios de cálculo, estadística, código y SQL, y tú los corriges: los de cada bloque y los problemas de ese tipo de arranques y repasos. Lo conceptual, las dudas y los esquemas siguen en el chat y en `apuntes.typ`. El estado del estudio sigue solo en `estudio-progreso.md`; la página guarda ejercicios, intentos y correcciones.

El enlace está en `<asignatura>/estudio-asignatura.md` (línea `Página de práctica: <url>`). Se maneja con las herramientas de `claude-artifacts` (si no están cargadas, `ToolSearch`). La página no cambia: todo son documentos de su base de datos, con los campos y el formato descritos en el comentario inicial de `assets/practica.html` (léelo antes de escribir el primero: `sed -n '/DATOS DE LA PÁGINA/,/-->/p'`).

## Crear la página

La primera vez que haya práctica y la asignatura no tenga enlace, propónselo y, con su ok:

1. Copia `assets/practica.html` al scratchpad como `index.html` y cambia `{{ASIGNATURA}}` por el nombre de la asignatura.
2. `publish_files` con título «Práctica de <asignatura>» e icono `notebook`; después `declare_capabilities` con `{"db": {}, "assets": {}, "comments": {}}`.
3. Apunta el enlace en `estudio-asignatura.md`.

## Al abrir la sesión

1. `watch` con la página, para que «Listo» despierte esta sesión.
2. `db_list` de `intentos` y `correcciones`: un intento `listo` sin corrección está pendiente. Corrige primero los de tu tema.

## Añadir ejercicios

- Después de la lectura y el paso activo, con `db_write`; todos los del bloque en una llamada. `bloque` empieza por su id de gv («425 · VA discretas…»); en arranques y repasos, «Repaso AAAA-MM-DD».
- Calcula o ejecuta tú cada resultado antes. El documento del ejercicio lo puede leer él: nunca la solución ni el resultado, tampoco en la última pista.
- Enunciados en TeX; él contesta en Typst. No pidas fotos: necesita el móvil.
- Dile en una línea que ya están, cuántos son y por cuál empezar.

## Corregir

1. Llega un aviso «Listo para corregir…» o lo dice en la terminal. Lee de la base de datos todos los intentos `listo` sin corrección, no solo el del aviso.
2. Escribe `correcciones/<id>-<n>` según la escalera de pistas: dónde se rompe el razonamiento, con página del PDF, y el punto más débil. Si puede reintentar, `reintentar: true` y una pregunta o pista, sin dar el resultado; `solucion`, solo cuando ya no vaya a reintentar.
3. `veredicto`: `bien` solo si no pides cambios; `casi` si el resultado o el método están bien y falla algo; `mal` en lo demás.
4. Responde al hilo del aviso en una línea y en el chat resume en 1-2 líneas, sin repetir la corrección.
5. Si `db_write` dice que la corrección ya existe, la ha hecho otra sesión: no la repitas. Cada sesión corrige solo los bloques de su tema.
6. Un ejercicio cuenta como resuelto sin pistas si `pistas` es 0 en todos sus intentos y no le has dado ninguna al corregir.
7. Lo fallado, las variantes y las fechas se apuntan en el progreso como siempre.

**Test de tema y repaso final**: ejercicios sin pistas, y no corriges ninguno hasta que estén todos en `listo`.

## Si algo falla

- Sin aviso (ninguna sesión abierta, o no llega): la respuesta queda guardada; que diga «listo» en la terminal.
- Sin conexión no funciona: paquete de `estudio-offline`.
- Cambios de aspecto o de funcionamiento: en `assets/practica.html`, solo si él los pide, y después se vuelve a publicar en la página de cada asignatura. No cambies los nombres de colecciones ni de campos: se perdería lo guardado.
