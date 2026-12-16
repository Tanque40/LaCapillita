# CLAUDE.md — contexto permanente para agentes de IA

> Léeme completo antes de tocar cualquier archivo. Si algo aquí contradice
> lo que crees saber de Godot, gana este archivo.

## 1. Qué es este proyecto

- **Nombre:** _(por definir)_
- **Engine:** Godot 4.7
- **Lenguaje:** GDScript con **tipado estático obligatorio** (§4)
- **Idioma del código: inglés.** Documentación en español (§3)
- **Idiomas del juego: inglés y español desde el primer día** (§8)
- **Plataformas:** Windows, macOS, Linux. Consolas no están en el plan.
- **Objetivo:** juegos pequeños, terminados y publicados.

## 2. ⚠️ La trampa número uno: código viejo

La mayor parte del material que existe en internet es de Godot 3, y como 4.7 es
reciente también se cuela código de 4.0–4.3. Es el error más frecuente y más
caro. Tabla de conversión:

| Viejo (MAL) | Godot 4.7 (BIEN) |
|---|---|
| `export var health = 10` | `@export var health: int = 10` |
| `onready var x = $Node` | `@onready var x: Node = $Node` |
| `yield(get_tree(), "idle_frame")` | `await get_tree().process_frame` |
| `connect("died", self, "_on_died")` | `died.connect(_on_died)` |
| `emit_signal("died")` | `died.emit()` |
| `KinematicBody2D/3D` + `move_and_slide(vel)` | `CharacterBody2D/3D`, asignar `velocity` y llamar `move_and_slide()` sin argumentos |
| `Spatial`, `Area`, `RigidBody` | `Node3D`, `Area3D`, `RigidBody3D` |
| `instance()` | `instantiate()` |
| `PoolStringArray` | `PackedStringArray` |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` |
| `rand_range(a, b)` | `randf_range(a, b)` |

**Si no te consta que una clase o método existe en 4.7 con esa firma, dilo y
búscalo en la documentación. No lo adivines.**

## 3. Idiomas: código en inglés, documentación en español

**Todo lo que es código va en inglés.** Nombres de archivos, carpetas, escenas,
nodos, clases, variables, funciones, señales, claves de traducción, ramas de git
y mensajes de commit.

**Todo lo que es documentación va en español.** Los archivos de `docs/`, este
archivo, y los comentarios explicativos largos dentro del código.

```gdscript
# MAL
func aplicar_daño(cantidad: int) -> void:
    vida_actual -= cantidad

# BIEN — código en inglés, comentario en español
## Resta daño sin dejar que la vida baje de cero.
func apply_damage(amount: int) -> void:
    current_health = maxi(current_health - amount, 0)
```

Razón: el código en inglés se puede enseñar, publicar, pegar en un foro y
mantener sin traducir nada; además toda la API de Godot está en inglés y mezclar
los dos idiomas en una misma línea se lee horrible. Y nunca uses acentos ni ñ en
identificadores: GDScript los acepta y es una trampa que se cobra tarde.

## 4. Tipado estático, siempre

```gdscript
# MAL
func damage(amount):
    health -= amount

# BIEN
func apply_damage(amount: int) -> void:
    health = maxi(health - amount, 0)
```

Toda función declara tipos de parámetros y de retorno, incluido `-> void`. No es
burocracia: el analizador detecta errores antes de ejecutar, el autocompletado
funciona, corre más rápido, y una IA se equivoca mucho menos con los tipos
escritos.

Está configurado como **error, no como aviso** (`untyped_declaration=2`, más
`unsafe_property_access` y `unsafe_method_access`). Un script sin tipos no carga.

Consecuencia que ya nos mordió: cuando una API devuelve `Variant` —
`ProjectSettings.get_setting()`, `get_meta()`, un `Dictionary` —, **estréchalo
declarando el tipo en la asignación**, no envolviéndolo en un convertidor:

```gdscript
# MAL — int(Variant) es unsafe_call_argument, y eso aquí es un error
var level: int = int(ProjectSettings.get_setting("some/setting"))

# BIEN
var level: int = ProjectSettings.get_setting("some/setting")
```

## 5. Arquitectura: las tres reglas de Godot

### a) Señales hacia arriba, llamadas hacia abajo
Un nodo puede llamar métodos de sus **hijos**. Para comunicarse con sus
**padres** emite una señal. Nunca al revés.

```gdscript
# MAL — acopla el hijo a la estructura del árbol
get_parent().get_parent().score += 1

