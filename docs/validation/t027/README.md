# T-027 · La pintura bajo la cal

[Revelación en video](revelacion.mp4) · [Victoria](victoria.jpg)

El Sol y el perfil de la montaña vienen del [vitral del coro](../t026/coro.png).
Una de las dos figuras de la cueva está de pie. La luz sube desde la tumba
y revela el pigmento en 1,25 s. La cámara del jugador conserva su posición
y orientación. La preparación gráfica de la llama en web no activa la pintura.

| Video | Toma | Antes | Después |
|---|---|---|---|
| 0–6 s | Cripta primero | [0/3](primera-antes.png) | [1/3](primera-despues.png) |
| 6–16 s | Repetición y acercamiento sin HUD | Cámara de detalle | Pigmento y cal |
| 16–22 s | Cripta al final | [2/3](ultima-antes.png) | [3/3](ultima-despues.png) |

Grabación muda de Godot 4.7.2 en macOS, Compatibility, 1280 × 720 a 30 fps.
Las tres tomas aplazan las oleadas y pulsan E. En la última se preparan
el altar y la colgante ya encendidos. Las cuatro capturas se hicieron desde
el mismo sitio, a 1,60 m de altura, apuntando al borde superior de la veladora.
Si el jugador se pega a la tumba y mira hacia abajo, el encuadre recorta la
parte superior del dibujo. El acercamiento intermedio pertenece al video.
Se comprobaron las vistas en Forward+. Repetir con las luces de T-021.

## Pruebas

- Pasaron 133 de 133 pruebas. Los dos casos nuevos comprueban que la pintura
  solo responde al encendido de la cripta y que cada partida empieza a oscuras.
- Dos recorridos automatizados con movimiento normal y oleadas activas
  terminaron en victoria con cuatro enemigos vivos y 23 cartuchos.
  Con la cripta primero, los intentos por la izquierda y el centro terminaron
  en derrota. El regreso por la derecha permitió escapar con 50 de vida.
  Con la cripta al final también se grabó la pantalla de victoria en Compatibility.
  La aparición de enemigos puede cambiar el resultado de cada intento.
- La exportación web incluye el dibujo, el shader y el script. Se verificó
  que el paquete servido localmente coincide con el exportado.

## Repetición desde la raíz del proyecto

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
./run_tests.sh
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t027/first.gd -- play
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t020/walk.gd -- play
frames="$(mktemp -d)"
"$GODOT" --path . --rendering-method gl_compatibility --resolution 1280x720 \
  --disable-render-loop --fixed-fps 30 --audio-driver Dummy \
  -s docs/validation/t027/reveal.gd -- "$frames"
```

El último comando guarda 660 cuadros JPEG y los cuatro PNG en el directorio temporal.
