# Safari · Arranque y audio tras reiniciar

Se usó Safari 27.2 en la misma Mac de la [comparativa](../README.md).
El ZIP jugable y la configuración de las extensiones se conservaron intactos.

| Comprobación | [Ventana normal](normal.json) | [Ventana privada](private.json) |
|---|---:|---:|
| Arranques con `Script error.` | 7 de 7 | 0 de 7 |
| Controles sin Godot con el aviso | 2 de 2 | 0 de 2 |
| Victorias y derrotas | 2 y 2 | 2 y 2 |
| Reinicios seguidos de silencio | 4 de 4 | 4 de 4 |
| Disparos / impactos en muro / campanadas | 4 / 4 / 4 | 4 / 4 / 4 |
| Contextos de Web Audio por sesión | 1 | 1 |

## Cómo se aisló el aviso

Se intercalaron dos controles sin Godot, una página con Web Audio, el
cargador sin arrancar Godot, dos arranques del ZIP y uno con el medidor
anterior. Todos incluyen el mismo observador de errores y tiempos.
El aviso apareció también en los dos controles de la ventana normal.

Como comprobación independiente se abrió un HTML sin ningún script.
La consola de Safari mostró `SyntaxError: Unexpected token '{'. Expected ')' to end a compound expression.`
En Fuentes solo figuraban scripts de la extensión AdBlock. Es un posible
origen. Safari no identificó el archivo responsable y la ventana privada
también cambia otras condiciones. No se desactivó ninguna extensión.

El diagnóstico compara los siete registros. Solo informa del aviso común
cuando ambos controles y las otras cinco cargas muestran exactamente
el mismo error sin archivo, línea ni columna. Un error adicional o una
diferencia entre controles y juego hace fallar la prueba. La consola y
los registros conservan el aviso. El juego no necesita interceptarlo.

## Qué se midió al reiniciar

Se exportó una escena de prueba con el juego, las oleadas detenidas y un clic
real para activar el audio. En cada partida se dispara contra el muro y se
encienden las tres veladoras mediante su método de interacción. Se alterna
entre agotar la vida durante la campanada y caminar por la salida abierta.
Tras cada resultado se envía la acción de R y se espera la nueva escena.

En `audio.sources` cada fila indica partida, fase, duración original, inicio
y fin de una fuente en ms. El impacto en el muro dura 760 ms, el disparo
1150 ms y la campanada completa 3600 ms. Todas las fuentes terminaron antes
de que estuviera lista la siguiente escena, incluso al perder durante la
campanada. El disparo y el impacto son dos efectos distintos.

El medidor lee la señal que va a la salida sin grabarla. En `audio.levels`
se guardan partida, fase, tiempo en ms y pico multiplicado por 100 000.
Los máximos del disparo con impacto y de la campana se mantuvieron en
117 153 y 90 230 en las ocho partidas. El verificador permite hasta un 10 %
de variación y exige silencio tras cada reinicio. Se repitió una serie privada
interrumpida que no llegó al cuarto reinicio. Solo se incluyen series completas.

## Repetición

Para validar ambos registros incluidos, desde la raíz del proyecto ejecutar
`python3 docs/validation/t034/restart/verify.py`. Para obtener registros nuevos,
usar un directorio temporal distinto por tipo de ventana.

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
qa="$(mktemp -d)"
mkdir -p "$qa/dist/play"
unzip -q build/la-capillita-web.zip -d "$qa/dist/play"
printf '%s\n' '<!doctype html><title>T034 control</title><p>La Capillita</p>' > "$qa/dist/control.html"
python3 docs/validation/t035/export_probe.py "$qa/dist/audio" docs/validation/t034/restart
python3 docs/validation/t034/restart/serve.py "$qa/dist"
```

1. Abrir [la serie de arranque](http://127.0.0.1:18734/play/?0) y esperar «T034 · OK».
2. Abrir [la escena de audio](http://127.0.0.1:18734/audio/). Al ver «T034 · Clic»,
   hacer clic en el juego y mantener la ventana visible hasta «T034 · Fin».
3. Revisar la consola en el [HTML estático](http://127.0.0.1:18734/control.html).
4. Detener el servidor con Ctrl+C y ejecutar
   `python3 docs/validation/t034/restart/verify.py "$qa/logs"`.
