# T-031 · Campanas que responden al escapar

[Ver las dos salidas con sonido estéreo](replies.mp4) · Godot 4.7.2 · Compatibility · 720p · 30 FPS

| Video | Partida |
|---|---|
| 00:00 | Se abre la puerta. El resplandor dorado oculta el exterior. |
| 00:03 | Victoria inmediata en español. Primero se oye viento, luego una campana a la izquierda, otra a la derecha y varias juntas. |
| 00:15,7 | Reinicio con R. La segunda partida se carga en inglés. |
| 00:27,4 | Cuarta campanada bajo la capilla. A continuación se oye el golpe y cae la cal. |
| 00:37,2 | Victoria después de la cuarta campanada. La misma respuesta se oye una sola vez y se desvanece. |
| 00:49,7 | Reinicio con el botón. Vuelven los controles y el contador a cero. |

La captura prepara dos veladoras encendidas y activa la del altar con el método
del juego. El jugador cruza el umbral con la acción de avanzar. En la segunda
toma se retrasa la oleada para oír la secuencia completa. Los rótulos y los
medidores de nivel izquierdo y derecho se añadieron al video. El audio es la
salida de Godot, sin campanas añadidas en la edición.

## Mezcla y pruebas

Se usaron el viento del juego y el bronce de T-030 en distintos registros,
con retardos y niveles diferentes para cada lado. La pista estéreo dura 11,6 s
y se reproduce sin bucle mediante el canal de resultado que ya funciona en
pausa. La interfaz también se muestra al precalentar la versión web y por sí
sola no activa la pista.

En el MP4, la primera llamada destaca unos 7 dB a la izquierda y la siguiente
unos 6 dB a la derecha. Durante el repique los canales difieren menos de 1 dB.
En ambas tomas hay silencio al final y no se detectó saturación.

- Las dos salidas y los dos reinicios funcionaron en Compatibility y Forward+.
  Los recorridos de T-020 y T-027 también acabaron en victoria con cuatro
  enemigos activos, las tres veladoras encendidas y 23 cartuchos.
- La prueba de diez reinicios alterna R y el botón, español e inglés, con
  cinco derrotas y cinco victorias. Se comprobó la pista de cada desenlace y
  que la siguiente partida empiece sin el audio anterior. Con el reloj de
  Movie Maker se interrumpió la victoria a los 0,25, 1,6, 3,4, 5,2 y 5,7 s.
- Pasaron las 150 pruebas de GdUnit4. Se comprobó la integridad del ZIP web.
  La escucha en navegadores queda fuera de esta prueba.

## Repetir desde la raíz del proyecto

Definir `GODOT` con la ruta del ejecutable. En la prueba sin ventana, el
reloj de la simulación puede adelantarse al mezclador. La segunda ejecución
permite verificar el instante de cada corte con el reloj de audio.

```sh
GODOT="$GODOT" bash run_tests.sh
"$GODOT" --headless --fixed-fps 60 -s tests/check_restart.gd
out=$(mktemp -d)
"$GODOT" --path . --rendering-method gl_compatibility --disable-render-loop \
  --fixed-fps 60 --write-movie "$out/restarts.avi" -s tests/check_restart.gd
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --disable-render-loop --fixed-fps 30 --write-movie "$out/live.avi" \
  --script docs/validation/t031/replies.gd -- "$out"
```

Para el montaje, usar los 1520 JPG numerados a 30 FPS y la pista de audio
de `live.avi` recortada a la duración de esas imágenes.
