# T-028 · El exvoto de los Ortega

[Video](exvoto.mp4) · [Español](es.png) · [Inglés](en.png) · [Victoria](victoria.jpg)

La lámina está en el muro sur del nicho, junto al reclinatorio y por encima
de la cenefa. La familia mira hacia la sierra de los vitrales y la capilla.
El sol asoma tras la montaña. Las dos inscripciones conservan el apellido y
la fecha de la historia. El idioma cambia con la traducción del juego.

## Comprobaciones

- En las dos visitas, el jugador salió del inicio, entró por el pasillo
  lateral hasta quedar a 1,27 m de la lámina y volvió sobre sus pasos.
  Las capturas usan la cámara del jugador a 1,60 m, campo de visión de 75°,
  con escopeta y HUD. Se leen al mirar hacia la dedicatoria. La visita aplaza
  las oleadas. El exvoto carece de colisión y no requiere interacción.
- Se verificaron ambas versiones en Compatibility y Forward+ de Godot 4.7.2
  en macOS. La tipografía puede variar con las fuentes disponibles.
  El video mudo de 22 s usa una cámara independiente en Compatibility para
  mostrar el detalle en español y, a partir de los 11 s, en inglés.
- Tras volver al inicio, se colocó un zombi en el punto de aparición del
  confesionario. En ambas visitas de Compatibility pasó a la nave persiguiendo
  al jugador. La suite completa pasó las 135 pruebas.
- En otra partida con oleadas, el jugador encendió el altar, disparó hacia
  la colgante y encendió la cripta. Escapó con 50 de vida, 23 cartuchos y
  cuatro zombis activos.
- La exportación web contiene el exvoto y las dos traducciones. Se comprobó
  el paquete servido localmente. Las pruebas visuales se hicieron en Godot.

## Repetición desde la raíz

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
./run_tests.sh
frames="$(mktemp -d)"
for lang in es en; do
  "$GODOT" --path . --rendering-method gl_compatibility --resolution 1280x720 \
    --disable-render-loop --fixed-fps 30 --audio-driver Dummy \
    -s docs/validation/t028/visit.gd -- "$lang" "$frames"
done
"$GODOT" --path . --rendering-method gl_compatibility --resolution 1280x720 \
  --disable-render-loop --fixed-fps 30 --audio-driver Dummy \
  -s docs/validation/t028/tour.gd -- "$frames"
win="$(mktemp -d)"
"$GODOT" --path . --rendering-method gl_compatibility --resolution 1280x720 \
  --disable-render-loop --fixed-fps 120 --audio-driver Dummy \
  -s docs/validation/t020/walk.gd -- record "$win"
```
