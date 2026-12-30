# T-021 · Iluminación de La Capillita

[Video comparativo](luz.mp4) · [Horda y HUD](horde.jpg) · [Victoria](victoria.jpg)

## Recorrido

Godot 4.7.2 en macOS con Compatibility, 1280 × 720, 30 cuadros por segundo.
En cada toma, la división deja la luz anterior a la izquierda y la nueva
a la derecha. Las tres veladoras se encienden en las dos versiones en el
mismo momento. La cámara del recorrido es independiente y las oleadas están
en pausa. Los rótulos pertenecen al video mudo.

| Inicio | Zona | Luz anterior | Luz nueva |
|---|---|---|---|
| 0 s | Entrada | [Apagadas](before/entrada-off.jpg) · [Encendidas](before/entrada-on.jpg) | [Apagadas](after/entrada-off.png) · [Encendidas](after/entrada-on.png) |
| 7 s | Coro | [Apagadas](before/coro-off.jpg) · [Encendidas](before/coro-on.jpg) | [Apagadas](after/coro-off.png) · [Encendidas](after/coro-on.png) |
| 14 s | Bautisterio | Vitral y pila | Rebote ámbar |
| 21 s | Cripta | [Apagadas](before/cripta-off.jpg) · [Encendidas](before/cripta-on.jpg) | [Apagadas](after/cripta-off.png) · [Encendidas](after/cripta-on.png) |
| 28 s | Altar | Retablo | Contraste de la llama y el cempasúchil |
| 35 s | Salida | [Cerrada](before/salida-off.jpg) · [Abierta](before/salida-on.jpg) | [Cerrada](after/salida-off.png) · [Abierta](after/salida-on.png) |

El sol conserva la dirección de las sombras de la nave. Cuatro haces y
336 motas se dibujan en dos lotes. La niebla empieza a 4 m. Se retiró
la sombra omnidireccional de relleno de la nave y se conservó la del sol.
La aureola usa el mismo plano que la llama. Se revisaron también las vistas
en Forward+, los tres vitrales, la pintura con la cripta primero y al final,
y el exvoto en español e inglés.

## Diez zombis en la Mac

Apple M5 Pro. Cada muestra mide seis segundos de persecución y ataque
después de preparar materiales y abrir la puerta. Los diez zombis se
mantienen activos con el jugador inmóvil y vida ampliada solo en la prueba.
El HUD y el arma están visibles. Se cuenta un dibujo por intervalo de reloj
real, sin capturar imágenes durante la medición. VSync desactivado y límite
de 120 FPS. Los intervalos se guardan en microsegundos en [before](before/),
[after](after/) y [check](check/).

| Modo | Luz | FPS de las tres corridas | Mediana de FPS | Mediana de p95 por cuadro | Peor cuadro |
|---|---|---|---:|---:|---:|
| Compatibility | Anterior | 120,20 · 120,22 · 119,97 | 120,20 | 10,07 ms | 22,23 ms |
| Compatibility | Nueva | 120,13 · 119,86 · 120,11 | 120,11 | 11,18 ms | 25,09 ms |
| Forward+ | Anterior | 119,83 · 120,03 · 120,10 | 120,03 | 10,47 ms | 21,00 ms |
| Forward+ | Nueva | 100,44 · 120,12 · 120,00 | 120,00 | 8,84 ms | 825,90 ms |

Para 60 FPS, el presupuesto por cuadro es de 16,67 ms. En Compatibility,
con la luz nueva, 3 de 2162 intervalos lo superaron. En Forward+ fueron
5 de 2044. La primera corrida de Forward+ tuvo pausas de 57, 826 y 143 ms.
En las dos siguientes el peor cuadro fue de 16,52 ms. Tres comprobaciones
adicionales con contadores de compilación dieron 120,03, 120,01 y 119,04 FPS.
En la última hubo dos intervalos de 38 y 52 ms. No hubo compilaciones de
pipelines de dibujo, malla, superficie ni especialización durante estas
tres comprobaciones. La causa de la pausa original sigue sin identificar.
El límite de 120 FPS impide estimar el máximo del equipo.

Las mediciones corresponden al ejecutable de escritorio. Queda pendiente
confirmar los 60 FPS en la laptop Windows con RTX 2060 junto a T-006.
Se exportó la versión web y se verificó el paquete servido en la Mac.

## Partida

Pasaron las 136 pruebas del proyecto. Los recorridos automatizados con
oleadas y vida normales llegaron a victoria tanto al encender primero la
cripta como al dejarla para el final. En la captura de Compatibility
quedaban cuatro enemigos, 23 cartuchos y 25 de vida al cruzar la puerta.

## Repetición

Desde la raíz con los recursos importados y la ruta de Godot en `GODOT`.
En PowerShell, para la prueba pendiente de Windows, usar el ejecutable de
consola. La prueba utiliza el mismo límite y resolución que en la Mac.

```powershell
foreach ($mode in 'forward_plus', 'gl_compatibility') {
    foreach ($run in 1..3) {
        $csv = Join-Path $env:TEMP "capillita-$mode-$run.csv"
        & $env:GODOT --path . --resolution 1280x720 --rendering-method $mode --audio-driver Dummy --disable-vsync --max-fps 120 --disable-render-loop --script docs/validation/t021/horde.gd -- $csv
        if ($LASTEXITCODE -ne 0) { throw "Falló la medición $mode $run" }
    }
}
```

En macOS, con la misma variable de entorno, los siguientes comandos guardan
los datos y las vistas de la versión actual en una carpeta temporal.

```sh
out="$(mktemp -d)"
for run in 1 2 3; do
  for mode in gl_compatibility forward_plus; do
    "$GODOT" --path . --resolution 1280x720 --rendering-method "$mode" \
      --audio-driver Dummy --disable-vsync --max-fps 120 --disable-render-loop \
      --script docs/validation/t021/horde.gd -- "$out/$mode-$run.csv"
  done
done
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --audio-driver Dummy --disable-render-loop --fixed-fps 30 \
  -s docs/validation/t021/tour.gd -- "$out"
./run_tests.sh
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t027/first.gd -- play
"$GODOT" --headless --path . --fixed-fps 30 -s docs/validation/t020/walk.gd -- play
```
