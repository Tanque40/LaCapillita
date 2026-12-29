# T-032 · Cal y tinta en Forward+ y Compatibility

**Decisión.** Avanzar a T-033 para probar la exportación web. Conservar
Forward+ en escritorio. Antes de evaluar el arte en navegador, llevar a la
variante web el ajuste de color y luz y la corrección del fogonazo. La
decisión de publicar en itch.io sigue pendiente de T-034.

[Abrir el comparador local](index.html) · [Código para repetir la prueba](compare.gd)

Abrir `index.html` desde la carpeta local con los PNG de Git LFS disponibles.
El control central permite mover la división con el ratón o con las flechas.
El menú permite comparar también la prueba ajustada con cada renderizador.

## Vistas de la escena

Se usó `scenes/game.tscn` en Godot 4.7.2, Apple M5 Pro, 1280 × 720.
Las columnas comparan las mismas doce vistas. Cada enlace doble muestra
primero las tres veladoras apagadas y después las tres encendidas.

| Vista | Forward+ · Metal | Compatibility · OpenGL 4.1 | Ensayo en Compatibility |
|---|---|---|---|
| Entrada | [Antes](forward_plus_entry_off.png) · [Después](forward_plus_entry_on.png) | [Antes](gl_compatibility_entry_off.png) · [Después](gl_compatibility_entry_on.png) | [Antes](pilot_entry_off.png) · [Después](pilot_entry_on.png) |
| Coro | [Antes](forward_plus_loft_off.png) · [Después](forward_plus_loft_on.png) | [Antes](gl_compatibility_loft_off.png) · [Después](gl_compatibility_loft_on.png) | [Antes](pilot_loft_off.png) · [Después](pilot_loft_on.png) |
| Cripta | [Antes](forward_plus_crypt_off.png) · [Después](forward_plus_crypt_on.png) | [Antes](gl_compatibility_crypt_off.png) · [Después](gl_compatibility_crypt_on.png) | [Antes](pilot_crypt_off.png) · [Después](pilot_crypt_on.png) |
| Altar | [Antes](forward_plus_altar_off.png) · [Después](forward_plus_altar_on.png) | [Antes](gl_compatibility_altar_off.png) · [Después](gl_compatibility_altar_on.png) | [Antes](pilot_altar_off.png) · [Después](pilot_altar_on.png) |
| Salida | [Cerrada](forward_plus_exit_off.png) · [Abierta](forward_plus_exit_on.png) | [Cerrada](gl_compatibility_exit_off.png) · [Abierta](gl_compatibility_exit_on.png) | [Cerrada](pilot_exit_off.png) · [Abierta](pilot_exit_on.png) |
| Campesino | [Ojos](forward_plus_eyes.png) · [Impacto](forward_plus_impact.png) | [Ojos](gl_compatibility_eyes.png) · [Impacto](gl_compatibility_impact.png) | [Ojos](pilot_eyes.png) · [Impacto](pilot_impact.png) |

### Qué afecta a la partida

- **Entrada y coro.** Las franjas de sol y las sombras de las vigas conservan
  su forma. Compatibility oscurece el lado izquierdo de la nave. La camisa
  del campesino se confunde con el zócalo y las botas con el suelo. Cuesta
  distinguirlo antes de que entre en una franja de luz.
- **Cripta y altar.** Se reconoce la llama y se puede distinguir qué veladora
  está encendida. Se pierde parte del borgoña del vaso y del detalle de las
  flores. Las juntas del piso y las siluetas sobre la cal ganan contraste.
- **Mirada y disparo.** Se ven el punto dorado y las partículas en ambos
  renderizadores. En Compatibility apenas se ven el iris y las ojeras. Con el
  arma en reposo aparece un rectángulo naranja en la boca del cañón en varias
  vistas. Se reprodujo incluso con `heat = 0` y desapareció al ocultar el
  plano del fogonazo. Puede confundirse con una llama cerca de una veladora.
- **Salida.** Se ven el giro completo, la luz del umbral y el mensaje de
  escape una vez abierta la puerta. El cielo del fondo queda más saturado.
  Se comprobó el paso a victoria en las tres variantes. Un tiro dejó 23
  cartuchos y 8 de 20 puntos de vida al zombi en las tres ejecuciones.
- **Consola de Godot.** Sin errores de compilación de sombreadores en las
  capturas ni en las muestras de rendimiento. En una ejecución inicial con
  reloj fijo quedaban tres WAV activos al cerrar. El guion ahora da tiempo
  al dispositivo de audio para liberarlos. Las corridas finales terminaron
  sin esos avisos.

### Ensayo de ajuste, solo en memoria

En `compare.gd`, la opción `pilot` usa Compatibility. Se conserva la misma
cámara. Los cambios desaparecen al terminar el proceso.

