# T-035 · Precarga de efectos en Safari

[Comparar las tres partidas](index.html) · [Ver el video en paralelo](safari.mp4)

Safari 27.2 en macOS, Apple M5 Pro, WebGL 2 y Godot 4.7.2 con Compatibility
ajustado. El lienzo de las pruebas mide 1280 × 720. Se usó una ventana
privada con respuestas HTTP `no-store` y una página nueva por serie.
La caché del controlador gráfico y la del sistema quedan fuera del ensayo.

## Qué cambió

En la primera partida de referencia se registraron 35 llamadas a
`WebGL2RenderingContext.linkProgram` después de iniciar el recorrido.
Coincidieron con la aparición del zombi (15), el altar (5), la tercera
veladora (8), la vista de la puerta (6) y la victoria (1). La precarga
desplazó esas llamadas al inicio. Ambas versiones enlazaron 112 programas
en total. El contador de llamadas permite localizar el trabajo gráfico,
sin atribuir todos los milisegundos a la GPU.

Durante la carga, el jugador ve «Preparando la capilla…». Se dibujan los
efectos detrás de la cubierta opaca con la partida en pausa. Al terminar se
restauran la cámara, las veladoras, la luz y las hojas de la puerta. La
precarga se hace una vez por página y se omite al reiniciar con R.

## Máximo entre cuadros por acción

Milisegundos entre llamadas de `requestAnimationFrame` en Safari. Cada celda
muestra **antes → con precarga**. Menos tiempo significa menos interrupción.

| Acción | Partida 1 | Partida 2 | Partida 3 |
|---|---:|---:|---:|
| Aparece el zombi | 114 → 18 | 19 → 20 | 18 → 20 |
| Disparo e impacto | 18 → 19 | 18 → 20 | 18 → 24 |
| Altar | 50 → 18 | 18 → 18 | 18 → 19 |
| Cripta | 19 → 20 | 17 → 19 | 17 → 17 |
| Veladora colgante e inicio de apertura | 59 → 17 | 18 → 19 | 19 → 19 |
| Vista de la puerta | 49 → 26 | 23 → 33 | 20 → 20 |
| Cruce y victoria | 99 → 19 | 19 → 19 | 20 → 24 |

Los intervalos se asignan a la fase en la que terminan. Cada fase va desde
su marca hasta la siguiente. Se separan los cambios de cámara de las
interacciones. La tercera veladora activa la puerta de inmediato, unos
0.55 s antes del cambio de cámara a la salida.

- [Referencia T-033](before.json). Hubo una pérdida de visibilidad de 125 ms
  al comienzo del segundo recorrido, antes de las siete fases comparadas.
  Se descartó una serie anterior interrumpida durante la apertura.
- [Primera serie con la T-035](control.json). Las tres partidas terminaron
  en victoria. Hubo un intervalo aislado de 161 ms en la cripta durante la
  primera partida, sin enlaces nuevos ni cambio de visibilidad en esa fase.
  Se desconoce la causa. Esta serie se puede seleccionar en el comparador.
- [Repetición con la misma T-035](after.json). Es la serie de la tabla.
  No hubo pérdidas de visibilidad. La cripta registró 20, 19 y 17 ms. Las
  tres partidas terminaron en victoria. El mayor intervalo en la vista
  de la puerta fue de 33 ms en la segunda partida.

El video sin audio combina dos recorridos aparte, capturados con
`canvas.captureStream` en Safari a velocidad normal. La captura a 30 FPS
puede ocultar pausas breves. Los registros de la tabla se tomaron sin grabar.

## Repetir la prueba

La [ruta](route.gd) usa la escena real, pausa las oleadas y coloca un zombi
y al jugador en posiciones fijas. Enter inicia la prueba sin pedir el
bloqueo del puntero. Se comprueban el daño, los dos disparos, el contador
de las veladoras, la reproducción de la campanada, la apertura, el cruce y
la victoria. La escena se reinicia dos veces con la acción de reinicio.

Desde la raíz del proyecto, con las plantillas web instaladas, ejecutar
`./web/export.sh` para generar el ZIP de distribución y dejar el preset Web
preparado. La exportación de medida utiliza temporalmente una escena inicial
distinta y restaura el proyecto al salir. Evitar editar `project.godot` o
exportar desde el editor durante ese paso.

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
qa="$(mktemp -d)"
python3 docs/validation/t035/export_probe.py "$qa/dist/after"
python3 docs/validation/t035/serve.py "$qa/dist"
```

Abrir [la prueba local](http://127.0.0.1:18735/after/) en Safari y pulsar
Enter cuando el título de la pestaña indique «T035 · Enter». Mantenerla
visible hasta que aparezca «T035 · OK». El archivo `after-run3.json` en
`$qa` incluye las tres partidas. Agregar `?video` graba un solo recorrido
en lugar de medir tiempos. Para repetir la referencia se necesita el código
local `78c27ab` con los cuatro archivos de medición de esta carpeta y el
destino `$qa/dist/before`.

El ZIP normal inicia en `scenes/game.tscn` y excluye el medidor. Se comprobó
su arranque en Safari con vida 100, munición 24/24 y veladoras 0/3. En
escritorio pasaron 129 pruebas y diez reinicios. La cobertura de tres
navegadores y de itch.io sigue en T-034.
