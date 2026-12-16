# 02 — Diseño técnico

> Este es el documento que más rendimiento te da con una IA. Sin él, cada
> sesión reinventa la arquitectura y acabas con cinco formas de hacer lo mismo.

## Hardware

| | Mac (principal) | Windows (secundaria) |
|---|---|---|
| CPU | M5 Pro (18 núcleos) | Ryzen 9 serie 4000 (Zen 2, 8c/16t, 2020) |
| GPU | GPU M5 Pro, ray tracing por hardware, mesh shading | RTX 2060 mobile, ~6 GB VRAM |
| Memoria | 24 GB unificada | 6 GB VRAM + RAM del sistema |
| Rol | Desarrollo diario | Probar builds de Windows y spec mínima |

Con Godot esto deja de ser un problema: el editor arranca en segundos y el
proyecto cabe holgado en cualquiera de las dos. **La restricción que queda no
es el hardware, es tu tiempo.** Diseña contra esa.

La laptop sigue siendo útil como banco de pruebas: si corre ahí, corre en la
máquina de casi cualquiera. Prueba en ella al validar la navegación y antes de publicar.

## Objetivo técnico — juego #1 "Capilla"

- **3D**, primera persona, una sola habitación interior.
- **Renderizador: `Forward+`.** Decidido. Es el que usarás en el juego #2 y no
  vale la pena aprender dos.
- **Estilo: low-poly tipo PS1.** Texturas de 128 px o menos, filtrado nearest,
  pocos polígonos, niebla para cerrar la distancia de visión. Barato, atmosférico
  y no exige nada a ninguna de las dos máquinas.
- **FPS objetivo:** 60 estables en la laptop con RTX 2060.
- **Tamaño de build:** por debajo de 100 MB.

## Arquitectura — juego #1

Las reglas base están en `CLAUDE.md` §4 y no se repiten: señales hacia arriba,
llamadas hacia abajo, composición sobre herencia, datos en `Resource`.

### Escenas

| Escena | Nodo raíz | Responsabilidad única |
|---|---|---|
| `entities/player/player.tscn` | `CharacterBody3D` | Moverse, apuntar e interactuar |
| `entities/zombie/zombie.tscn` | `CharacterBody3D` | Perseguir al objetivo y golpear al contacto |
| `entities/candle/candle.tscn` | `Area3D` | Encenderse al interactuar y avisar |
| `entities/exit_door/exit_door.tscn` | `Node3D` | Animar la salida, desbloquear el paso y detectar al jugador |
| `scenes/chapel.tscn` | `Node3D` | Mapa con la puerta bajo el coro |
| `scenes/game.tscn` | `Node` | Orquesta oleadas, las veladoras y el fin de partida |
| `ui/hud.tscn` | `Control` | Mostrar vida, munición, oleada, progreso e indicación de interacción |
| `ui/end_screen.tscn` | `Control` | Mostrar victoria o derrota y solicitar un reinicio con la partida en pausa |

### Componentes reutilizables

| Componente | Expone | Emite |
|---|---|---|
| `components/health/` | `max_health: int`, `apply_damage(n: int)` | `health_changed(current, max)`, `died` |
| `components/weapon/` | `damage: int`, `magazine: int`, `fire()`, `reload()` | `fired`, `ammo_changed`, `reloading` |

Los dos se reutilizan enteros en el juego #2. Por eso son componentes y no código
metido dentro del jugador.

### Autoloads

**Cero.** Este juego no necesita ninguno. Si crees que sí, es que un nodo está
mal colocado en el árbol.

### Recursos de datos

| Qué | Clase | Archivo |
|---|---|---|
| Config de oleadas | `WaveConfig` | `resources/waves.tres` |
| Stats del zombi | `EnemyStats` | `resources/zombie.tres` |
| Stats de la escopeta | `WeaponStats` | `resources/shotgun.tres` |

Nada de números de balance dentro de los `.gd`.

### Navegación

`NavigationRegion3D` en la escena de la capilla (`chapel.tscn`), malla horneada desde el editor.
Cada zombi lleva un `NavigationAgent3D` con `target_position` apuntando al
jugador, actualizado por un `Timer` de ~0.2 s, **no en `_process`**. Actualizar
la ruta cada frame es el error clásico y se nota con diez enemigos en pantalla.

### Veladoras

El jugador consulta `InteractionRay` una vez por paso de física. La capa 4
(`interactables`) contiene las veladoras. Las paredes, la bandeja del soporte
y los zombis pueden tapar la vista. El altar y la cripta conservan la acción
`interact` (E) y el alcance inicial de 2 m. Solo estas veladoras muestran E.

La colgante usa `requires_shot`. Se enciende al confirmar un disparo con el
centro de la mira sobre ella. Si el contador estaba en cero, una pulsación
nueva produce una chispa exclusiva del objetivo. La pista de ubicación solo
aparece si queda pendiente la colgante. Cada instancia emite `lit(index)`
una vez y `WinCondition` cuenta los índices sin imponer un orden.

### Disparo

Raycast desde la cámara con `PhysicsRayQueryParameters3D`, no un `RayCast3D`
hijo del arma: quieres que dispare a donde mira la mira, no a donde apunta el
modelo. La escopeta son varios rayos con dispersión aleatoria.

## Localización

Inglés y español desde la primera tarea (ADR-006, `CLAUDE.md` §8).

- `translations/strings.csv` con cabecera `keys,en,es`.
- Registrado en Project Settings → Localization → Translations.
- Los `Control` se traducen solos: en el inspector va la clave, no el texto.
- Prefijos de clave por área: `HUD_`, `UI_`, `MSG_`.
- Antes de dar por hecha cualquier tarea con texto, se juega en los dos idiomas.

## Guardado
- Qué se guarda:
- Cuándo:
- Mecanismo: `ConfigFile` (sencillo, texto) o `Resource` serializado
- Ruta: `user://`

## Input
Define **acciones** en el mapa de entrada del proyecto, nunca teclas sueltas en
el código. `Input.is_action_pressed("saltar")`, no `KEY_SPACE`.

Acciones previstas:

## Addons
| Addon | Para qué | ADR |
|---|---|---|
| GdUnit4 | Pruebas | — |

Por defecto: casi ninguno. Cada uno es deuda.

## Riesgos técnicos

| Riesgo | Probabilidad | Mitigación | Cuándo lo pruebo |
|---|---|---|---|
| | | | |
