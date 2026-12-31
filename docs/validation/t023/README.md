# T-023 · Balance de la partida

[Partida completa con sonido](escape.mp4) · [Resultados de 49 ensayos](trials.csv)

## Recuperación entre oleadas

Al eliminar al último zombi de una oleada completa, el jugador recupera toda
su vida antes de los seis segundos de descanso. La munición sigue llegando
al comenzar la siguiente oleada. Una baja con enemigos pendientes de aparecer
no cura al jugador y una baja tardía tras la derrota no lo revive.

El video y el CSV anteriores corresponden al balance previo a la recuperación.
Al repetir la ruta del video con la semilla 42, el jugador salió en 84,53 s
con 100 de vida, 18 bajas y 37 disparos. Se repitieron las ocho semillas de
`after` con `hold` hasta la derrota o la octava oleada. Cinco superaron la
tercera frente a tres en la medición anterior. Es una comparación automática
desde la entrada, con la misma estrategia de puntería. Pasaron 155 pruebas
y diez reinicios.

## Partida grabada

Godot 4.7.2, Compatibility, 1280 × 720, 30 FPS, estéreo. El guion
[play.gd](play.gd) mueve al jugador y apunta con entradas automatizadas.
La toma es continua, con 100 de vida inicial, las oleadas activas y las
veladoras apagadas. El guion conoce las posiciones y apunta al torso. Sirve
para comparar configuraciones y no representa a una persona que descubre el mapa.

| Tiempo | Qué ocurrió |
|---|---|
| 00:03 | Primera oleada. Cuatro bajas con ocho cartuchos y un golpe recibido. |
| 00:24 | Segunda oleada. Seis bajas con doce cartuchos. |
| 00:50 | El jugador enciende el altar con E. |
| 00:51 | Tercera oleada. Dispara a la veladora del coro y abate ocho zombis. |
| 01:18 | Enciende la cripta con E y se abren las dos hojas. |
| 01:19 | Cuarta oleada. El HUD pasa a 30/30. |
| 01:24,5 | Escapa con 75 de vida, 18 bajas y 37 disparos. Se oye el repique completo. |

Se conservaron el retroceso, la reacción al impacto, la sangre y los ojos
dorados. Al coincidir disparo e impacto, dos muestras de la primera captura
llegaron al límite. Tras bajar 2 dB el disparo, el MP4 decodificado no tuvo
muestras saturadas. El punto blanco mide cuatro unidades del HUD y tiene un
borde oscuro de una unidad para distinguirlo sobre la luz del umbral.

## Qué cambió

Antes salía un enemigo cada 1,5 s. Incluso acertando todos los perdigones,
a 1,2 disparos por segundo hacen falta unos 1,67 s por baja sostenida.
El intervalo ahora comienza en 3,2 s y baja 0,25 s por oleada hasta un mínimo
de 2 s. Se mantienen los seis segundos entre oleadas, los 25 de daño, la vida
de cada zombi, su velocidad y el máximo de diez vivos.

| Oleada | Zombis | Intervalo | Cartuchos iniciales | Margen a dos tiros por baja |
|---|---:|---:|---:|---:|
| 1 | 4 | 3,20 s | 24 | 16 |
| 2 | 6 | 2,95 s | 24 | 12 |
| 3 | 8 | 2,70 s | 24 | 8 |
| 4 | 10 | 2,45 s | 30 | 10 |
| 5 | 12 | 2,20 s | 36 | 12 |
| 6 | 14 | 2,00 s | 42 | 14 |
| 7 | 16 | 2,00 s | 48 | 16 |

Cada oleada entrega el mayor entre 24 y tres cartuchos por enemigo. Tras un
disparo que deja la reserva vacía, se recuperan dos cartuchos a los 3 s.
Para repetir la ayuda hay que volver a gastar ambos. Una nueva oleada cancela
la espera anterior. Se conserva la chispa de la veladora del coro con un clic
nuevo mientras el contador marca cero. No hay una acción de recarga.

## Dificultad y duración

En las series de defensa, el jugador permanece en la entrada y dispara a
objetivos despejados a menos de 7,4 m. Se repitieron las semillas 23, 35, 77,
16, 42, 121, 3 y 9 con cada configuración. Cada ensayo termina al morir o
al completar la tercera oleada. El contador de bajas incluye los impactos
letales del último disparo.

| Oleadas superadas | Antes, `prior` | Ahora, `after` |
|---|---:|---:|
| Primera | 6/8 | 8/8 |
| Segunda | 0/8 | 6/8 |
| Tercera | 0/8 | 3/8 |

- **Avanzar tras la primera** (`film`). Doce escapes en doce intentos.
  Mediana de 54,3 s. Se limpia la segunda oleada en el altar.
- **Avanzar tras la segunda** (`long`). Un escape en seis intentos, el del
  video. El resto murió en la tercera oleada cerca del altar.
