# T-037 · Los sellos del retablo

[Video con audio · 16,8 s](sellos.mp4)

![Los dos sellos vistos desde el centro de la nave](altar.jpg)

## En el video

Godot 4.7.2, Compatibility, 1280 × 720, 30 FPS y sonido estéreo. En esta
toma se aplaza la primera oleada para mostrar el altar. El jugador se mueve,
apunta y dispara con los controles de la partida. Se conserva el campo de
visión original para el acercamiento al segundo sello.

| Momento | Qué se ve |
|---|---|
| 0:00 | Los dos corazones dorados sobre cera borgoña, debajo de los soles laterales. |
| 0:04,6 | El disparo izquierdo desprende la cera y descubre el rombo. La veladora sigue protegida. |
| 0:10,6 | Se rompe el segundo sello. Quedan 22 de 24 cartuchos y el contador sigue en 0/3. |
| 0:14,5 | El jugador enciende la veladora con E. El contador pasa a 1/3. |

## Partidas de prueba

En [la partida con combate](play.gd) se usaron entradas automatizadas desde
la posición inicial, con la semilla 42 y las oleadas activas. Tras superar
dos oleadas, el jugador rompió ambos sellos junto al retablo, encendió el
altar y disparó a la colgante. Tras la tercera oleada encendió la cripta
y escapó en la cuarta con 100 de vida. Se registraron 39 disparos, 18 bajas
y 84,27 segundos hasta la victoria.

En [las seis rutas sin sonido](routes.gd) se mantuvieron las semillas de
T-023. A corresponde al altar, C a la cripta y L a la colgante. En la
variante `early` se dispara a los sellos desde la nave al empezar a caminar.
Al ir primero a la cripta conviene disparar antes al derecho, ya que un pilar
interrumpe la línea de tiro al desplazarse hacia el lateral.

| Orden | Semilla | Tiempo con disparos desde la nave | Vida al cruzar |
|---|---:|---:|---:|
| ALC y LAC | 23 | 12,70 s | 75 |
| CAL y CLA | 23 | 12,65 s | 75 |
| ACL y LCA | 77 | 16,53 s | 25 |

Al esperar hasta llegar al altar para disparar, solo ALC y LAC dieron
victoria con el mismo recorrido rápido sin combatir. En las otras cuatro
rutas el jugador murió por ataques. Para T-043 conviene observar cuándo
se descubren los sellos y cuánto tarda una persona en apuntar bajo presión.
Estos tiempos corresponden a rutas conocidas y al repique automático de T-036.

Pasaron las 161 pruebas de GdUnit4. Se probaron los dos órdenes de ruptura,
la persistencia al retirarse, el bloqueo de E y el escape sin cartuchos.
La chispa requiere un clic nuevo, respeta paredes y zombis y no hace daño.
Los diez reinicios comprobaron que se restauran ambos sellos incluso al
perder a mitad del ritual. Se verificó también la salida después de la
cuarta campanada y el corte del efecto al morir.

## Repetir desde la raíz del proyecto

Con `GODOT` apuntando al ejecutable, usar la tabla para cambiar el orden y
la semilla. Omitir `early` para disparar junto al altar.

```sh
GODOT="$GODOT" ./run_tests.sh
"$GODOT" --headless --fixed-fps 60 -s tests/check_restart.gd
"$GODOT" --headless --fixed-fps 60 -s tests/check_fourth_bell.gd
"$GODOT" --headless --fixed-fps 60 -s docs/validation/t037/routes.gd -- CAL 23 early
"$GODOT" --headless --fixed-fps 30 -s docs/validation/t037/play.gd -- play 42 2
out=$(mktemp -d)
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --disable-render-loop --fixed-fps 30 --write-movie "$out/live.avi" \
  --script docs/validation/t037/seals.gd -- record "$out"
```

El MP4 combina los 504 JPG numerados a 30 FPS con la pista del AVI
recortada a la duración de la toma.