1. Aplicar una aproximación de curva de color mediante raíz cuadrada de
   albedo y emisión no negativos en cal, pigmento, esmalte, campesino y
   escopeta. La luz ambiental pasa de 0.48 a 0.54 y el sol de 2.65 a 1.30.
2. En el plano aditivo de la escopeta, multiplicar el color por la intensidad
   y la máscara del destello, con alfa igual a uno. En reposo su aporte queda
   en cero. Se conservan las puntas del fogonazo al disparar.
3. Afinar después el naranja del piso, el cielo al fondo de la puerta y la
   saturación de las chispas. Revisar la curva por material cuando se pruebe
   Web. Los reemplazos de texto de este guion sirven para comparar y dependen
   del código de los sombreadores de esta revisión.

Como control cuantitativo, la diferencia absoluta media por canal frente a
Forward+ bajó de **13.19 % a 2.45 %** del rango de color. Se promediaron las
doce parejas de imágenes completas con `magick compare -metric MAE`, tomando
el valor normalizado entre paréntesis. Incluye el HUD. Esta cifra mide la
diferencia entre píxeles y se complementa con la revisión visual.

## Rendimiento con diez zombis

Tres procesos por renderizador en orden F, C, C, F, F, C. Sin sincronización
vertical, con el límite de 120 FPS usado en T-006. Cada prueba calienta el
modelo, coloca diez zombis en dos columnas frente al jugador y deja que lo
persigan y ataquen durante seis segundos. La vida se aumentó solo para la
medición. Se desactivaron las oleadas automáticas y el audio usó Dummy.
Cada cuadro medido tuvo su señal de dibujo y los diez zombis seguían vivos.
No se guardaron imágenes durante la medición.

| Renderizador | FPS por corrida | FPS globales | P95 del cuadro | Cuadros de más de 16.67 ms |
|---|---|---:|---:|---:|
| Forward+ | [120.00](forward_plus_1.csv) · [119.87](forward_plus_2.csv) · [119.92](forward_plus_3.csv) | 119.93 | 9.39 ms | 3 / 2160 |
| Compatibility | [120.16](gl_compatibility_1.csv) · [120.06](gl_compatibility_2.csv) · [120.03](gl_compatibility_3.csv) | 120.08 | 9.97 ms | 5 / 2163 |

Los CSV miden microsegundos entre cuadros. Los FPS globales se obtienen al
dividir el total de cuadros entre los segundos acumulados. El P95 es el
tiempo que no superó el 95 % de los cuadros. Las pequeñas diferencias
alrededor del límite dependen del intervalo de medición. Ambos llegaron
al tope y esta prueba no identifica cuál tendría mayor margen sin límite.
Las corridas exploratorias sin límite variaron mucho entre procesos y se
dejaron fuera de la tabla. No se midieron los FPS del ensayo de color.
La prueba es local. Quedan abiertas la medición en Windows y las de navegador.

## Repetir desde la raíz del proyecto

Para repetir el ensayo histórico usa el código de la T-032 (commit local
`2c18801`). Desde la [T-033](../t033/README.md) la ejecución normal de
Compatibility ya incluye los ajustes del ensayo. El modo `pilot` volvería
a aplicar la curva de color y las capturas reemplazarían las referencias.

Con Godot 4.7.2 y los recursos importados, definir `GODOT` con la ruta del
ejecutable. Los comandos reemplazan las capturas y los CSV de esta carpeta.
Los parámetros de arranque dejan intacto `project.godot`.

```bash
compare_chapel() {
    local method="$1"
    shift
    "$GODOT" --path . --rendering-method "$method" --resolution 1280x720 \
        --audio-driver Dummy --disable-vsync --max-fps 120 --disable-render-loop \
        --script res://docs/validation/t032/compare.gd "$@"
}

compare_chapel forward_plus --fixed-fps 60 -- capture
compare_chapel gl_compatibility --fixed-fps 60 -- capture
compare_chapel gl_compatibility --fixed-fps 60 -- pilot

compare_chapel forward_plus -- bench 1
compare_chapel gl_compatibility -- bench 1
compare_chapel gl_compatibility -- bench 2
compare_chapel forward_plus -- bench 2
compare_chapel forward_plus -- bench 3
compare_chapel gl_compatibility -- bench 3
```

Las líneas `VIEW` permiten contrastar las transformaciones de cámara entre
ejecuciones. El campo de visión es de 75° y baja a 26° para los ojos y el
impacto. Se congela la postura de reposo para comparar el mismo encuadre.
Para separar iluminación y jugabilidad, el guion enciende las tres veladoras
por código y luego comprueba la apertura, el disparo real y el cruce de salida.
El juego conserva sus interacciones habituales.
