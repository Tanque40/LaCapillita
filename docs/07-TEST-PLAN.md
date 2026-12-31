# 07 — Verificación

> Una IA produce código **plausible**. Plausible y correcto no son lo mismo.
> Este documento es tu defensa. Sin él, el bug se descubre tres semanas después
> encima de otras cinco capas.

## El fallo número uno en Godot: código de Godot 3

Antes que cualquier otra cosa, revisa esto en todo lo que la IA escriba. La
mayor parte del material que existe en internet es de Godot 3 y se cuela
constantemente. La tabla de conversión está en `CLAUDE.md` §2.

Señales de alarma en un diff: `export var` sin `@`, `onready` sin `@`, `yield(`,
`connect("algo", self, "_metodo")`, `emit_signal(`, `KinematicBody2D`,
`instance()`, `Spatial`, `rand_range`.

Mucho de esto ni siquiera falla al cargar: falla en tiempo de ejecución, cuando
ya no recuerdas qué cambiaste.

## Las tres capas

### 1. Sin errores en la consola
Godot no compila en el sentido clásico, así que **la consola del editor es tu
compilador**. Warnings nuevos = falla. No los normalices.

Extra: con el tipado estático activado (`CLAUDE.md` §3), el analizador detecta
buena parte de los errores de tipo antes de ejecutar. Esa es la mitad de la
razón por la que tipamos.

### 2. Pruebas con GdUnit4
Para lógica pura: daño, economía, máquinas de estado, guardado, inventario.
No para "se ve bonito".

```gdscript
extends GdUnitTestSuite

func test_daño_letal_mata_una_sola_vez() -> void:
    var vida := auto_free(ComponenteVida.new())
    vida.vida_maxima = 10
    var espia := monitor_signals(vida)
    vida.aplicar_daño(15)
    vida.aplicar_daño(5)
    await assert_signal(espia).is_emitted("murió")
    assert_int(vida.vida).is_equal(0)
```

Correr sin abrir el editor, desde la raíz del repositorio:
```bash
./run_tests.sh                       # toda la suite
./run_tests.sh tests/test_health.gd  # un archivo
```

El runner **exige `--ignoreHeadlessMode`** aunque no usemos `InputEvents`; sin
esa bandera aborta con código 103. `run_tests.sh` ya la pasa. En macOS necesita
`export GODOT="/Applications/Godot.app/Contents/MacOS/Godot"`.

Que esto funcione headless es importante: **puedo correr las pruebas yo** y
decirte si pasan, en vez de pedirte que abras el editor cada vez. Tengo Godot 4.7
instalado en el entorno de trabajo, así que cualquier cosa que sea lógica pura la
verifico sin que tú hagas nada.

Lo que **no** puedo verificar yo: que algo se sienta bien, que se vea bien, o
cualquier cosa que necesite mirar la pantalla. Eso sigue siendo tuyo.

### 3. Jugarlo
Para todo lo que se siente y no se mide. Checklist por sesión:

- [ ] Arranca sin errores en la consola
- [ ] La mecánica tocada hace lo que dice la tarea
- [ ] La mecánica **de al lado** sigue funcionando (regresión)
- [ ] No hay caída de FPS perceptible
- [ ] Nada quedó hardcodeado que debiera estar en un `.tres`

## Qué verificar siempre que la IA toque algo

1. **Lee el diff completo.** En Godot es todo texto, incluidas las escenas: no
   tienes excusa. Si el diff es demasiado grande para leerlo, la tarea era
   demasiado grande. Rechaza y parte.
2. **Busca API de Godot 3.** Ver arriba.
3. **Busca variables sin tipo.**
4. **Busca rutas del árbol de nodos** tipo `get_node("../../")`.
5. **Busca números mágicos.** Deberían estar en un `.tres`.
6. **Pide que te explique una decisión al azar.** Si la explicación es vaga, el
   código probablemente también.

## Antes de publicar

- [ ] Corre en la laptop con RTX 2060 a 60 fps
- [ ] La build exportada arranca en una máquina sin Godot instalado
- [ ] Todas las licencias de assets están en `05-ASSETS.md`
- [ ] Alguien que no seas tú lo jugó entero sin que le explicaras nada

## T-023 — Balance y partida completa

[Partida y metodología](validation/t023/README.md) · [Ensayos](validation/t023/trials.csv)

