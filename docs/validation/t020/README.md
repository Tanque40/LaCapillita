# T-020 · Cal y tinta

[Visita por la capilla](cal-y-tinta.mp4) · [Partida hasta la victoria](escape.mp4)

Capturas de la escena jugable de Godot 4.7.2 con Forward+ en macOS.
Los dos videos son mudos, a 1280 × 720 y 30 cuadros por segundo. La visita
usa una cámara independiente, sin HUD ni oleadas. Los rótulos pertenecen al
video. La partida muestra la cámara del jugador, los controles automatizados
y las oleadas normales.

## Recorrido

| Momento | Espacio | Detalle |
|---|---|---|
| 0 s | Bautisterio | Paloma de estuco, tres gotas, cenefa y flores secas |
| 5 s | Pila | Copa de cantera sobre mosaico radial |
| 9 s | Confesionario | Celosías, cruz de madera y cortina borgoña |
| 14 s | Nichos | Cruces, flores y calaveras talladas |
| 18 s | Cripta | Tres lápidas y la veladora sobre la tumba central |
| 24 s | Campanario | Desembarco de la tercera rampa y paño ámbar |
| 29 s | Campana | Yugo, badajo y bandas de bronce |
| 33 s | Coro | Vista de la nave y del altar |

En la inspección de escritorio se revisaron también las vistas con
Compatibility ajustado. El ZIP web incluye el modelo nuevo. La comparación
de rendimiento de T-034 corresponde a la decoración anterior.

## Comprobaciones

- Pasaron las 10 pruebas de la capilla y las 129 de la suite completa.
- La visita a pie aplaza las oleadas. El jugador rodeó la pila, entró en el
  confesionario y pasó detrás de las lápidas. Subió por las tres rampas hasta
  7 m y aterrizó en el coro a 3,5 m por la abertura original.
- La otra ruta parte del inicio con la vida y el arma normales. Usa E en el
  altar, dispara hacia la colgante desde allí y usa E en la cripta. Se cruza
  la puerta hacia la victoria con cuatro enemigos activos y 23 cartuchos.
  La ruta conoce los objetivos y hace giros inmediatos. La duración de la
  grabación no mide el tiempo de una primera partida humana.

Para repetir desde la raíz, con Godot instalado y las dependencias importadas,
ejecutar los siguientes comandos. El argumento `visit` selecciona la visita
y `play` la partida. Ambas usan movimiento del jugador sin teletransportes.

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
./run_tests.sh tests/test_chapel.gd
./run_tests.sh
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t020/walk.gd -- visit
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t020/walk.gd -- play
```

## Unión del campanario con el bautisterio

[Antes y después bajo la viga del segundo descanso](campanario.mp4).
La misma cámara sube la segunda rampa durante 120 cuadros en Forward+.
Ambas mitades amplían la franja del muro que parpadeaba. Se verificó
también la subida en Compatibility, el recorrido a pie y la victoria.

El muro norte de la torre cierra ambos recintos. El techo y la pared
oeste del bautisterio terminan en la cara que da al bautisterio.
La prueba de la capilla comprueba que una sola malla cruza la franja
visible en el descanso.

Al reexportar desde Blender, conservar la posición del muro de la nave
`wall_west-col` del GLB en Godot, (-6.25, 0, 0). El archivo de trabajo ya
tenía ese objeto desplazado respecto al GLB. Se preservó la posición
original de cada archivo en esta corrección.

## Pasillo superior del campanario

[Comparativa al subir hacia el vitral y al mirar hacia abajo](upper.mp4).
Las dos cámaras siguen el mismo recorrido en Forward+. El canto del techo
de la nave queda 12,5 cm dentro del muro compartido en este tramo. Los
seis travesaños del tabique central terminan dentro de los postes de madera.
Las rampas y la navegación mantienen su geometría.

La prueba de la capilla comprueba cinco puntos de la franja alta del muro
y los dos extremos del tabique. También se revisó el pasillo en Compatibility,
se recorrieron las tres rampas y se completó una partida con las tres veladoras.
