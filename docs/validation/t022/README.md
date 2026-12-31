# T-022 · Sonido ambiental

[Partida con sonido estéreo](chapel.mp4) · Godot 4.7.2 · Compatibility · 1280 × 720 · 30 FPS · 31,1 s

| Momento | Qué escuchar |
|---|---|
| 0–3 s | Viento, crujido de las vigas, bronce del campanario y pasos en las tablas del coro. |
| 3–8 s | Arrastre y gemido desde la derecha al girar hacia el campesino. |
| 8–12 s | Latidos graves de la derrota que se apagan antes del reinicio. |
| 12–21 s | Pasos en la nave, disparo a la veladora colgante y llegada a la cripta. |
| 21–27 s | Aviso de apertura tras la tercera veladora y carrera hasta la salida. |
| 27–31 s | Resonancia aguda y ráfaga de aire al escapar. |

La primera toma prepara una emboscada de un zombi en el coro. La acción de
reinicio carga la partida desde el inicio. El segundo recorrido usa controles
simulados, oleadas normales y una semilla fija. Termina con 25 de vida y tres
veladoras encendidas. La pista de audio procede del mezclador de Godot.

## Mezcla

Cada medio ciclo de la escopeta corresponde a un paso del jugador en el suelo.
Los zombis alternan los apoyos del clip de marcha. Se oye sólo una voz a la vez,
desde el enemigo que estaba más cerca al iniciarse el gemido. La voz lo sigue
hasta que termina o muere. El bronce del campanario se silencia al abrir la
puerta y se aplazan el siguiente crujido y la siguiente voz.

Las reflexiones tempranas y la cola de reverberación se incorporaron a los WAV
para conservarlas también en Web. El viento tiene un fundido cruzado de dos
segundos en la unión del bucle. El sonido de resultado se dispara al terminar
la partida, separado del dibujo de las pantallas que se precarga en Web.
[Procedencia y licencias](../../05-ASSETS.md).

## Validación

- Pasaron las 145 pruebas de GdUnit4, incluidas las tres de audio.
- Las rutas que empiezan en el altar y en la cripta terminaron en victoria con
  tres veladoras, 23 cartuchos y la primera oleada activa.
- Cinco derrotas y cinco victorias con reinicios por tecla y botón. En cada
  ciclo se verificó el sonido de resultado, el cese del ambiente, la liberación
  de la escena anterior y el arranque de una nueva fuente de viento.
- El MP4 decodificado tiene dos canales a 48 kHz, 31,1 s de audio y de video
  y un pico de −1,64 dBFS sin muestras saturadas. En la escucha digital se
  distinguen el disparo, la apertura y ambos finales. Al sumar a mono, el
  nivel eficaz de las campanadas de apertura varió menos de 0,1 dB.
- Se exportó y comprobó la integridad del ZIP web. Quedan pendientes la
  escucha física con auriculares y altavoces y la comprobación en navegador.

## Repetición

Desde la raíz del proyecto con Godot de escritorio en la variable GODOT,
el último comando guarda los cuadros en una carpeta temporal y la mezcla
en el AVI. El recorrido fuerza el dibujo para poder capturar también con
la ventana en segundo plano.

```sh
bash run_tests.sh tests/test_chapel_audio.gd
"$GODOT" --headless --fixed-fps 60 -s tests/check_restart.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t020/walk.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t027/first.gd
out="$(mktemp -d)"
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --disable-render-loop --fixed-fps 30 --write-movie "$out/game.avi" \
  -s docs/validation/t022/tour.gd -- "$out"
```