- [x] Resolver B-003 y repetir las oleadas 5, 6 y 7 con fallos de puntería.
- [x] Comprobar el ritmo inicial, los impactos y la mira sobre fondos claros.
      Ninguna de las 555 apariciones medidas quedó a la vista del jugador.
- [x] Ganar en los seis órdenes sin audio y salir después de la caída de cal.
- [x] Probar victoria, derrota y reinicio en español e inglés. Pasaron diez
      reinicios y las 153 pruebas de GdUnit4.
- [x] Probar navegación al coro y diez enemigos en el M5 Pro a 720p.
- [ ] Repetir con la RTX 2060 a 60 FPS. Registrar resolución, renderizador y
      tiempos de fotograma junto a T-006.
- [ ] Observar una primera partida sin pistas. Registrar tiempo, muertes,
      cómo descubre la veladora del coro, si sube al campanario, si distingue
      la mira y cuándo le falta munición. Contrastar con los cinco minutos.
      Las rutas aprendidas duraron de 12,65 a 16,53 s y el combate grabado
      hasta escapar duró 84,53 s.

## T-034 — Pruebas web en macOS

[Comparativa interactiva](validation/t034/index.html) ·
[Método, versiones y trazas](validation/t034/README.md)

Mac con M5 Pro, 24 GB, macOS 27.2.1. Godot 4.7.2 en Compatibility ajustado.
Se midieron tres escapes en español y tres en inglés por navegador en una
exportación de prueba a 1280 × 720. Con diez zombis se midieron dos muestras
de seis segundos por navegador. Los intervalos son los máximos observados.

| Navegador | FPS con 10 zombis | Llegada a la cripta | Encendido | Vista de la puerta |
|---|---:|---:|---:|---:|
| Chrome | 119,1 | 10,4 ms | 10,5 ms | 11,2 ms |
| Safari | 60,0 | 26 ms | 20 ms | 26 ms |
| Firefox | 119,6 | 14 ms | 10 ms | 17 ms |

El pico de 161 ms de T-035 no se repitió. Pasaron los 18 escapes, seis
derrotas y 24 reinicios. El audio permaneció suspendido durante la medición.
En el ZIP jugable se verificaron por separado el sonido al disparar, el
ratón, la pantalla completa y la recaptura tras volver de otra pestaña.

**Seguimiento en Safari.** El aviso de arranque se reprodujo también en los
controles sin Godot. En privado los siete arranques quedaron limpios. El HTML
estático sin scripts mostró un error de sintaxis en la ventana normal.
En [dos series con sonido](validation/t034/restart/README.md) se midieron ocho
reinicios sin duplicación ni sonido residual. La primera carga de Safari de
la comparativa original se excluyó por falta de visibilidad.

**Decisión provisional.** Aplazar la publicación web hasta completar T-023
y probar la página privada de itch.io. Repetir allí el arranque y el sonido.

## Bugs

| ID | Pasos para reproducir | Esperado | Real | Estado |
|---|---|---|---|---|
| B-001 | Caminar cambiando de dirección mirando en diagonal respecto a los ejes del mundo | Aceleración igual en toda dirección | Hasta 41% más aceleración en diagonal; tirones al cambiar de sentido | **cerrado** 2026-09-24 — la velocidad se acercaba a la deseada eje por eje en vez de como vector. Cubierto por `test_acceleration_does_not_depend_on_facing` |
| B-002 | Caminar sobre suelo de `CSGBox3D` con `use_collision` | Deslizamiento limpio | Enganches contra los bordes de los triángulos | **cerrado** 2026-09-24 — CSG genera colisión cóncava (trimesh). Sustituida por `BoxShape3D` |
| B-003 | Fallar un tiro en la quinta oleada o intentar abatir 14 zombis en la sexta | Poder seguir combatiendo sin recarga manual | Con 24 cartuchos, quedarse a cero impedía acabar la oleada y recibir la siguiente reserva | **Cerrado** en T-023. Presupuesto por oleada y dos cartuchos tras 3 s en cero. Cubierto por `test_waves.gd` y [la prueba de tiro](validation/t023/range.gd) |

## Lección que vale para todo el juego

**No uses colisión de CSG en nada que se pise.** `use_collision` genera una malla
cóncava y una cápsula se engancha en los bordes de los triángulos; es un problema
conocido y documentado de `CharacterBody3D`. CSG sirve para tantear formas; la
colisión definitiva va en primitivas (`BoxShape3D`, `CylinderShape3D`) o en una
malla convexa. Esto aplica directo a la capilla de T-003.
