# T-021 · Iluminación de La Capillita

## El último servicio con el quinqué más luminoso

[Quinqué original](lamps/altar-original.png) · [Quinqué ajustado](lamps/altar.png)

El altar recupera el misal, el candelero caído y el quinqué. La energía base
de la mecha pasa de 2,22 a 2,50 (+12,6 %). Se conservan el color, el alcance
de 4,9 m y la oscilación de la llama. Ambas capturas usan la misma cámara
en Compatibility, con la veladora apagada y los vitrales al 107 %.
Las capturas de la cripta antes y después del ajuste coinciden tanto con
la veladora apagada como encendida.

## Versión anterior · Lámpara del Santísimo y luz de los vitrales

[Video comparativo](sanctuary.mp4) · [Altar](sanctuary/altar.png) · [Detalle de la lámpara](sanctuary/lamp.png)

El video compara las dos versiones del altar (0 s) y muestra la llama
a través del vidrio rubí (7 s). La lámpara cuelga a la izquierda de la
veladora central, con un ligero balanceo. La cripta conserva las tres
ofrendas de aceite. La escena `LastService` queda disponible como alternativa.

En la nave (14 s) y el bautisterio (21 s) se compara el mismo recorrido
antes y después de subir `window_gain` de 1,00 a 1,07. El factor se aplica
una vez a la luz directa, los haces y la luz difusa de las once ventanas.
La exposición, la luz ambiental y las luces de las veladoras se mantienen.
Grabación en Compatibility a 720p y 30 FPS con oleadas en pausa y sin HUD.

Pasaron las 142 pruebas y se completaron dos partidas con la cripta primero
y al final. Con diez zombis activos a 720p en el M5 Pro y límite de 120 FPS,
una pasada de seis segundos dio [119,97 FPS en Compatibility](sanctuary/gl_compatibility-1.csv)
y [119,99 FPS en Forward+](sanctuary/forward_plus-1.csv). El percentil 95
del tiempo de fotograma fue de 10,47 y 9,21 ms, respectivamente.
Se exportó el ZIP web sin repetir las pruebas en navegador.

Para reproducir la toma del Santísimo se necesita la revisión `b559428` y un directorio de salida existente.

```sh
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --audio-driver Dummy --disable-render-loop --fixed-fps 30 \
  -s docs/validation/t021/sanctuary.gd -- "$out"
```

## Versión anterior · El último servicio y las ofrendas olvidadas

[Video comparativo](lamps.mp4) · [Misal y candelero](lamps/missal.jpg) · [Ofrenda de barro](lamps/niche.jpg)

Las vistas generales del altar (0 s) y la cripta (14 s) comienzan con la
versión de luz natural. El barrido introduce las lámparas y después se
encienden las veladoras del objetivo. Las tomas de detalle del misal (7 s)
y el nicho (21 s) conservan las veladoras apagadas. Recorrido de 28 segundos
en Compatibility a 720p y 30 FPS, con las oleadas en pausa y sin HUD.

El quinqué de latón a la izquierda proyecta la sombra de las flores sobre
el retablo. Un misal abierto con un listón colgante y un candelero volcado
con cera derramada sugieren una salida precipitada. La escena `LastService`
se puede sustituir en la capilla sin cambiar la veladora ni los nichos.

Tres lámparas de barro a distintas alturas tienen hollín sobre la mecha y
flores secas. Cada llama oscila con su propia fase. Las luces de aceite
usan la capa visual 1 y el mural usa la 2 para reservar la revelación a la
veladora de la cripta. Las lámparas carecen de colisiones y no cuentan
como objetivos.

Pasaron las 141 pruebas. Los recorridos de victoria con la cripta primero
y al final llegaron a la salida. Se revisaron las dos zonas en Compatibility
y Forward+ y se verificó el ZIP web sin probarlo en un navegador.

Con diez zombis activos y las tres veladoras encendidas, una corrida de
seis segundos por modo en la M5 Pro a 720p y límite de 120 FPS dio
[120,07 FPS y p95 de 10,06 ms](lamps/gl_compatibility-1.csv) en Compatibility
y [120,00 FPS y p95 de 9,43 ms](lamps/forward_plus-1.csv) en Forward+.
Esta muestra mide la escena completa y no aísla el coste de una luz.

