# T-030 · La cuarta campanada

[Ver las dos salidas con audio estéreo](campanada.mp4) · Godot 4.7.2 · Compatibility · 720p · 30 FPS

| Posición del video | Qué ver o escuchar |
|---|---|
| 00:00 | Tres campanadas al abrir la puerta. El jugador cruza en cuanto queda libre el paso y gana. |
| 00:05,6 | Segunda partida. La última veladora se enciende en el altar a los 6,4 s de video. |
| 00:16,4 | Suena la campanada grave bajo la capilla. |
| 00:18,4 | Las llamas del altar, la cripta y el coro se inclinan hacia la cripta. Las tres cámaras muestran el mismo instante. |
| 00:20,4 | Un golpe seco en los cimientos. |
| 00:22,4 | Las llamas se enderezan y empieza a caer cal. La cámara sube a las vigas. |
| 00:26,6 | El jugador cruza por la puerta que sigue abierta y gana. |

La captura prepara dos veladoras encendidas y activa la tercera con el método
del juego. Para la segunda toma se retrasa la oleada y se oculta el HUD durante
los planos de detalle. Los rótulos se añadieron al video. El audio procede de
la mezcla del juego. La partida normal mantiene el control, las oleadas y el daño.

## Sonido de iglesia

Las tres campanadas de la puerta comparten un mismo tañido de bronce generado
con OpenAI Sound. Se filtraron las notas de la mezcla anterior para conservar
la madera y el golpe de las hojas. Los ataques se reparten entre el inicio,
los 0,84 s y los 1,71 s del giro. La resonancia continúa después de abrirse
el paso y se cancela al terminar la partida. La cuarta usa la misma fuente
en un registro más grave, mezclada con la resonancia subterránea original.
El golpe de los cimientos se reproduce por separado.

## Comprobaciones

- Ambas salidas dieron victoria en Compatibility y Forward+. Con el audio nuevo,
  los recorridos de T-020 y T-027 terminaron con 50 y 100 de vida respectivamente,
  con cuatro enemigos activos y las tres veladoras encendidas.
- En la prueba de espera con enemigos se aumentó la vida solo en el guion de
  prueba. Se comprobó el daño y se provocó la muerte a los 12,8 s, entre la
  campanada y el golpe. Se canceló el reloj, cesó el sonido, se enderezaron las
  llamas y el reinicio empezó sin polvo ni efectos pendientes. En la siguiente
  partida se esperó hasta que dejó de caer la cal y se cruzó la puerta.
- Pasaron los cinco casos de victoria, las 149 pruebas de la suite y diez
  reinicios. Con la nueva mezcla se repitieron los cinco casos de victoria,
  la prueba de espera con muerte y reinicio y los diez reinicios.
  Se exportó y comprobó el ZIP web sin probarlo en navegador.

## Repetir desde la raíz del proyecto

Definir `GODOT` con la ruta al ejecutable de Godot. El guion guarda las imágenes
numeradas en la carpeta de salida y Movie Maker graba el audio en el AVI. Para el
montaje se usan los 948 JPG a 30 FPS y los primeros 31,6 segundos del audio.

```sh
"$GODOT" --headless --fixed-fps 60 -s tests/check_fourth_bell.gd
GODOT="$GODOT" bash run_tests.sh tests/test_win_condition.gd
out=$(mktemp -d)
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --disable-render-loop --fixed-fps 30 --write-movie "$out/live.avi" \
  --script docs/validation/t030/echo.gd -- "$out"
```
