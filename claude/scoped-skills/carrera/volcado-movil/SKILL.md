---
name: volcado-movil
description: Volcado diario del uso del móvil de Oscar por adb (desbloqueos, sesiones de pantalla, tiempo por app) para el problema activo de pantallas de plan.md §4. Guarda los eventos de las últimas 24 h sin duplicados, rehace el resumen por día y apunta los números de Bienestar digital que dé Oscar para los días sin cubrir. Usar cuando diga "volcado del móvil", "coge el volcado", "volcado diario", "te paso lo de bienestar" o /volcado-movil.
---

# Volcado del móvil

Android solo da por adb el detalle de las **últimas ~24 h**. Si Oscar no lo pide un día, ese día queda
cubierto a medias y se completa con lo que él lea en Bienestar digital. Nunca se le pide que apunte el
ocio a mano.

Los archivos están en `habitos/` de la carpeta de revisión de vida (`~/docs/personal/carrera`):

| Archivo | Qué es |
|---|---|
| `movil_volcado.py` | el script |
| `movil/eventos.csv` | eventos útiles (pantalla, desbloqueo, app delante), acumulados y sin duplicados |
| `movil/volcados.csv` | tramo que cubre cada volcado, para saber la cobertura de cada día |
| `movil/resumen.csv` | un registro por día; se rehace entero en cada volcado |
| `movil/bienestar.csv` | lo que da Oscar de Bienestar digital: `fecha,desbloqueos,pantalla_min,notas` |

## Pasos

1. Ejecuta `habitos/movil_volcado.py`. Si dice que no hay móvil, pídele a Oscar que lo conecte (o que
   active la depuración por wifi) y para ahí.
2. Enséñale en una tabla corta los últimos días: desbloqueos, sesiones de pantalla, cuántas son cortas
   (menos de 2 min, es decir, coger el móvil un momento), minutos de uso y las apps que más tiempo se
   llevan. Nombra las apps por su nombre normal (`com.supercell.hayday` → Hay Day).
3. Compáralo con los días anteriores en una frase: ¿sube o baja? No sermonees.
4. **Días con cobertura por debajo del 100 %:** dile cuáles son y pregúntale si tiene los números de
   Bienestar digital (desbloqueos y tiempo de pantalla). Si te los da, añádelos a `movil/bienestar.csv`.
   Si no, no pasa nada: se queda como está.
5. Si algo no cuadra (por ejemplo, horas seguidas de una app con la pantalla apagada o algo que lanzó
   una automatización por adb), pregúntale si fue él antes de darlo por bueno, y apúntalo en `notas` de
   `bienestar.csv` para esa fecha.

## Apps excluidas

Hay Day (`com.supercell.hayday`) no cuenta: se usa para pruebas de automatización por adb (Oscar, 13 dic
2026). Está en `EXCLUIDAS` dentro del script. Si Oscar da el tiempo de pantalla de Bienestar digital de un
día con pruebas, pregúntale si ya le ha restado Hay Day. Si dice que otra app no debe contar, añádela a
`EXCLUIDAS` con el motivo.

## Lo que no hace

No interpreta el contenido de las apps, no lee notificaciones ni mensajes (el script ya las descarta) y
no apunta nada en `revisiones.md`: eso lo hace la quincenal, que lee `movil/resumen.csv` y
`movil/bienestar.csv`.
