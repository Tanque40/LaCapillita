# T-026 · Los vitrales de La Capillita

[Recorrido en video](vitrales.mp4) · [Pantalla de victoria](victoria.jpg)

| Inicio | Captura | Escena |
|---|---|---|
| 0 s | [Bautisterio](bautisterio.png) | Los dos niños se toman de la mano entre las mazorcas, sobre el agua. |
| 8 s | [Coro](coro.png) | El Sol crece sobre la sierra. Dos personas huyen hacia la cueva donde ya hay dos figuras tendidas. |
| 16 s | [Campanario](campanario.png) | Cuatro personas se reúnen al calor del fuego. Una grieta atraviesa el Sol oscuro. |

Cada vista parte de la escena de juego en Godot 4.7.2 con Compatibility en macOS.
La cámara se mantiene a 1,60 m sobre cada piso. Las capturas usan el campo
visual del jugador (75°). El video mudo de 24 s acerca el encuadre y oculta
el HUD y el arma, con las oleadas en pausa. Se revisó también en Forward+.
T-021 deberá repetir los encuadres con la iluminación definitiva.

## Pruebas

- Pasaron las 12 pruebas de la capilla y las 131 del proyecto. Se comprueban
  los tres motivos y el material y la colisión de las ocho ventanas ámbar.
- En la visita a pie se subieron las tres rampas y se bajó del campanario
  al coro por la abertura original. La visita aplaza las oleadas.
- En la partida automatizada con oleadas se usó E en el altar, un disparo
  para la colgante y E en la cripta. El jugador atravesó la puerta abierta
  con 23 cartuchos y cuatro zombis activos. Se verificó la victoria tanto
  sin ventana como con Compatibility. En un intento de grabación a 30 Hz
  los zombis mataron al jugador al salir de la cripta. Para la captura de
  victoria se sincronizó la grabación con la física a 120 Hz.
- Se verificaron la exportación web y la integridad del paquete servido
  localmente. Las vistas se grabaron en Godot de escritorio.

## Repetición desde la raíz

El recorrido guarda 720 cuadros JPEG y tres PNG en un directorio temporal.
La partida usa el controlador y los controles normales del juego.

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
./run_tests.sh tests/test_chapel.gd
./run_tests.sh
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t020/walk.gd -- visit
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t020/walk.gd -- play
frames="$(mktemp -d)"
"$GODOT" --path . --rendering-method gl_compatibility --resolution 1280x720 \
  --disable-render-loop --fixed-fps 30 --audio-driver Dummy \
  -s docs/validation/t026/tour.gd -- "$frames"
win="$(mktemp -d)"
"$GODOT" --path . --rendering-method gl_compatibility --resolution 1280x720 \
  --disable-render-loop --fixed-fps 120 --audio-driver Dummy \
  -s docs/validation/t020/walk.gd -- record "$win"
```
