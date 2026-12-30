# T-034 · Chrome, Safari y Firefox en macOS

[Comparativa interactiva](index.html) · [Plan de verificación](../../07-TEST-PLAN.md)

Mac con Apple M5 Pro y 24 GB de memoria, macOS 27.2.1. Se usaron los
navegadores de escritorio en ventanas privadas para medir rendimiento.
Los controles de Safari se repitieron también en una ventana normal. Godot 4.7.2, WebGL 2,
Compatibility ajustado y un hilo. Se probó un navegador a la vez.

## Resultados locales

| Navegador | Carga inicial | Recarga | FPS con 10 zombis | Llegada a la cripta | Encendido | Vista de la puerta |
|---|---:|---:|---:|---:|---:|---:|
| Chrome 158.0.8127.109 | 9,99 s | 1,55 s | 119,1 | 10,4 ms | 10,5 ms | 11,2 ms |
| Safari 27.2 | Excluida | 1,68 s | 60,0 | 26 ms | 20 ms | 26 ms |
| Firefox 162.0.2 | 11,52 s | 1,54 s | 119,6 | 14 ms | 10 ms | 17 ms |

Las últimas tres columnas muestran el mayor intervalo de seis recorridos
por navegador. No se repitió el [pico de 161 ms](../t035/README.md).
La primera activación en Safari tardó como máximo 20 ms en ambas series.
No hubo errores registrados ni enlaces de programas WebGL desde el inicio
hasta la tercera victoria. En cada serie se observaron dos enlaces al preparar
la horda. Ningún cuadro medido con diez zombis superó 33,3 ms.

Se completaron 18 victorias, seis derrotas y 24 reinicios en total.
La diferencia de 0,5 FPS entre Chrome y Firefox es pequeña respecto a la
variación entre muestras. Safari mantuvo una cadencia próxima a 60 FPS.

### Controles y sonido

En los tres navegadores el clic capturó el ratón, se detectó señal de audio
tras disparar y F permitió entrar y salir de pantalla completa. Tras cambiar
de pestaña se recuperó el control con otro clic. El [registro](controls.json)
incluye una sesión de Chrome, dos de Firefox y tres de Safari, en ese orden.
Cada evento lleva el tiempo transcurrido en ms desde la navegación. En eventos
de puntero y pantalla, los dos valores indican captura y pantalla completa.
El medidor solo detecta la primera señal superior a 0,001. Falta descartar
duplicación de sonidos después de reiniciar.

En la ventana privada de Safari se interrumpió el foco durante la comprobación
de controles. En dos arranques en ventana normal se registró `Script error.`.
En la repetición ocurrió a los 2252 ms, antes del primer clic, sin archivo
ni línea identificables. El juego respondió y hubo sonido en ambos intentos.
No se pudo determinar la causa. Conviene comparar con la consola abierta en
el ZIP sin observador y en la página privada de itch.io antes de publicar.

## Método

- **Controles.** Se descomprimió el mismo ZIP de la T-035 para los tres.
  El servidor inserta un observador en el HTML al entregarlo. Se mantienen
  el PCK, el WASM y la configuración de la versión jugable. Esta pasada
  usa el tamaño de la ventana y se excluye de las cifras de rendimiento.
- **Medición.** Una exportación de prueba independiente usa la misma
  escena del juego a 1280 × 720, aplaza las oleadas y automatiza las acciones
  para repetir la ruta de la T-035. La entrada de ratón se comprueba aparte.
  El navegador mantuvo el contexto de audio suspendido en los recorridos
  automáticos. Se comprobó en Godot que la campanada se activó.
- **Recorrido.** La primera serie usa español y la recarga inglés. Cada una
  empieza en una página nueva y contiene tres partidas consecutivas. Se
  verifica el daño de un disparo, la interacción con el altar y la cripta,
  el disparo a la colgante, la munición, la apertura, el cruce y la victoria.
  Después de cada resultado se reinicia mediante la acción de R.
- **Cripta.** El intervalo entre llamadas de `requestAnimationFrame` se
  asigna a la fase en la que termina. `view1` empieza al colocar la cámara
  en la cripta. Unos 750 ms después, `light1` activa E y mide hasta la
  siguiente vista, unos 550 ms. Se conservan ambas cifras para distinguir
  el cambio de cámara del encendido. Se comprueban los cambios de visibilidad
  y las llamadas a `linkProgram` durante la prueba.
- **Diez zombis.** Tras la tercera victoria se usa la formación de T-032
  con semilla 3201 y vida temporal de 10 000 para el jugador. Se dejan pasar
  tres cuadros y se miden seis segundos entre señales `frame_post_draw` de
  Godot. Los diez deben seguir vivos y el jugador debe haber recibido daño.
  Se reduce su vida a uno para que el siguiente golpe produzca la derrota.
  Se comprueba que el reinicio devuelve vida 100, munición 24/24, cero
  veladoras, puerta cerrada y pantalla de fin oculta.
- **Lectura.** Los FPS son cuadros dibujados divididos entre segundos medidos.
  El promedio por navegador combina ambas muestras antes de dividir. P95
  usa el rango superior más próximo del 95 % de los intervalos. La cadencia
  de presentación depende del navegador y la pantalla. La prueba mide esta
  configuración concreta y no estima la capacidad máxima de la GPU.
- **Carga.** Desde la navegación hasta que la escena de prueba termina
  la precarga. HTTP local con `no-store`. Las cachés del sistema y de GPU
  se conservaron. Una sola medición por carga no permite atribuir diferencias
  al idioma. La primera carga de Safari estuvo en segundo plano antes de
  comenzar a jugar y se excluye de esta métrica.

## Repetición

Desde la raíz del repositorio con el preset Web y las plantillas de
Godot instaladas. La exportación de medición cambia temporalmente la escena
principal y la restaura al salir. No exportar a la vez desde el editor.

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
./web/export.sh
qa="$(mktemp -d)"
mkdir -p "$qa/dist/play"
unzip -q build/la-capillita-web.zip -d "$qa/dist/play"
python3 docs/validation/t035/export_probe.py "$qa/dist/test" docs/validation/t034
python3 docs/validation/t034/serve.py "$qa/dist"
```

Abrir [la medición](http://127.0.0.1:18734/test/?pair) y mantenerla visible
hasta que el título indique «T034 · OK» tras la recarga automática. Probar
la [versión jugable](http://127.0.0.1:18734/play/) aparte. Los registros
quedan en `$qa/results`. Detener el servidor con Ctrl+C al terminar.
El directorio de validación está excluido del ZIP por `.gdignore`.

Se incluyen las seis trazas completas de rendimiento. Para comprobar las
victorias, las derrotas, los reinicios y recalcular las cifras, ejecutar
`python3 docs/validation/t034/metrics.py`. El ZIP usado tenía SHA-256
`466163ae9097619851837d8af24ac550fc5d6a9f7c9048126a86408d3feb58f3`.