- **Esperar el polvo** (`wait`). Cuatro escapes en seis intentos con combate
  hasta que acabó la caída de cal. En uno de los otros dos intentos el jugador
  murió tras el polvo y en el otro murió antes de la cuarta campanada.
- **Entrada directa a las oleadas 5, 6 y 7** (`late`). Con vida inicial normal
  y sin moverse, una de tres semillas superó cada oleada. En las derrotas
  aún quedaban cartuchos. En las series de defensa y entradas directas la
  columna `escaped` es falsa porque no se intenta cruzar la puerta.
- **Apariciones**. Ninguna de las 555 apariciones de las cinco series con el
  ajuste nuevo fue visible según la prueba de cámara y muros del juego. La
  distancia mínima fue de 8,18 m. Las semillas pueden repetir situaciones.

En [range.gd](range.gd) se aisló la munición de la dificultad. Los zombis
esperan inmóviles y cada blanco se coloca a 3 m. Se usó la escopeta real
con un fallo por blanco y dos adicionales por oleada. Las oleadas 5, 6 y 7
se completaron con 38, 44 y 50 disparos. En las tres se recuperaron dos
cartuchos tras 360 pasos de física. Esta prueba no evalúa la supervivencia.

### Rutas sin sonido

En [routes.gd](routes.gd), A indica altar, C cripta y L veladora del coro.
Se silencia el bus principal, se camina desde el inicio y solo se dispara al
coro. Los tiempos se miden desde que empieza el recorrido.

| Orden | Semilla | Duración | Desde la última veladora | Vida final |
|---|---:|---:|---:|---:|
| ALC y LAC | 23 | 12,70 s | 4,54 s | 75 |
| CAL y CLA | 23 | 12,65 s | 5,33 s | 75 |
| ACL y LCA | 77 | 16,53 s | 5,23 s | 25 |

Con la semilla 23, ACL y LCA terminaron en derrota al retroceder por el
pasillo ocupado de la cripta. Las seis rutas permiten salir antes de la
cuarta campanada. **El objetivo de cinco minutos sigue sin confirmarse.**
Los recorridos conocidos son mucho más rápidos. Antes de cambiar la duración,
observar una primera partida sin instrucciones, registrar los intentos, el
tiempo buscando la veladora colgante, la visita al coro y la causa de derrota.
Evitar obligar a esperar o a completar oleadas para cruzar.

## Rendimiento y verificación

M5 Pro, 720p, dos pasadas de seis segundos por renderizador con límite de
120 FPS. El ensayo aislado de T-021 amplía la vida para mantener diez zombis
activos durante la medición. Las pruebas de navegación cubren la subida al
coro, persecución, separación y rutas de los puntos de aparición.

| Renderizador | FPS medios | Percentil 95 de fotograma | Muestras por fotograma |
|---|---|---|---|
| Compatibility | 120,10 y 120,17 | 10,06 y 11,49 ms | [1](gl_compatibility-1.csv) · [2](gl_compatibility-2.csv) |
| Forward+ | 120,04 y 120,00 | 9,57 y 9,60 ms | [1](forward_plus-1.csv) · [2](forward_plus-2.csv) |

Pasaron las 153 pruebas de GdUnit4 y los diez reinicios con derrota y victoria,
ambos idiomas, R y botón. También se probó morir a los 12,8 s del secreto,
reiniciar sin efectos y ganar después del polvo. Se verificó la integridad
del ZIP web. Faltan la RTX 2060 y una persona externa jugando sin ayuda.

## Repetir desde la raíz del proyecto

Definir `GODOT` con la ruta del ejecutable. En `play`, el primer número es
la semilla y el segundo indica cuántas oleadas defender antes de avanzar.

```sh
GODOT="$GODOT" bash run_tests.sh
"$GODOT" --headless --fixed-fps 60 -s tests/check_restart.gd
"$GODOT" --headless --fixed-fps 60 -s tests/check_fourth_bell.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t023/range.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t023/routes.gd -- ACL 77
"$GODOT" --headless --fixed-fps 30 -s docs/validation/t023/play.gd -- hold 35 3
"$GODOT" --headless --fixed-fps 30 -s docs/validation/t023/play.gd -- hold 35 6 from 6
"$GODOT" --headless --fixed-fps 30 -s docs/validation/t023/play.gd -- play 42 1 wait
out=$(mktemp -d)
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --disable-render-loop --fixed-fps 30 --write-movie "$out/live.avi" \
  --script docs/validation/t023/play.gd -- play 42 2 record "$out"
```

Para el montaje se combinan los JPG numerados a 30 FPS y la pista de audio
del AVI recortada a su duración. El ensayo de rendimiento usa
[el procedimiento de T-021](../t021/README.md) con `horde.gd`.
