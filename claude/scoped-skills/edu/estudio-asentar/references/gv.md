# Plan de un tema en gv

Léelo antes de crear el plan de un tema (Fase 0, paso 10), corregirlo o replanificarlo. Las reglas de la sección «gv» de `SKILL.md` valen siempre.

## Crear el plan

**Crear el plan de un tema** con `estudio-plan plan gv-plan.json --aplicar`, una sola vez: lo montas tú entero, sin pedirle que toque gv. El script crea los bloques encadenados, las entregas que falten (o su `due_at`), la dependencia de cada entrega con el último bloque de su tramo, el `due_at` del proyecto si le falta (`"fin_asignatura"`) y los repasos semanal y final de la asignatura. En entregas, `due_at` = día anterior a la fecha real, salvo que él diga otra.

Con `estudio-plan proyectos` y `estudio-plan estado <id>` saca el id de la asignatura, de las entregas y de los bloques que ya existan. Escribe `gv-plan.json` en la carpeta del tema (formato: `estudio-plan` sin argumentos), con `"importancia"`.
- **Entregas** (`"entregas"`, en orden de fecha): las que estén en gv, por id (`{"id", "due_at"}` si les falta fecha); las que no, `{"nombre", "due_at", "horas"}` con la fecha del enunciado o la que él diga. `"dias"` (o `dias_entrega` para todas) = días que necesita para la entrega en sí (≈ horas / 2, mínimo 2).
- **Bloques** en orden; cada uno va antes de la entrega que lo usa con `"entrega": k` (1 = la primera; sin él, el del bloque anterior; lo que no usa ninguna, la última). `"despues": true` solo para lo que él deja como deuda a propósito. Los que no existan van como nuevos (nombre ≤ 40 caracteres, descripción «Bloque N. Fichero, apartados (pp.). Tipo.»).
- No metas tareas de test en `bloques`: el test pasa al repaso semanal tras la entrega. Si en gv hay una tarea de test encadenada antes de la entrega, díselo y, si te lo pide, usa `quitar-dep` o `borrar`.
- Los bloques de deuda (`"despues"`) se reparten por defecto hasta el fin de la asignatura; para acabar antes, `"fin": "AAAA-MM-DD"`.

**Qué bloques son hitos** lo decides tú (`"hito": true`); solo ellos llevan `due_at`, y los demás heredan en gv la fecha del siguiente hito por la cadena de dependencias. Elige los que cierran una unidad de ideas o lo que necesita la entrega, de modo que caiga un hito cada 3-5 bloques (unos 5-7 días); el último bloque antes de la entrega y el último del plan casi siempre lo son. Un tema corto puede tener uno solo.

Ejecuta `estudio-plan plan gv-plan.json`: la tabla da la fecha de cada hito y la que gv mostrará en el resto. Enséñasela con los avisos (si un bloque queda «sin fecha en gv», marca un hito posterior; si `estado` ya muestra hitos de otro tema esos días, díselo) y, solo con su ok, repite con `--aplicar`. Las fechas las calcula el script con el ritmo de todos los bloques, nunca tú.

## Corregir

**Corregir después**, solo si él lo pide expresamente: `estudio-plan mover <tarea> <fecha>`, `dep <tarea> <de>`, `quitar-dep <tarea> <de>`, `borrar <tarea>...`, `horas <tarea> <h>...` (horas estimadas) o `repasos <proyecto> <importancia>` (si cambia la importancia). Primero sin `--aplicar` (vista previa), se la enseñas y, con su ok, repites con `--aplicar`. No los propongas por tu cuenta salvo para resolver un aviso del script, y nunca escribas en gv con `gv-api-sql --write` ni con otro SQL. Nunca reapliques el plan para cambiarlo ni marques tareas como hechas: eso lo hace él (Renew o cerrar la tarea).

## Si falla

Si `estudio-plan` falla por ssh o BD, dilo en una línea y sigue con las fechas del progreso. Si falla por el plan (fechas que no caben, falta un dato), corrige el JSON y repite. Si faltan los repasos y no hay tema que planificar, créalos con un JSON en el scratchpad con `"bloques": []` (nunca como `gv-plan.json` del tema).

## Replanificar un tema

Solo cuando él lo pide (o cambia la importancia, que es pedirlo): el plan de gv ya no sirve y hay que rehacerlo.

1. Del progreso, separa lo hecho (se queda como está) de lo pendiente, y rehaz la Fase 0 desde el paso 2 para lo pendiente con la importancia actual: alcance, bloques, horas, tipos y hitos.
2. Enséñale en una tabla corta qué cambia: bloques que salen, que entran o que se parten o juntan.
3. Escribe el plan nuevo y enséñale su dry-run como si ya estuvieran borrados: `estudio-plan plan gv-plan.nuevo.json --como-borradas <id>,<id>,...` con los bloques pendientes que vas a borrar. Con su ok: `estudio-plan borrar <id> <id> ...` de **todos** esos bloques pendientes del tema (vista previa, luego `--aplicar`), para que el plan nuevo los cree con la cadena entera. Los que tengan tiempo registrado no se borran: entran en el plan nuevo por id, y si el dry-run avisa de que quedan fuera de la cadena o sin fecha, enlázalos con `dep`. Renombra el `gv-plan.json` viejo a `gv-plan.AAAA-MM-DD.json`, el nuevo a `gv-plan.json`, repite el dry-run sin la opción y aplica con `--aplicar`. Las entregas existentes van por id.
4. Actualiza el Plan del progreso; lo que salga del alcance se anota en Registro como «fuera de alcance (importancia N)», no en Deuda.
