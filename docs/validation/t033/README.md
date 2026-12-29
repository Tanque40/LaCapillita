# T-033 · La Capillita en Chrome

[Partida del ZIP · 18 s](browser.mp4) · [Prueba de salida · 13 s](route.mp4)

Las dos grabaciones salen del lienzo WebGL de Chrome y de su mezcla de
Web Audio a 1280 × 720. Las entradas se automatizaron con Playwright.
La partida del ZIP empieza en la entrada habitual y conserva las oleadas.
La segunda grabación usa [una escena de prueba](t033_route.tscn) que
aplaza las oleadas y coloca al jugador frente a cada objetivo.

## Crear y probar el ZIP

Con Godot 4.7.2 y las plantillas web de esa versión instaladas, desde la raíz
del proyecto, ajusta `GODOT` si el ejecutable está en otra ruta.

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
./web/export.sh
preview="$(mktemp -d)"
unzip -q build/la-capillita-web.zip -d "$preview"
python3 -m http.server 18733 --bind 127.0.0.1 --directory "$preview"
```

Abrir [la partida local](http://127.0.0.1:18733/). El script instala
[el preset Web](../../../web/preset.cfg) si falta `export_presets.cfg`.
Si ya hay presets privados, conservarlos y agregar el preset Web con un
índice libre. La exportación funciona con un solo hilo, con `index.html`
en la raíz. El ZIP validado contiene nueve archivos.

## Resultados

Godot 4.7.2 estable, macOS con M5 Pro y Chrome 158.0.8127.109 en modo
sin interfaz. La consola confirmó WebGL 2.0, Compatibility y un solo hilo.

| Prueba | Resultado observado |
|---|---|
| Entrada y audio | Un clic mantenido 1.4 s conserva 24/24. La simulación empieza al soltarlo con el puntero capturado. Se grabaron los sonidos de combate. |
| Movimiento y mira | W por la nave, giro con el ratón y E en el altar. El contador pasa a 1/3. Disparar consume cartuchos y activa el fogonazo sin rectángulo en reposo. |
| F, pérdida de foco y vuelta | Entrada y salida de pantalla completa. Al cambiar de pestaña o perder el bloqueo del puntero, la partida se pausa. El clic de regreso recupera la mira y conserva la munición. |
| Interfaz | Inicio y reanudación en español e inglés. HUD y mira alineados a 1000 × 720, 1280 × 720 y 1440 × 810. |
| Derrota | Aparece la pantalla de derrota y se libera el puntero. R vuelve al inicio con vida 100, 0/3 y 24/24. Se puede volver a caminar y apuntar. |
| Salida en la prueba separada | E, E y disparo registran 1/3, 2/3 y 3/3 con 24, 24 y 23 cartuchos. Se reproduce la campanada, se abren las hojas y W cruza el umbral. Aparece la victoria y R reinicia. |

Para repetir la prueba de salida, usar temporalmente la escena
`t033_route.tscn` en `scenes/` como escena principal de una exportación de
prueba. Seguir la secuencia de la tabla y esperar la apertura completa.
Restablecer `res://scenes/game.tscn` y retirar el archivo temporal antes de
generar el ZIP de distribución. La escena de prueba queda fuera del ZIP.

## Control visual en escritorio

Se ejecutó el modo `capture` del [guion de T-032](../t032/compare.gd)
con la salida dirigida a una carpeta temporal, con ambos renderizadores.
Las 12 capturas nativas de Compatibility coincidieron píxel por píxel con
las referencias `pilot_*.png`. En Forward+ coincidieron nueve y la mayor
diferencia media absoluta normalizada de las otras tres fue 0.000243
o menos. En ambos, el disparo dejó al zombi con 8 puntos de vida y al
jugador con 23 cartuchos. El cruce activó la victoria.

Pasaron las 128 pruebas de GdUnit4 y los diez ciclos de `tests/check_restart.gd`
(cinco derrotas y cinco victorias). En una ventana de Forward+, Esc liberó
el ratón, el clic de recuperación mantuvo 24/24 y el siguiente dejó 23/24.

El ensayo en Chrome cubre la T-033. Las pruebas de rendimiento en tres
navegadores y dentro de itch.io siguen en T-034.
