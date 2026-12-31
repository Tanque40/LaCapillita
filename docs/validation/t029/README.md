# T-029 · Golpes bajo la cripta

[Escuchar la toma completa](cripta.mp4) · Godot 4.7.2 · Compatibility · 1280 × 720 · 30 FPS · estéreo a 48 kHz

La toma dura 22,8 s. Se aplazó la primera oleada para escuchar el ambiente de
la capilla durante las dos visitas. Los pasos y el viento son los del juego.

| Tiempo | Observación |
|---|---|
| 3,3 s | Primer golpe bajo la lápida, respuesta distante, pausa, ráfaga y tierra suelta. |
| 9,8 s | El jugador retrocede al pasillo y vuelve a la tumba. |
| 13,9 s | Comienza una segunda secuencia. |
| 17,1 s | Se pulsa E durante la ráfaga. Los golpes cesan, sigue el viento y se revela la pintura. |

La fuente está 70 cm bajo el suelo. El área de la tumba tiene un radio de
2,45 m y sólo detecta al jugador. La espera inicial dura 2,4 s. Si se queda
allí tras una secuencia completa, pasan entre 10 y 18 s antes de la siguiente.
Al salir se cancelan tanto la espera como la reproducción. La señal de la
veladora de la cripta silencia esta fuente hasta la siguiente partida.

## Comprobación

- Se repitió la toma con la misma semilla sin pulsar E. La segunda secuencia
  llegó al cuadro 607. En el video se corta en el 512. Entre 17,20 y 17,65 s,
  la mezcla directa de Godot pasó de −25,7 dBFS RMS en el control a −39,9 dBFS
  con la veladora encendida. El MP4 tiene un pico de −8,1 dBFS.
- Pasaron las 149 pruebas, incluidas cuatro de la cripta. Las otras dos
  veladoras dejan sonar los golpes. Se verificó también la cancelación antes
  de la primera reproducción y durante la espera entre secuencias.
- Con oleadas activas se alcanzó la victoria encendiendo la cripta primero y
  al final. En ambos recorridos quedaron 50 de vida y 23 cartuchos.
- Pasaron diez reinicios. En las cinco derrotas se agotó la vida del jugador
  mientras sonaban los golpes. Las cinco victorias usaron la puerta abierta.
- Se exportó el ZIP web y se comprobó su integridad. Falta escuchar la mezcla
  con auriculares y altavoces físicos y probar el ZIP en navegador.

## Repetición

Desde la raíz del proyecto con GODOT apuntando al ejecutable de escritorio,
las dos últimas órdenes guardan la mezcla en el AVI y los cuadros de la toma
principal en el directorio temporal.

```sh
bash run_tests.sh tests/test_crypt_knocks.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t027/first.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t020/walk.gd
"$GODOT" --headless --fixed-fps 60 -s tests/check_restart.gd
out="$(mktemp -d)"
for take in live control; do
  "$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
    --disable-render-loop --fixed-fps 30 --write-movie "$out/$take.avi" \
    -s docs/validation/t029/listen.gd -- "$out" "$take"
done
```