# BIEN
signal enemy_killed(points: int)
enemy_killed.emit(100)
```

Prohibido `get_node("../../Thing")` y las rutas absolutas del árbol. Si necesitas
una referencia externa, se pasa con `@export` o se inyecta desde fuera.

### b) Composición sobre herencia
La unidad de reutilización es la **escena**, no la clase base. Vida, hitbox,
movimiento e inventario son escenas o nodos hijos que se enchufan. Si te
encuentras escribiendo `FastArmoredFlyingEnemy`, párate.

### c) Los datos van en `Resource`, no en el código

```gdscript
class_name EnemyStats extends Resource
@export var max_health: int = 10
@export var speed: float = 120.0
```

Stats, balance y configuración en `.tres`, que es texto y por tanto revisable y
editable por una IA. Nada de números mágicos en los scripts.

## 6. Autoloads (singletons)

Como máximo tres en todo el proyecto, y cada uno justificado en
`docs/06-DECISIONS.md`. Son la forma más fácil de convertir el proyecto en una
maraña de estado global. Candidatos legítimos: gestor de escenas, audio, partida
guardada. No lo son: "utils", "constants", "el jugador".

## 7. Estructura y nombres

```
/scenes/        escenas de juego (niveles, menús)
/entities/      cada entidad en su carpeta: player/, zombie/, candle/
/components/    escenas reutilizables: health/, weapon/
/resources/     .tres de datos y las clases Resource que los definen
/ui/            escenas de interfaz
/translations/  strings.csv y los .translation generados
/autoloads/     los singletons, pocos
/tests/         pruebas de GdUnit4
/assets/        arte, audio y fuentes en bruto
/docs/          ver README.md
```

- Archivos y carpetas: `snake_case` — `zombie_grunt.tscn`, `enemy_stats.gd`
- Nodos y clases: `PascalCase` — `CharacterBody3D`, `class_name EnemyStats`
- Variables y funciones: `snake_case` — `max_health`, `apply_damage()`
- Señales: en pasado, describen lo ocurrido — `died`, `health_changed`
- Booleanos: `is_alive`, `can_jump`
- Privado por convención: `_leading_underscore`
- Claves de traducción: `SCREAMING_SNAKE_CASE` con prefijo de área (§8)

Un script por escena, con el mismo nombre que la escena.

## 8. Internacionalización — inglés y español desde el día uno

Retrofitear i18n al final cuesta días. Hacerlo desde el principio cuesta minutos,
así que se hace desde el principio, incluso en un prototipo.

**Regla absoluta: ninguna cadena visible para el jugador se escribe literal**, ni
en el código ni en el inspector. Siempre una clave.

`translations/strings.csv`:

```csv
keys,en,es
HUD_AMMO,Ammo,Munición
HUD_WAVE,Wave %d,Oleada %d
MSG_WAVE_INCOMING,Wave incoming,Viene una oleada
UI_RESTART,Press R to restart,Pulsa R para reiniciar
```

- Godot importa el CSV solo y genera un `.translation` por idioma. Se registran
  en **Project Settings → Localization → Translations**.
- En código: `tr("HUD_AMMO")`, y con formato `tr("HUD_WAVE") % [wave_number]`.
- Los nodos `Control` (Label, Button) **se traducen solos** si su propiedad
  `text` contiene la clave. Aprovéchalo: en el inspector escribe `HUD_AMMO`, no
  `Munición`.
- Cambiar idioma en ejecución: `TranslationServer.set_locale("es")`.

Trampas que ya conocemos:
- Las claves distinguen mayúsculas: `HUD_AMMO` y `hud_ammo` son distintas.
- Si un texto lleva comas o comillas, va entre comillas dobles en el CSV.
- Godot **no maneja pluralización**: si necesitas singular y plural, son dos
  claves distintas y un `if`.
- Imágenes y audio con texto se localizan por **Remaps**, no por CSV.

Una tarea no está hecha si su texto solo existe en un idioma.

## 9. Qué NO hacer (líneas rojas)

1. **No escribas API vieja de Godot.** Ver §2. Este es el fallo más común.
2. **No inventes métodos.** Una firma casi correcta es peor que no escribir nada.
3. **No escribas identificadores en español**, ni con acentos ni con ñ.
4. **No escribas cadenas visibles literales.** Siempre clave de traducción.
5. **No dejes variables sin tipo.**
6. **No uses rutas absolutas del árbol** ni `get_parent()` encadenado.
7. **No añadas autoloads** sin registrarlo en `docs/06-DECISIONS.md`.
8. **No toques `.import`, `.godot/` ni `export_presets.cfg`** salvo que la tarea
   lo pida.
9. **No refactorices archivos que la tarea no menciona.**
10. **No uses `_process` si sirve una señal, un timer o `_physics_process`.**

## 10. Definición de "hecho"

- [ ] Sin errores ni warnings nuevos en la consola
- [ ] Hay prueba de GdUnit4, o procedimiento manual escrito en la tarea
- [ ] Se ejecutó y se vio funcionar, no solo "debería funcionar"
- [ ] El balance quedó en un `.tres`, no en el script
- [ ] Todo texto nuevo tiene clave y está en inglés **y** español
- [ ] Cualquier decisión de arquitectura nueva está en `docs/06-DECISIONS.md`

## 11. Cómo quiero que trabajes conmigo

- Si la tarea está mal especificada, **pregunta antes de escribir código**.
- Si algo del diseño no va a funcionar, dímelo entonces, no después.
- Prefiero simple y aburrido a preparado para escalar a algo que quizá nunca pase.
- Cuando propongas opciones, di cuál elegirías tú y por qué.
- No me des código que no puedas explicar línea por línea si te pregunto.
- **Trabajamos sin fechas de entrega.** Guíate por `docs/03-SCOPE.md` y los
  criterios de aceptación de `docs/04-BACKLOG.md`. Si una petición amplía el
  alcance, indícalo antes de empezar. La prioridad es terminar La Capillita.

## 12. Ventaja que hay que aprovechar

Todo en este proyecto es texto: `.tscn`, `.tres`, `.gd`, `.csv`. Puedes leer el
proyecto entero, hacer diff de cualquier cambio y reparar lo que rompas sin que
el editor esté abierto. Esa es la razón principal por la que esto está en Godot
y no en Unreal. Úsala: antes de proponer un cambio, lee los archivos reales en
vez de suponer cómo están montados.