Para repetir el recorrido con el proyecto importado y una carpeta de salida
existente, ejecutar desde la raíz con Godot de escritorio.

```sh
"$GODOT" --path . --resolution 1280x720 --rendering-method gl_compatibility \
  --audio-driver Dummy --disable-render-loop --fixed-fps 30 \
  -s docs/validation/t021/lamps.gd -- "$out"
```

## Revisión de luz natural

[Comparativa de 42 segundos](windows.mp4) · [Entrada](daylight/entrada.png) · [Coro](daylight/coro.png)

A la izquierda se ve la primera versión de T-021. A la derecha se ve la
revisión sin lámparas de relleno. Las tomas de Compatibility conservan
las mismas cámaras y tiempos del recorrido original. Las oleadas están
en pausa para ver las sombras. Las veladoras se encienden durante cada toma.

Se mantiene la inclinación solar de 47°. El techo, el dintel y los muros
vuelven a proyectar sombra. Se ocultó la malla auxiliar `SunScreen`.
En la pared oeste, el hueco de 1,60 × 1,60 m y el muro de 0,50 m dejan
una abertura efectiva de unos 1,33 m de ancho por 0,99 m de alto en la
cara interior para esta dirección del sol. Para calcularla se desplaza
el rectángulo exterior según el vector solar hasta el plano interior y
se intersectan ambos rectángulos. Los haces y las motas salen de esta
intersección. Se recortan por rayos contra columnas, vigas, bancas y suelo.
Las sombras directas las calcula Godot con la geometría real en cada cuadro.

La luz difusa es aproximada. [El cálculo](daylight.gd) toma cuatro muestras
por cada uno de los once ventanales y estima el primer rebote del sol en
las superficies alcanzadas desde el oeste. Comprueba la visibilidad de cada
muestra contra la capilla cerrada y guarda intensidad y dirección media
en una textura 3D con celdas de 25 cm. Los materiales de arquitectura y
mobiliario la consultan durante el juego. Se conserva un nivel ambiental
bajo, el brillo de los materiales artísticos, las veladoras y la luz
exterior al abrir la puerta. La textura no incluye personajes, cambios de
la puerta ni una simulación espectral de los vidrios.

Para regenerarla al mover el sol o la arquitectura, ejecutar en escritorio
con GPU desde la raíz y comprobar el resultado en las cámaras del recorrido.

```sh
"$GODOT" --path . --rendering-method gl_compatibility --audio-driver Dummy -s docs/validation/t021/daylight.gd
```

Pasaron las 138 pruebas, incluidas la oclusión por la envolvente y las
trayectorias a través de las dos caras del muro. Se llegó a victoria con
la cripta primero y al final. Se verificó la exportación web, sin repetir
la sesión en navegador. Sigue pendiente la comprobación en la RTX 2060.

### Diez zombis con la nueva luz

Mismo protocolo en la M5 Pro, tres corridas por modo con límite de 120 FPS,
1280 × 720, diez enemigos activos y todas las veladoras encendidas.
[Datos por cuadro](daylight/).

| Modo | FPS por corrida | Mediana de FPS | Mediana de p95 | Máximo |
|---|---|---:|---:|---:|
| Compatibility | 119,43 · 119,89 · 120,19 | 119,89 | 10,45 ms | 33,89 ms |
| Forward+ | 120,00 · 120,01 · 119,66 | 120,00 | 8,63 ms | 16,48 ms |

En Compatibility, 4 de 2159 intervalos superaron 16,67 ms. En Forward+,
ninguno de 2160. No se reprodujo la pausa de 826 ms de la primera versión.
En una captura preliminar de Forward+ apareció un aviso de saturación de
tareas de Jolt. No se repitió en estas seis mediciones.

## Primera versión de T-021

[Video comparativo](luz.mp4) · [Horda y HUD](horde.jpg) · [Victoria](victoria.jpg)

### Recorrido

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

### Diez zombis en la Mac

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

### Partida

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
