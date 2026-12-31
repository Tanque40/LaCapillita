# 04 — Backlog de La Capillita v1.0

**43 tareas · 30 hechas · 6 en validación · 0 en curso · 7 pendientes.**

Trabajamos sin fechas de entrega. El objetivo es que alguien pueda completar la
partida sin ayuda y descargar el juego gratis en itch.io. El [alcance](03-SCOPE.md)
define qué entra en esta versión. Las horas registradas son referencias de
esfuerzo y se conservan para aprender de las estimaciones anteriores.

**Siguiente paso en Godot** — T-038, identificar la lápida de la cripta del
[recorrido aprobado](08-RECORRIDO.md). Siguen abiertas las escuchas de
T-022 y T-029 y la prueba de T-006 en la laptop con Windows.

## Estado y orden de trabajo

| Fase | ID | Tarea | Estado |
|---|---|---|---|
| Base | T-001 | Montar el proyecto, pruebas y traducciones | Hecha |
| Base | T-002 | Controlador en primera persona | Hecha |
| Base | T-003 | Geometría y navegación de la capilla | Hecha |
| Base | T-004 | Componente de vida | Hecha |
| Supervivencia | T-005 | Escopeta y munición | Hecha |
| Supervivencia | T-006 | Persecución de los zombis | En validación · falta RTX 2060 |
| Supervivencia | T-007 | Ataque del zombi | Hecha |
| Supervivencia | T-008 | Muerte del zombi | Hecha |
| Supervivencia | T-009 | Oleadas progresivas | Hecha |
| Supervivencia | T-010 | HUD bilingüe y mira | Hecha |
| Supervivencia | T-024 | Dispersión y movimiento orgánico de la horda | Hecha |
| Partida completa | T-011 | Morir y reiniciar | Hecha |
| Partida completa | T-012 | Tres veladoras interactivas | Hecha |
| Partida completa | T-013 | Puerta y victoria | Hecha |
| Partida completa | T-025 | Veladora colgante frente al coro | Hecha |
| Arte | T-016 | Dirección artística y paleta | Hecha |
| Arte | T-017 | Modelo y texturas del zombi | Hecha |
| Web | T-032 | Comparar Compatibility con Forward+ en la capilla | Hecha |
| Arte | T-018 | Esqueleto y animaciones del zombi | Hecha |
| Arte | T-019 | Modelo visual de la escopeta en primera persona | Hecha |
| Arte | T-020 | Materiales y decoración de la capilla | Hecha |
| Narrativa ambiental | T-026 | Componer tres vitrales narrativos | Hecha |
| Narrativa ambiental | T-027 | Revelar una pintura bajo la cal de la cripta | Hecha |
| Narrativa ambiental | T-028 | Colocar el exvoto de los Ortega | Hecha |
| Arte | T-021 | Iluminación y atmósfera | En validación · falta RTX 2060 |
| Efectos y sonido | T-014 | Respuesta visual y sonora de las acciones | Hecha |
| Efectos y sonido | T-022 | Sonido ambiental | En validación · falta escucha física |
| Narrativa ambiental | T-029 | Hacer que la veladora silencie los golpes de la cripta | En validación · falta escucha física |
| Narrativa ambiental | T-030 | Esconder una cuarta campanada bajo la capilla | Hecha |
| Narrativa ambiental | T-031 | Hacer que otras campanas respondan al escapar | Hecha |
| Web | T-033 | Preparar la exportación web y los controles del navegador | Hecha |
| Web | T-035 | Preparar efectos para evitar tirones en Web | Hecha |
| El último repique | T-036 | Separar el encendido, el repique y la victoria | Hecha |
| El último repique | T-037 | Romper dos sellos en el retablo | Hecha |
| El último repique | T-038 | Identificar la lápida que golpea en la cripta | Pendiente |
| El último repique | T-039 | Liberar la veladora colgante desde el coro | Pendiente |
| El último repique | T-040 | Tocar la campana y escapar de la torre | Pendiente |
| El último repique | T-041 | Revelar la marca de la campana bajo la cal | Pendiente |
| El último repique | T-042 | Conservar la cuarta campanada como secreto | Pendiente |
| Pruebas | T-043 | Medir la duración y validar las seis rutas | Pendiente |
| Pruebas | T-023 | Balance y pruebas completas | En validación · faltan RTX 2060 y prueba externa |
| Web | T-034 | Probar la versión web en tres navegadores y en itch.io | En validación |
| Publicación | T-015 | Exportar y publicar en itch.io | Pendiente |

## Criterios y registro técnico

Las fichas conservan el orden numérico. Las horas personales anotadas por
Bruno fueron 0 h en T-001, 1 h en T-002 y 0 h en T-004 y T-005. El resto
queda sin medición. Código en inglés, documentación en español y textos del
juego en ambos idiomas.

---

### T-001 — Montar el proyecto · 4 h · ✅ HECHA
**Archivos:** esqueleto completo, `.gitignore`, `addons/gdUnit4/`, `translations/strings.csv`

Proyecto Godot 4.7 con las carpetas de `CLAUDE.md` §7. Git inicializado. GdUnit4
instalado. **Localización montada desde ya**, aunque todavía no haya texto: es lo
que hace que no cueste nada después.

**Aceptación:**
- [x] `git status` limpio, `.godot/`, `reports/` y `export_presets.cfg` ignorados
- [x] `tests/test_smoke.gd` pasa con `./run_tests.sh`
- [x] Tipado estático como **error** — verificado con una sonda: un script sin
      tipos es rechazado con "Warning treated as error"
- [x] `translations/strings.csv` con cabecera `keys,en,es`
- [x] Los `.translation` generados están registrados en project.godot
- [x] `test_localization.gd` prueba que `tr()` devuelve distinto en `en` y `es`
- [x] `test_project_rules.gd` falla si alguien afloja estas reglas después

**Resultado: 6/6 pruebas pasando.** GdUnit4 v6.2.1, Godot 4.7.stable.

---

### T-002 — Controlador en primera persona · 5 h · ✅ HECHA
**Depende de:** T-001 · **Archivos:** `entities/player/player.gd`, `player.tscn`

`CharacterBody3D` con `Camera3D`, WASD, mouselook, gravedad, captura de cursor.
Acciones en el mapa de entrada, nunca teclas sueltas en el código.

**Aceptación:**
- [x] Se mueve relativo a hacia dónde mira — probado en `test_player.gd`
- [x] Cámara vertical limitada a ±89°, no da la vuelta — probado en los dos sentidos
- [x] `Esc` libera el cursor, clic lo vuelve a capturar
- [x] No atraviesa paredes — `CharacterBody3D` con cápsula y `move_and_slide()`
- [x] Todo tipado, todo en inglés
- [x] **Se siente bien.** Validado caminando, tras la ronda 1 de correcciones.

**Ronda 1 de feedback.** Reportaste tirones al cambiar de dirección
y velocidad lateral distinta a la frontal. Eran dos bugs reales, no cuestión de
ajuste: B-001 y B-002 en `07-TEST-PLAN.md`. Corregidos y con pruebas de
regresión. La física ahora corre a 120 Hz para no desajustarse con pantallas de
120 Hz.

El mapa de entrada usa `physical_keycode`, así que WASD cae en el mismo sitio
en QWERTY, AZERTY y QWERTZ. Es gratis ahora y molesto de arreglar después.

Hay un sandbox temporal en `scenes/dev_sandbox.tscn` (suelo, dos columnas y un
muro) para poder caminar antes de que exista la capilla. **T-003 lo reemplaza.**

**Cómo se prueba:** a mano. Camina 30 segundos. Si se siente resbaloso o mareado,
no está hecha. **Esto se ajusta hasta que se sienta bien antes de seguir** — si
el movimiento base está mal, todo lo demás hereda el problema.

---

### T-003 — Blockout de la capilla · 3 h · ✅ HECHA (la hizo Claude, validada por Bruno)
**Depende de:** T-002 · **Archivos:** `assets/chapel/chapel_blockout.glb`,
`assets/chapel/source/chapel_blockout.blend`, `scenes/chapel.tscn`,
`scenes/chapel_navmesh.tres`, `scenes/dev_chapel.tscn`, `tests/test_chapel.gd`

El modelo se hizo en Blender bajo la dirección de Bruno. La nave de 12 × 28 m
incluye coro de madera, nichos laterales y campanario. El recorrido por las
rampas se valida en T-006.

Lo que hay (izquierda/derecha mirando al altar, que está en −Z):
- **Nave:** pasillo central de 2 m y laterales de 2.75 m (los laterales eran de
  1.75 m y se sentían estrechos al caminarla), pilares, bancas de 2.25 m como
  cobertura baja, vigas de madera a 7.4 m,
  retablo, andamio junto al altar, cajas bajo el coro. Puerta en +Z (`door`).
- **Coro** de madera a 3.5 m sobre la entrada, con barandal de 1 m.
- **Izquierda:** bautisterio y confesionario como nichos abiertos, y el
  **campanario**: rampa en zigzag que sale al coro a 3.5 m y sube a 7 m; desde
  arriba una ventana deja caer al coro. Rampas y no escaleras porque
  `CharacterBody3D` no sube escalones solo.
- **Derecha:** cripta a nivel de la nave, con lápidas y muro de nichos. Detrás
  de las lápidas queda un pasillo de 1.4 m (era de 0.55 m y el jugador no
  cabía; `test_crypt_back_corridor_is_reachable` lo vigila).
- **Ventanas** con vitral ámbar (material `stained_glass`, con colisión para
  que no se vea ni se alcance el vacío exterior): la coral sobre la puerta a la
  altura del coro, dos a los lados de la puerta bajo el coro, y seis altas
  entre las vigas sobre los nichos — cuatro a la izquierda, dos a la derecha.
  El brillo es solo visual; no ilumina la escena.

**Aceptación:**
- [x] Colisión en todo — sufijo `-col` en cada pieza (ADR-009)
- [x] Malla de navegación horneada — `chapel_navmesh.tres`, 374 polígonos
- [x] Las columnas obligan a rodear; no es una caja vacía
- [x] Un zombi puede llegar desde la entrada a altar, cripta, bautisterio,
      confesionario, coro y campanario — 8 pruebas en `test_chapel.gd`
- [x] **Recorrible sin atascarse ni caerse por una junta.** Validado caminándola: abre
      `scenes/dev_chapel.tscn` y F6. Sube la torre hasta arriba, salta por la
      ventana al coro, entra a los tres nichos, dispara a las dianas del coro y
      del andamio.

**Para re-hornear la navmesh** tras cambiar el `.glb`: abre `chapel.tscn`,
selecciona `NavigationRegion3D` → *Bake NavigationMesh*. Se guarda sola en
`chapel_navmesh.tres`.

**Conocido y aceptado:** la navmesh también cubre los techos por fuera y el
suelo exterior. Son islas que nadie alcanza; no molestan mientras los spawns de
zombis se coloquen dentro.

---

### T-004 — Componente de vida · 2 h · ✅ HECHA (la hizo Claude)
**Depende de:** T-001 · **Archivos:** `components/health/health.gd`, `.tscn`, `tests/test_health.gd`

**Aceptación:**
- [x] `apply_damage(amount: int) -> void` nunca deja la vida bajo 0
- [x] Emite `health_changed(current_health: int, maximum: int)` en cada cambio
- [x] Emite `died` exactamente una vez, aunque lleguen dos golpes letales seguidos
- [x] 9 pruebas, y se comprobó que la de "muere una sola vez" **falla** si se
      quita la guarda — no es decorativa

Extras que pedían T-007 y T-011 y salían casi gratis: `is_alive()` y `reset()`.

Nota de API: **GdUnit4 v6.2.1 no tiene aserción de conteo de señales.** Solo
`is_emitted` / `is_not_emitted`. Donde importa cuántas veces se emitió algo, se
conecta una lambda y se cuenta a mano.

**Cómo se prueba:** `godot --headless --path . -s addons/gdUnit4/bin/GdUnitCmdTool.gd -a tests/test_health.gd`

---

### T-005 — Escopeta · 4 h · ✅ HECHA (validada por Bruno tras el arreglo de node_paths; ver T-009)
**Depende de:** T-002, T-004 · **Archivos:** `components/weapon/weapon.gd`, `resources/shotgun.tres`, `tests/test_weapon.gd`

Raycast desde la cámara (ver `02-TDD.md`), varios rayos con dispersión, cadencia,
munición. Stats en el `.tres`.

**Aceptación:**
- [x] 6 rayos con dispersión aleatoria dentro de un cono configurable — probado
      con 200 perdigones, ninguno sale del cono
- [x] Cada impacto sobre algo con `health` le aplica daño — prueba de integración
      que dispara contra un cuerpo físico real y comprueba la vida resultante
- [x] No dispara con cargador vacío ni más rápido que la cadencia
- [x] Ningún número de balance en el `.gd`: todo en `resources/shotgun.tres`
- [x] 14 pruebas en total
La valoración de la respuesta visual y sonora se recoge en T-014 y T-023.

El reparto de perdigones usa `sqrt(aleatorio)` para el radio. Sin eso se
apelotonan en el centro del cono, porque un disco tiene más área cuanto más
lejos del centro; con sqrt quedan parejos, que es lo que se espera de una
escopeta. Hay prueba de que no salen todos iguales.

`entities/test_target/` es andamiaje del sandbox: cubos que se ponen rojos al
recibir daño y desaparecen al morir, solo para poder verificar el arma a mano.
**Se borraron en T-008**: ahora se valida disparándole a los zombis.

La recarga queda fuera del alcance. El modelo y su animación corresponden a T-019.

---

### T-006 — Zombi que navega · 5 h · EN VALIDACIÓN · falta RTX 2060
**Depende de:** T-003 · **Archivos:** `entities/zombie/zombie.gd`, `.tscn`,
`resources/enemy_stats.gd`, `resources/zombie.tres`, `tests/test_zombie.gd`

`CharacterBody3D` con `NavigationAgent3D`. `target_position` se actualiza con un
`Timer` (`stats.repath_seconds`, 0.2 s), **no en `_process`**. El objetivo se
inyecta con `@export var target`; nadie lo busca en el árbol.

**Aceptación:**
- [x] Rodea las columnas en vez de empotrarse — `test_goes_around_a_pillar`
- [x] Diez a la vez no se atoran — `test_a_horde_reaches_the_loft`
- [x] Sube la torre hasta el coro — `test_climbs_the_tower_to_the_loft`. Era el
      riesgo del campanario; pasa estable en ~6 s
- [x] La ruta se recalcula por timer, verificable leyendo el script — y una
      prueba falla si alguien añade `_process`
- [x] Velocidad (3 m/s), vida (20), intervalo de ruta y separación salen de
      `zombie.tres`
- [x] Persecución revisada en una ventana de Godot 4.7.2 con diez zombis.
- [ ] Confirmar 60 FPS sostenidos en la laptop Windows con RTX 2060. Ejecutar
      `scenes/dev_chapel.tscn`, recorrer la nave y subir al coro con los diez
      zombis activos. Registrar resolución, FPS y caídas en el monitor de Godot.

**Prueba gráfica en Mac** — M5 Pro, Forward+ con Metal, 1280 × 720, límite
de 120 FPS y sincronización vertical desactivada. Se tomaron muestras del
contador de Godot cada segundo con los diez zombis de `dev_chapel.tscn`.

| Escenario | Resultado | FPS observados |
|---|---|---|
| Jugador en el coro desde el inicio | 10/10 a menos de 3 m al segundo 13 | 72–118 desde el segundo 2 |
| Jugador trasladado por script de la nave al coro al segundo 4 | 10/10 a menos de 3 m al segundo 14 | 48 en la primera muestra y 73–80 después |

La cámara externa mostró que la horda rodea las bancas, cambia de ruta y
atraviesa la puerta del coro. Las cápsulas se solapan parcialmente al formar
fila, pero ninguna quedó atascada. Prueba repetida con animaciones en T-018.
Las muestras del Mac no permiten certificar el rendimiento de la RTX 2060.

Lo que costó, por si vuelve a pasar:
- Con `path_desired_distance = 0.5` el zombi recortaba la esquina de la puerta
  de la torre y se empotraba en el marco.
- **Jugándolo** (Bruno): zombis atorados contra paredes y uno trabado subiendo
  la torre. Reproducido en simulación — solo 3 de 10 llegaban al coro. Tres
  causas y tres arreglos:
  1. Se taponaban empujándose entre ellos → ya no chocan entre sí (ADR-010).
  2. Las rutas rozaban las esquinas (radio de navmesh = radio del cuerpo) →
     navmesh con radio 0.5 para un cuerpo de 0.4.
  3. La navmesh queda 0.2 m sobre el suelo y el agente mide en 3D: con
     `path_desired_distance` 0.2 nunca "llegaba" a un punto y arriba de la
     rampa 1 oscilaba para siempre → `path_height_offset = 0.2` y
     `path_desired_distance = 0.25`.
  Además la torre creció: rellano 1 de 3 m (sobresale de la fachada), rellano 2
  de 2.5 m, paso al coro de 1.65 m y puerta de 2 m.
  Resultado: 10 de 10 llegan al spawn, al coro y al campanario, y con un
  objetivo que recorre toda la capilla ningún zombi se queda quieto más de
  0.2 s. `test_a_horde_reaches_the_loft` falla (5 de 10) con la configuración
  vieja.
- **Jugándolo otra vez** (Bruno): tras saltar del campanario "desaparecieron"
  zombis. No desaparecían: sin colisión entre ellos, los diez acababan en el
  mismo punto exacto (distancia 0.00 m). Arreglo: separación suave con un
  `Area3D` y `separation_speed` en `zombie.tres` (ADR-010). Ahora quedan a
  ~0.5 m en el peor enjambre; `test_a_horde_does_not_merge_into_one` falla sin
  ella.
- Un `@export var target: Node3D` asignado por ruta en un `.tscn` necesita
  `node_paths=PackedStringArray("target")` en la cabecera del nodo. Sin eso la
  ruta no se resuelve y `target` llega `null` sin ningún error.

Sin evitación RVO (`avoidance_enabled` apagado) y sin colisión entre zombis
(ADR-010). Si en cola se ven demasiado solapados, se añade RVO encima.

**Desviación del plan:** las dianas de `entities/test_target/` NO se borran aquí
sino en T-008. Hasta que el zombi pueda morir, son lo único con lo que validar
la escopeta (T-005).

---

### T-007 — El zombi golpea · 2 h · ✅ HECHA
**Depende de:** T-006, T-004 · **Archivos:** `entities/zombie/zombie.gd`, `.tscn`,
`resources/enemy_stats.gd`, `resources/zombie.tres`, `entities/player/player.tscn`,
`tests/test_zombie.gd`

Cada zombi tiene un `AttackArea` (máscara `player`, radio 1.1 m) y un
`AttackTimer` de un solo disparo. Golpea al entrar alguien con `Health` y luego
cada vez que termina el enfriamiento si sigue al alcance. Todo por señales,
nada por frame.

- [x] Daño al contacto con enfriamiento; no drena vida cada frame —
      `test_contact_hits_once_per_cooldown` (3 golpes en 2.5 s, no ~150) y
      `test_stops_hitting_when_the_prey_leaves`
- [x] El jugador tiene componente de vida (100) y la pierde —
      `test_the_player_has_health_and_loses_it`
- [x] Daño (25) y enfriamiento (1 s) salen de `zombie.tres`
- [x] El zombi que te persigue llega a pegarte: se detiene a 1.2 m y alcanza
      hasta ~1.5 m — `test_hits_the_target_it_chases`
- [x] **Validado por Bruno** (log de Godot: 75, 50, 25, 0). En `dev_chapel.tscn`, deja que te alcancen y mira
      `Player/Health/current` en el árbol remoto del depurador: tiene que bajar
      de 25 en 25, una vez por segundo por zombi. En la escena principal
      el HUD ya muestra la vida. La derrota y el reinicio corresponden a T-011.

Con 100 de vida y 25 por golpe, un zombi te mata en cuatro golpes y dos en
dos segundos. Es un primer número para ajustar jugando.

---

### T-008 — El zombi muere · 1 h · ✅ HECHA (validada por Bruno)
**Depende de:** T-005, T-006 · **Archivos:** `entities/zombie/zombie.gd`,
`tests/test_zombie.gd`, `scenes/dev_chapel.tscn`, `scenes/dev_sandbox.tscn`

Al morir, el zombi apaga su física, su golpe y su `AttackArea` en ese mismo
instante y emite `died`. Desde T-018, `queue_free()` espera al final de la
caída. El cadáver ya no golpea ni interfiere con el paso del jugador.

- [x] Muere con los impactos que dicen los `.tres`, ni uno más —
      `test_dies_with_exactly_the_pellets_the_stats_say` (10 perdigones de 2
      contra 20 de vida; con 9 sigue vivo) y
      `test_two_point_blank_shotgun_blasts_kill_it` (la escopeta real: 12 por
      tiro a bocajarro, dos tiros)
- [x] Se elimina del árbol sin errores en consola — `test_neighbors_forget_a_dead_zombie`
      comprueba que los vecinos no se quedan apuntando a un zombi borrado, y
      `test_a_dead_zombie_stops_hitting` que un muerto ya no pega
- [x] Emite una señal que otro sistema pueda escuchar: `Zombie.died`, sin
      argumentos (quien la escuche puede usar `bind` si necesita saber cuál fue)
La comprobación visual de que el enemigo desaparece y de que el depurador
queda limpio se repitió con el modelo animado en T-018.

**Dianas borradas:** `entities/test_target/` ya no existe. En `dev_sandbox.tscn`
las tres dianas son ahora tres zombis quietos (sin objetivo y sin navmesh, no
persiguen; pero si te acercas, pegan). En `dev_chapel.tscn` se quitaron las
tres dianas y quedan los diez zombis.

> **Aquí ya hay un juego.** Te mueves, disparas, algo te persigue y se muere.

---

### T-009 — Oleadas · 4 h · ✅ HECHA (validada por Bruno)
**Depende de:** T-008 · **Archivos:** `scenes/game.gd`, `scenes/game.tscn`,
`resources/wave_config.gd`, `resources/waves.tres`, `tests/test_waves.gd`

`scenes/game.tscn` es ya **la escena principal** (F5). Monta la capilla, al
jugador y seis puntos de aparición (`SpawnPoints`): pasillo de la cripta,
bautisterio, confesionario, dos detrás del altar y la base de la torre. Emite
`wave_started(wave_number)` y `wave_cleared(wave_number)`. El HUD de T-010
escucha la primera. `dev_chapel.tscn` se queda como está, con sus diez zombis
fijos, para probar cosas sueltas.

Números en `waves.tres`: la oleada 1 trae 4 zombis y cada una suma 2 (4, 6, 8,
10…). Nunca hay más de 10 vivos a la vez; los que faltan esperan a que muera
alguno. La primera oleada empieza a los 3 s y entre oleadas hay 6 s de
respiro. Desde T-023, el intervalo entre apariciones empieza en 3,2 s y
disminuye 0,25 s por oleada hasta llegar a 2 s.

- [x] La oleada N genera lo que define `WaveConfig`, determinista y testeable —
      `WaveConfig.zombie_count(n)`
- [x] La siguiente empieza al morir el último zombi, tras una pausa configurable —
      `test_the_next_wave_waits_for_the_last_zombie_and_the_pause`, y
      `test_never_more_than_max_alive_at_once` para el tope
- [x] Los puntos de aparición no están a la vista del jugador. Se decide al
      aparecer cada zombi: se descartan los puntos que la cámara ve (pies o
      cabeza dentro del campo de visión y sin pared de por medio) y se prefieren
      los que están a más de 8 m. Si todos se vieran, sale en el más lejano.
      `test_a_point_in_plain_sight_is_never_picked`, `test_a_wall_hides_a_point`
      y `test_every_spawn_point_is_inside_and_reachable` (ninguno cae en las
      islas de navmesh de fuera)
- [x] Prueba del cálculo por oleada, sin instanciar escenas — las cinco primeras
      de `test_waves.gd`

**Jugándolo** (Bruno): "no puedo disparar, no hay feedback". Se
disparaba (clic izquierdo), pero el cargador era de 8 y no hay recarga: a los
cuatro zombis el clic dejaba de hacer algo, y sin mira, sonido ni reacción no
se notaba nada. Arreglos:
- La escopeta se **rellena al empezar cada oleada** (`Game._start_next_wave`) y
  el cargador sube de 8 a **24** en `shotgun.tres`. Con 2 tiros por zombi, la
  oleada 5 (12 zombis) pedía 24 justos. Un fallo agotaba la reserva y la
  oleada no se podía terminar. T-023 lo resolvió con tres cartuchos por
  enemigo, un mínimo de 24 por oleada y dos de emergencia tras 3 s en cero.
- La mira es un punto blanco centrado en `ui/hud.tscn` desde T-010.
- El destello rojo provisional duraba 0.12 s. T-018 lo sustituyó por una
  reacción corporal según el punto de impacto.
- El HUD de T-010 sustituyó los mensajes de depuración de vida y munición.

Después: "el zombi no muere con tres tiros". Medido: con 6° de dispersión, de
6 perdigones entraban 6 a 3 m, ~3 a 8 m, ~1.5 a 12 m y ~0.5 a 20 m; hacían
falta 2, 4, 7 y 19 tiros. La dispersión baja a **3°** en `shotgun.tres`: ahora
son 2 tiros hasta ~8 m, 3 a 12 m y 5 a 20 m. Sigue premiando acercarse, que es
lo que debe hacer una escopeta. `test_two_blasts_still_kill_it_at_eight_meters`
lo vigila.

Y la causa de fondo: "no parpadea ni en rojo". **La escopeta nunca había
funcionado dentro del juego**, desde T-005. En `player.tscn` el nodo `Weapon`
asignaba `aim_source` y `shooter` por ruta sin `node_paths` en la cabecera, así
que llegaban `null` sin ningún error y cada disparo gastaba munición sin lanzar
un solo rayo. Es la misma trampa que ya estaba anotada en T-006. Las pruebas
del arma la montaban a mano y no podían verlo. Ahora lo vigilan
`test_the_shotgun_is_wired_to_the_camera_and_the_body` (falla sin el arreglo) y
`test_the_player_can_shoot_a_zombie_dead`, que dispara dentro de `game.tscn`.

Último detalle jugando: "el primer tiro generó un poco de lag". Medido en una
ventana real: el primer destello congelaba un frame **786 ms**. El material
rojo llevaba emisión, y eso es un shader distinto al de la piel que Godot
compilaba la primera vez que se veía. Con caché de shaders ya no pasaba, así
que un jugador nuevo lo habría sufrido siempre en su primer impacto. Se corrigió
al reutilizar el shader de la piel para el destello. El primer impacto
volvió a tardar lo mismo que los demás.
**Regla para T-014:** cualquier efecto nuevo que aparezca a mitad de partida
(partículas, decals, materiales) tiene que compilarse antes, o congela.

En T-023 se revisaron el ritmo de las tres primeras oleadas, la visibilidad
de las apariciones y el balance de munición. T-010 ya muestra la oleada en
pantalla. La derrota al llegar a cero de vida corresponde a T-011.

---

### T-010 — HUD · 3 h · ✅ HECHA
**Depende de:** T-009 · **Archivos:** `ui/hud.tscn`, `ui/hud.gd`, `scenes/game.gd`,
`scenes/game.tscn`, `translations/strings.csv`, `tests/test_hud.gd`

Vida abajo a la izquierda, munición abajo a la derecha, oleada arriba al
centro (oculta hasta la oleada 1) y la mira en el centro. El HUD no conoce al
jugador: expone `show_health`, `show_ammo` y `show_wave`, y `Game` los conecta a
`Health.health_changed`, `Weapon.ammo_changed` y `Game.wave_started`. Los
`print("[debug] …")` del jugador y `ui/crosshair.tscn` se borraron.

- [x] Muestra vida, munición y número de oleada
- [x] Se actualiza por **señales**, nunca leyendo al jugador desde `_process` —
      `test_in_the_game_it_follows_the_player_and_the_waves`, y una prueba falla
      si `hud.gd` gana un `_process`
- [x] Todo el texto usa claves (`HUD_HEALTH`, `HUD_AMMO`, `HUD_WAVE`) y existe en
      inglés y español — pruebas en los dos idiomas. Los `Label` llevan la
      traducción automática apagada porque el texto ya llega traducido y con
      números
- [x] Legible a 1280×720 — captura renderizada en los dos idiomas: letra de 32
      con contorno negro, se lee sobre la pared clara y sobre el suelo
- [x] Validación visual en Godot 4.7.2, Forward+ con Metal a 1280 × 720.
      La mira quedó centrada y los textos se leyeron completos en español e inglés,
      incluso con zombis en primer plano.

| Estado de la escena | Vida | Munición | Indicador |
|---|---|---|---|
| Inicio en español | Vida 100 | Munición 24/24 | Oculto |
| Primera oleada tras recibir daño y gastar munición | Vida 75 | Munición 23/24 | Oleada 1 |
| Segunda oleada | Vida 75 | Munición 24/24 | Oleada 2 |
| Primera oleada en inglés con daño por contacto | Health 75 | Ammo 23/24 | Wave 1 |

La prueba gráfica usó `scenes/game.tscn`. Se simuló el daño en español y se
eliminaron por script los cuatro enemigos de la primera oleada para observar
el cambio natural a la segunda. En inglés se esperó el primer golpe real.
El gusto personal por el tamaño de la mira se revisará con jugadores en T-023.

---

### T-011 — Morir y reiniciar · 2 h · ✅ HECHA
**Depende de** T-007. La señal `Health.died` del jugador llega a `Game`, que
pausa la partida, oculta el HUD y libera el cursor. La pantalla de derrota
permanece activa durante la pausa y emite una única solicitud de reinicio.

- [x] Al llegar a cero se detienen el jugador, los enemigos y los temporizadores.
      La pantalla indica la oleada alcanzada.
- [x] La acción `restart` (R) o el botón **Reintentar** vuelven a cargar la escena.
      R durante la partida y la repetición automática de la tecla se ignoran.
- [x] Cinco reinicios consecutivos sin nodos huérfanos. Se restauran la posición
      y la cámara iniciales, la vida, la munición, el HUD y las oleadas.
- [x] Título, oleada y botón localizados en español e inglés.

**Comprobación en Godot 4.7.2** — En una ventana a 1280 × 720, los zombis
causaron la primera derrota. Las siguientes se provocaron con daño de prueba.
Se simularon cuatro pulsaciones de R y un clic en el botón. En los cinco
intentos se liberaron la escena anterior, el jugador y los enemigos. El
contador de nodos huérfanos se mantuvo en cero. GdUnit4 completó las 96
pruebas sin errores ni fallos.

[Derrota en español](validation/t011/defeat_es.png) ·
[Derrota en inglés](validation/t011/defeat_en.png) ·
[Partida reiniciada](validation/t011/restart.png)

**Cómo repetirlo** — `./run_tests.sh tests/test_defeat.gd` comprueba la pausa,
los textos y las entradas duplicadas. Para verificar cinco recargas reales
fuera del ejecutor de GdUnit, desde la raíz del juego se ejecuta
`"$GODOT" --headless --fixed-fps 60 --script res://tests/check_restart.gd`.

---

### T-012 — Veladoras · Hecha

> Este registro muestra la versión inicial. T-025 sustituyó la veladora del
> barandal por la que cuelga de la viga frente al coro.

**Depende de** T-003. Una veladora en el centro del altar, otra sobre la tumba
central de la cripta a la derecha y la tercera en el barandal del coro, al que
se sube por la rampa de la torre izquierda.

- [x] Mirar una veladora apagada a menos de 2 m y pulsar E la enciende.
- [x] La indicación y el contador se muestran en español e inglés.
- [x] El vaso cambia de material, aparece la llama y se ilumina la superficie.
      Cada veladora emite `lit(index: int)` una sola vez.
- [x] Repetir E no altera el progreso. Se admiten los seis órdenes de encendido.
- [x] Al reiniciar se apagan las tres y el contador regresa a 0/3.

**Comprobación en Godot 4.7.2** — Se validaron las rutas desde la entrada con
la malla de navegación. Para las capturas se aplazó la primera oleada y se
posicionó al jugador frente a cada veladora. Se simuló E en la ventana del
juego y se capturó la misma vista antes y después de la interacción.

[Mapa de ubicaciones](validation/t012/mapa.png) ·
[Altar](validation/t012/altar.png) · [Cripta](validation/t012/cripta.png) ·
[Coro](validation/t012/coro.png)

Pasaron las 107 pruebas de GdUnit4, incluidas las 11 de
`./run_tests.sh tests/test_candle.gd`. Se comprobaron además cinco reinicios
con `"$GODOT" --headless --fixed-fps 60 --script res://tests/check_restart.gd`.
La apertura de la puerta se valida en T-013.

---

### T-013 — Puerta y victoria · Hecha

**Depende de** T-012. La salida está bajo el coro, a espaldas del jugador
cuando empieza la partida.

- [x] Al encender la tercera veladora, suenan campanas y se abren las dos
      hojas de madera durante dos segundos. Abajo aparece «ahora puedes escapar...»
      o «now you can escape...». Al terminar la apertura se libera el paso y
      el contador permanece en 3/3. El aviso inferior se mantiene hasta que
      termina la partida.
- [x] El jugador puede seguir recibiendo daño hasta cruzar la puerta. Al
      cruzarla se detienen las oleadas y aparece la pantalla de victoria.
- [x] R y el botón **Volver a jugar** inician una partida nueva.
- [x] La condición de victoria se prueba sin instanciar escenas. Se comprueban
      también la colisión real, el sonido, el giro y el cruce en la capilla.
- [x] Indicación de salida, título, resultado y botón en español e inglés.

**Comprobación en Godot 4.7.2** — GdUnit4 completó 112 pruebas sin errores
ni fallos. Para la grabación se aplazó la primera oleada y se activaron las
veladoras desde el guion de prueba con la cámara apuntando a la entrada.
El jugador avanzó hasta cruzar el umbral y se simuló un clic en el botón.

[Video con sonido](validation/t013/salida.mp4) ·
[Apertura](validation/t013/puerta.gif) ·
[Aviso en español](validation/t013/escape_es.png) ·
[Aviso en inglés](validation/t013/escape_en.png) ·
[Victoria](validation/t013/victory.png) ·
[Reinicio](validation/t013/restart.png)

**Cómo repetirlo** — Ejecutar `./run_tests.sh tests/test_win_condition.gd` y
`"$GODOT" --headless --fixed-fps 60 --script res://tests/check_restart.gd`.
La segunda prueba recarga la escena cinco veces tras perder y cinco tras ganar
con enemigos activos. Verifica que se liberan los nodos anteriores y vuelven
la puerta cerrada, las veladoras apagadas, el HUD y los valores iniciales.

---

### T-025 — Veladora colgante frente al coro · Hecha

**Depende de** T-013. Se conserva la variante colgante. La veladora queda
suspendida a 5,1 m del suelo de la nave, frente al barandal. El coro ofrece
la vista más cercana y también se puede completar la partida desde la nave.

- [x] E sigue funcionando en el altar y la cripta. La veladora colgante
      queda fuera de los 2 m de alcance, incluso junto al barandal.
- [x] Un disparo con la mira sobre la veladora enciende la llama y produce
      destellos. Cada veladora suma una sola vez en los seis órdenes posibles.
- [x] En ambos idiomas, el contador solo muestra el progreso. El jugador
      descubre la ubicación y la acción de la colgante sin pistas en pantalla.
- [x] Si la munición ya está en cero, una nueva pulsación sobre la veladora
      activa una chispa. No repone munición ni afecta a los enemigos.
- [x] El jugador puede cruzar la puerta, ganar y reiniciar en ambos casos.

**Comparación en Godot 4.7.2** — Pasaron las 118 pruebas de GdUnit4, incluidas
las 16 de veladoras. Se simuló el movimiento del jugador desde la
entrada, sin teletransportarlo. Los tiempos miden recorridos automatizados con
giros inmediatos y el objetivo conocido de antemano.

| Variante | Ruta hasta salir | Oleadas | Duración |
|---|---|---|---|
| T-012 | Altar, cripta, torre y barandal del coro | Aplazadas | 24,9 s |
| T-025 | Altar, cripta, torre y vista desde el coro | Aplazadas | 24,9 s |
| T-025 | Altar, colgante desde el altar y cripta | Activas | 12,7 s |

La última ruta se completó también con el contador puesto en cero antes de
encender la colgante. Otras rutas acabaron en derrota al encontrarse con la
horda. La subida al coro es opcional. Queda para la prueba externa de T-023
comprobar si se descubre el objetivo sin ayuda y valorar la duración real.

[Ubicación](validation/t025/ubicacion.png) ·
[Antes](validation/t025/antes.png) · [Encendido](validation/t025/impacto.png) ·
[Animación](validation/t025/encendido.gif) ·
[Demostración desde el coro](validation/t025/encendido.mp4) ·
[Partida con enemigos y reinicio](validation/t025/partida.mp4)

**Cómo repetirlo** — Ejecutar `./run_tests.sh tests/test_candle.gd`. En una
partida, encender las dos veladoras de abajo con E, subir por la torre y
acercarse al barandal. Probar E y después la acción de disparo sobre la
colgante. Cruzar la salida bajo el coro y reiniciar con R.

---

### T-014 — Respuesta visual y sonora del combate · ✅ HECHA
**Depende de** T-008 y T-018.

- [x] Sacudir la cámara brevemente sin cambiar la puntería.
- [x] Iluminar el entorno y reproducir el sonido de la escopeta al disparar.
- [x] Distinguir un impacto en el cuerpo de uno en la pared por el sonido.
- [x] Conservar la textura y las sombras bajo el toque borgoña localizado.
- [x] Lanzar gotas de sangre pixelada desde el punto de impacto.
- [x] Iluminar los ojos durante 0.2 s y soltar motas doradas. Al morir, el
      brillo se extingue en los primeros 0.78 s de la caída.
- [x] Mostrar un borde borgoña al recibir daño sin cubrir la mira ni el HUD.
- [x] Comprobar el primer uso de cada efecto con caché nueva y reutilizada.

**[Comparativa en Godot con sonido](validation/t014/impacts.mp4)** · 1280 × 720,
30 cuadros/s, 20.4 s. En la primera toma se desactivaron los efectos para
aislar la animación de T-018. A partir de 0:03 se ven los impactos con los
efectos activos, a 0:05 el detalle a un cuarto de velocidad y a 0:09 la
caída. Desde 0:13 se oyen los dos tipos de impacto en primera persona y se
ve el golpe del zombi cuando la vida baja de 100 a 75.

**Validación** — Godot 4.7.2, Forward+ con Metal en M5 Pro. En la nave, con
diez zombis, se midieron 18 cuadros desde cada evento. Se abrió una sesión
con un directorio de usuario vacío y se repitió con el mismo directorio.
Máximo intervalo entre cuadros en milisegundos por sesión:

| Evento | Caché nueva | Caché reutilizada |
|---|---:|---:|
| Primer disparo al zombi | 9.8 | 9.2 |
| Disparo a la pared | 8.5 | 11.8 |
| Daño al jugador | 9.3 | 8.6 |
| Diez reacciones simultáneas | 10.1 | 22.8 |
| Impacto letal | 9.0 | 10.1 |

Se repitió la medición tras una pausa del dibujo en segundo plano, contando
los cuadros dibujados y forzando el dibujo cuando Godot lo omitía. Los datos
son de esta máquina. La prueba de rendimiento de T-006 en Windows sigue abierta.
Para repetir la prueba funcional, ejecutar `./run_tests.sh`. La suite
`test_combat_feedback.gd` comprueba la puntería, la selección de sonido,
el borde de daño y la independencia de los efectos en diez zombis.

---

### T-015 — Exportar y publicar · 5 h
**Depende de:** T-013, T-014, T-023
- [ ] Builds de Windows, macOS y Linux que arrancan sin Godot instalado
- [ ] 60 fps en la laptop con RTX 2060
- [ ] El juego arranca en el idioma del sistema y se puede cambiar
- [ ] Licencias de todos los assets anotadas en `05-ASSETS.md`
- [ ] Página de itch.io con capturas, descripción y controles, en inglés y español
- [ ] **Publicado gratis y accesible por URL**
- [ ] Versión publicada etiquetada como `v1.0` en Git.
- [ ] Alguien que no seas tú lo jugó entero sin explicaciones

---

### T-016 — Definir la dirección artística y la paleta · ✅ HECHA
**Referencia** — `docs/02-TDD.md`, `docs/05-ASSETS.md` y la capilla actual.

- [x] Registrar referencias, paleta y detalles que identifiquen la capilla mexicana.
- [x] Fijar el nivel de detalle de personajes y objetos, la resolución de texturas
      y el filtrado, partiendo de la estética PS1 del diseño técnico.
- [x] Comparar una vista de la nave y otra del altar con la paleta propuesta.
      Deben distinguirse el zombi, las veladoras y la salida.

**Cal y tinta** queda elegida. Ver [paleta, criterios y capturas en Godot](05-ASSETS.md#cal-y-tinta).
La implementación incluye las tres veladoras, la puerta, la primera pasada
de luz lateral y los elementos de T-020 solicitados junto con la dirección.

---

### T-017 — Modelar y texturizar el zombi · ✅ HECHA
**Depende de** T-016. Trabajar en `entities/zombie/` con el flujo de Blender de ADR-009.

- [x] Crear un único personaje con silueta, rostro y vestimenta deteriorada
      reconocibles desde la vista del jugador.
- [x] Guardar el original editable, exportar el modelo a GLB y registrar materiales,
      texturas y licencias en `05-ASSETS.md`.
- [x] Sustituir la cápsula visual, conservar la colisión y comprobar escala,
      orientación y destello de impacto en `dev_chapel.tscn`.
- [x] Ejecutar `tests/test_zombie.gd` y revisar la silueta de cerca y a distancia.

**Validación en Godot 4.7.2** — Revisamos la [mirada](validation/t017/face.png)
en la nave y la [persecución](validation/t017/horde.png) en
`scenes/dev_chapel.tscn` con los diez agentes. El [destello de la versión inicial](validation/t017/flash.png)
solo afectaba al zombi herido. Se prolongó para la captura y se retiró en
T-018. Se conserva la cápsula física y la orientación hacia −Z.

La suite completa pasó las 119 pruebas, incluida la de disparar por el hueco
de la banca. La malla se desplaza con el agente. El rig y las animaciones
quedan para T-018.

---

### T-018 — Animar el zombi · ✅ HECHA
**Depende de** T-017. Revisar el modelo y la escena de `entities/zombie/`.

- [x] Preparar el esqueleto y los pesos de la malla en Blender.
- [x] Integrar reposo, marcha, ataque, reacción al daño y muerte.
- [x] Confirmar que el zombi deja de atacar al morir y que la oleada registra
      una sola baja aunque la animación siga visible.
- [x] Repetir la persecución de diez zombis en la nave y el coro. Revisar los
      solapamientos en la puerta, el contacto con el suelo y la desaparición
      final sin errores en el depurador.
- [x] Sustituir el destello rojo sólido por tres reacciones corporales y
      conservar el paso al recibir un disparo en movimiento.

**[Impactos de escopeta en Godot](validation/t018/impacts.mp4)** · 1280 × 720,
30 cuadros/s, 20.7 s, sin audio.

- Los primeros cinco segundos muestran tres impactos a velocidad normal.
  La cámara lenta (0.25×) permite comparar los dos costados y el centro.
  Al final se ve un impacto durante la marcha y un segundo disparo letal.
- Cada zombi alcanzado reacciona una vez por disparo según el centro de los
  perdigones que recibió. En reposo flexiona las rodillas. En marcha conserva
  el paso. El torso, la cabeza y el sombrero recuperan la postura en 0.57 s.
- Pasaron las 121 pruebas de las 13 suites con `./run_tests.sh`, incluidas
  las de diez zombis, selección de lado, ataque y prioridad de la muerte.
  Los efectos de color, partículas y sonido se integraron en T-014.

**[Validación inicial de marcha, ataque y muerte](validation/t018/farmhand.mp4)** · 1280 × 720,
30 cuadros/s, 31.7 s. Grabación sin audio en Forward+ con cámaras de prueba.

- El GLB inicial tenía 15 huesos y cinco clips. El agente mueve el cuerpo y la
  distancia recorrida ajusta la cadencia de la marcha de dos metros por ciclo.
  El golpe conserva el daño al contacto y el intervalo de T-007.
- Del inicio al segundo 10 se ven reposo, marcha, ataque, reacción al primer
  disparo de la escopeta y muerte al segundo. La baja se emite una vez al
  comenzar la caída de 1.4 s. Se desactivan colisión, sensores y persecución.
- En `dev_chapel.tscn`, con la vida del jugador aumentada solo para filmar,
  los diez caminaron y atacaron tanto en la nave como en el coro. Se revisaron
  el apoyo de las botas y el paso por el vano. Ninguno se atascó. Se pueden
  cruzar los brazos en el grupo apretado. Los zombis mantienen la separación
  suave de T-024. Para la última toma se aplicó daño letal escalonado a los
  diez en la prueba. Se registraron diez bajas y quedaron cero cuerpos.
- Repetir con `./run_tests.sh`. Pasaron 120 pruebas en 13 suites. Se cubren
  combate simultáneo contra diez blancos, llegada al coro, golpe interrumpido,
  colisión desactivada, baja única y limpieza al finalizar la animación.

---

### T-019 — Escopeta en primera persona · ✅ HECHA
**Depende de** T-016. Integrada en `entities/player/player.tscn`.

- [x] Modelar dos cañones, madera gastada, acero oscuro y un sol de latón.
- [x] Guardar el original de Blender, la exportación GLB y el acabado
      procedural con la paleta de Cal y tinta.
- [x] Animar reposo, marcha, giro, fogonazo alternado y retroceso en cámara.
- [x] Comprobar mira, HUD y avisos de interacción en español e inglés.
      Conservar el comportamiento del arma y las veladoras.

**[Video con audio en Godot](validation/t019/shotgun.mp4)** · 1280 × 720,
60 cuadros/s, 17.9 s. Grabado en Forward+ con el jugador de `game.tscn`.
Se detuvo el inicio automático de la oleada y se colocaron dos zombis para
repetir las tomas. Los controles de marcha, interacción y disparo son los
del juego. El primer disparo ocurre en movimiento. En el altar se enciende
la veladora con E. Desde 0:09 se compara el retroceso a 0.25× y a velocidad
normal. En el coro, el quinto disparo enciende la veladora colgante.

**Validación** — Dos disparos por zombi, dos bajas, dos veladoras encendidas
y 19 de 24 cartuchos restantes. Comprobar la mira al caminar hacia el altar
y el texto de salida junto a la puerta en ambos idiomas. Se revisaron 16:9
y 4:3. Pasaron las 127 pruebas de 14 suites con `./run_tests.sh`. Las nuevas
pruebas en `tests/test_player.gd` cubren avance, parada, puntería, recuperación
tras el disparo, alternancia de cañón y clics sin munición o en enfriamiento.

---

### T-020 — Decorar la capilla · ✅ HECHA
**Depende de** T-003 y T-016. Trabajar en `assets/chapel/` y `scenes/chapel.tscn`.

- [x] Aplicar texturas a paredes, suelo, vigas y bancas de madera.
- [x] Detallar altar, retablo, portal, ramos secos, pétalos, cempasúchil y bancas.
- [x] Preparar los huecos de los vitrales y completar la iconografía de los
      nichos, la cripta y las lápidas. Reservar los tres paños, el muro de la
      tumba central y el espacio junto al confesionario para T-026 a T-028.
- [x] Añadir desgaste y señales de abandono coherentes con la dirección artística.
- [x] Recorrer los nichos y el campanario. Comprobar que la decoración deja
      libres las rutas, las veladoras y la salida. Ejecutar `tests/test_chapel.gd`.

**Resultado.** La pila, el confesionario, los nichos, las tres lápidas y la
campana tienen modelos propios. El jugador recorrió los pasillos y las tres
rampas y cayó al coro por la abertura original. Con oleadas activas encendió
las tres veladoras y escapó. Pasaron las 129 pruebas del proyecto.

[Visita en video](validation/t020/cal-y-tinta.mp4) ·
[Partida completa](validation/t020/escape.mp4) ·
[Pruebas](validation/t020/README.md)

---

### T-021 — Ajustar la iluminación y la atmósfera · EN VALIDACIÓN · falta RTX 2060
**Depende de** T-012, T-020 y T-026 a T-028. Revisar el entorno y las luces en `scenes/chapel.tscn`.

- [x] Ajustar luz ambiental, sombras, vitrales y luz de las veladoras.
- [x] Probar niebla y partículas sin perder de vista las rutas ni el HUD.
- [x] Comparar capturas desde la entrada, el coro y la cripta antes y después
      de encender las veladoras. La salida abierta debe ser reconocible.
- [ ] Medir el coste con diez zombis y ajustar los efectos para mantener 60 FPS
      en el equipo de referencia.

**Validación en Mac.** [Video, comparativas, datos y prueba para Windows](validation/t021/README.md).
Con diez zombis y las tres veladoras encendidas, la mediana fue de 120,1 FPS
en Compatibility y 120,0 en Forward+ con límite de 120. Hubo un tirón de
826 ms en Forward+ que no se repitió en cinco corridas posteriores.
Pasaron las 136 pruebas y se llegó a victoria con la cripta primero y al
final. Repetir el rendimiento en la laptop de T-006.

---

### T-022 — Crear el sonido ambiental · En validación
**Depende de** T-011 y T-013 para los sonidos de fin de partida.

- [x] Integrar pasos del jugador, pasos y gemidos de los zombis.
- [x] Incorporar viento, campanas, crujidos de madera y reverberación interior.
- [x] Distinguir victoria y derrota por sonido y registrar las licencias.
- [ ] Escuchar una partida con auriculares y altavoces. Verificar que los
      avisos se distinguen del ambiente y que reiniciar no duplica sonidos.

**[Video con audio y pruebas](validation/t022/README.md)** · Se distinguen los
avisos en la grabación. Pasaron 145 pruebas, dos rutas de victoria y diez
reinicios sin arrastrar el audio de la partida anterior. Falta la escucha con
ambos dispositivos.

---

### T-023 — Equilibrar y probar la partida completa · En validación
**Depende de** T-011 a T-014, T-016 a T-022 y T-026 a T-031. Registrar incidencias en
`07-TEST-PLAN.md`. Completar antes de publicar en T-015.

- [x] Resolver el bloqueo por falta de munición en oleadas avanzadas y añadir
      una prueba de regresión. Comprobar la quinta oleada y las siguientes.
- [x] Jugar las tres primeras oleadas y evaluar ritmo, dificultad, señales de
      impacto y apariciones a la vista del jugador.
- [x] Probar diferentes rutas entre las veladoras y medir la duración de varias
      partidas frente al objetivo de cinco minutos. Revisar el tamaño de la mira.
- [x] Repetir navegación y rendimiento con diez zombis y el arte definitivo.
- [ ] Registrar la prueba de 60 FPS en la RTX 2060 junto a T-006.
- [x] Completar una partida, perder y reiniciar en español e inglés.
- [x] Escapar sin sonido y sin esperar en los seis órdenes de encendido. En otra
      partida quedarse hasta que caiga el polvo y ganar. Verificar que la cuarta
      campanada y las respuestas lejanas se distinguen y no sobreviven al reinicio.
- [ ] Observar a una persona externa jugar sin ayuda y registrar dónde se confunde.
      Comprobar si descubre cómo encender la veladora colgante y si visita el coro.
- [x] Corregir los fallos detectados, repetir los casos y ejecutar `./run_tests.sh`.

**[Partida completa y mediciones](validation/t023/README.md)** · Pasaron
153 pruebas y diez reinicios. Se comprobaron las seis rutas sin sonido y
la salida después del polvo. La partida del video duró 84,5 s hasta cruzar.
La duración de cinco minutos sigue por contrastar con una primera partida sin
ayuda. Con diez zombis, el M5 Pro mantuvo unos 120 FPS en ambos renderizadores.

---

### T-024 — Dispersar la horda durante la persecución · ✅ HECHA
**Depende de** la navegación de T-006. Se completó antes de T-011.

Cada zombi conserva su preferencia lateral y su velocidad individual
(2.8–3.2 m/s). Al recalcular la ruta comprueba el espacio disponible hacia
su lado. Si hay vecinos y espacio libre, el radio de separación pasa
gradualmente de 1 a 1.5 m. En las rampas y junto a las paredes vuelve a
la distancia corta. Los ajustes viven en `resources/zombie.tres`.

- [x] Asignar a cada zombi una preferencia lateral estable y una pequeña variación de velocidad.
- [x] Aprovechar el ancho libre sin zigzags y aumentar la separación en espacios abiertos.
- [x] Conservar el paso por puertas y rampas y la llegada al jugador.
- [x] Añadir una prueba de regresión que mida la dispersión transversal.
- [x] Comparar capturas cenitales de la misma escena antes y después.
- [x] Medir el rendimiento con diez zombis y ejecutar la suite completa.

**Verificación en Godot 4.7.2** — 93/93 pruebas superadas en la ejecución
final. En una ejecución simultánea con otras simulaciones fallaron siete
consultas de rutas en `test_chapel.gd`. Pasaron tanto al repetir esa suite
por separado como al repetir todas las pruebas sin otras simulaciones.

La prueba `test_a_line_spreads_across_the_loft_while_advancing` empieza
con diez zombis en fila a la misma velocidad. Al cabo de un segundo todos
deben haber avanzado más de un metro y al menos dos deben haberse apartado
más de 30 cm hacia cada lado. La fila original permanecía en el eje central.

Las capturas usan las velocidades del juego y una cámara cenital de prueba.
El punto amarillo marca al jugador en el coro. Para cada comparación se
mantuvieron la cámara, la posición de partida y el instante de simulación.
El ancho mide la diferencia entre las coordenadas Z extremas de los centros.

| Situación | Antes | Después |
|---|---|---|
| Fila inicial en el coro, 1 s | [0 m](validation/t024/before_line_120.png) | [1.33 m](validation/t024/after_line_120.png) |
| Desde los puntos de `dev_chapel.tscn`, 12 s | [1.33 m](validation/t024/before_loft_1440.png) | [1.84 m](validation/t024/after_loft_1440.png) |

En 20 recorridos con semillas distintas, los diez zombis llegaron a menos
de 3 m del jugador en el coro en 13–14 segundos.

En el M5 Pro con Metal y Forward+ a 1440 × 660, la mediana de FPS de los
segundos 2 a 20 fue de 76 antes y 75 después. La primera lectura fue de
45 y 38 FPS, respectivamente. La prueba de T-006 en Windows sigue abierta.

---

### T-026 — Componer tres vitrales narrativos · ✅ HECHA
**Depende de** T-016 y T-020. Trabajar en `assets/chapel/`,
`scenes/chapel.gd` y `scenes/chapel.tscn`.

Usar tres paños existentes, con siluetas grandes de *Cal y tinta*. El mismo
perfil de montaña une las escenas aunque se encuentren en distinto orden.

- [x] Desde el bautisterio se ven el agua, la cima, dos niños y mazorcas.
- [x] Desde el coro se distinguen el Sol enorme, la gente que huye hacia
      la cueva y las figuras tendidas en su interior.
- [x] Desde el campanario se ven personas alrededor del fuego y una grieta
      que cruza el Sol oscuro. Conservar el paso hacia el coro.
- [x] No añadir texto ni cambiar el resto del vidrio ámbar o sus colisiones.

**Validación.** [Video, capturas y partida](validation/t026/README.md).
Pasaron las 12 pruebas de la capilla y las 131 del proyecto. Se comprobó
el paso al coro y la victoria con las tres veladoras y las oleadas activas.
Vistas revisadas con la [iluminación de T-021](validation/t021/README.md).

---

### T-027 — Revelar una pintura bajo la cal de la cripta · ✅ HECHA
**Depende de** T-012, T-020 y T-026. Trabajar en `assets/chapel/` y
`scenes/chapel.tscn`. La luz de la tumba central permite leer el dibujo.

- [x] Colocar pigmento rojizo bajo la cal desprendida. Repetir el Sol, el
      perfil de la montaña y las figuras tendidas del segundo vitral. Una de
      las figuras está de pie en la pintura.
- [x] Desde el punto de encendido se distingue la figura al prender la
      veladora de la cripta, sin mover la cámara ni pedir otra interacción.
      Encender solo las otras dos mantiene el dibujo en penumbra.

**Validación.** [Video, capturas y victoria](validation/t027/README.md).
Pasaron las 133 pruebas. Se comprobó el encendido desde el mismo punto y
la victoria con oleadas activas tanto con la cripta primero como al final.
Vistas revisadas con la [iluminación de T-021](validation/t021/README.md).

---

### T-028 — Colocar el exvoto de los Ortega · ✅ HECHA
**Depende de** T-001 y T-020. Trabajar en `assets/chapel/`,
`scenes/chapel.tscn` y `translations/strings.csv` si el texto se renderiza aparte.

Junto al confesionario, pintar en una lámina a una familia, la sierra y una
capilla bajo el cielo oscuro. Usar la siguiente inscripción ficticia.

| Idioma | Agradecimiento | Firma y fecha |
|---|---|---|
| ES | Doy gracias por haber visto salir el sol después de tres días de oscuridad y por haber regresado con vida de la sierra. | La familia Ortega · 19 de octubre de 1922 |
| EN | I give thanks for seeing the sun rise after three days of darkness and for returning alive from the mountains. | The Ortega family · October 19, 1922 |

- [x] Usar remapeo por idioma si la inscripción va en la imagen, o claves
      de traducción si se compone en escena. Conservar la fecha y el apellido.
- [x] Se puede leer de cerca sin zoom, pantalla adicional ni botón. El paso
      por el nicho y la aparición de enemigos siguen libres.

**Validación.** [Video, capturas en ambos idiomas y victoria](validation/t028/README.md).
Se leyó la inscripción a pie en español e inglés y se volvió por el mismo camino.
Un zombi salió del punto del confesionario hasta la nave. Pasaron las 135 pruebas
y se comprobó la victoria con las oleadas activas.

---

### T-029 — Hacer que la veladora silencie los golpes de la cripta · En validación
**Depende de** T-012 y T-022. Trabajar en `scenes/chapel.tscn`,
`scenes/game.gd` y `assets/audio/`. Vincular el sonido a la veladora de
la tumba, independientemente del contador global.

- [x] Tras permanecer unos segundos cerca de la tumba apagada, se perciben
      desde el subsuelo un golpe seco, otro lejano, una pausa, varios golpes
      juntos y tierra que se desplaza. Los golpes son esporádicos.
- [x] Encender esa veladora corta la secuencia e impide que se repita durante
      la partida. Las otras dos no la silencian. El golpe único de T-030
      pertenece a un evento independiente.
- [x] Al salir y regresar no se acumulan reproducciones. Al terminar la
      partida cesa el sonido y al reiniciar se recupera el estado inicial.

**Prueba.** Acercarse, esperar, retirarse y volver. Encender la de la cripta
primero y en otra partida al final. Comprobar con auriculares y altavoces que
se distingue de pasos y ataques. Repetir después de morir y reiniciar.

**[Video y pruebas](validation/t029/README.md)** · Dos victorias con la cripta
primero y al final, diez reinicios y 149 pruebas superadas. El corte se verificó
también contra una toma sin encender la veladora. Falta la escucha física.

---

### T-030 — Esconder una cuarta campanada bajo la capilla · Hecha
**Depende de** T-013, T-022, T-025 y T-029. Coordinar `scenes/game.gd`,
`entities/exit_door/`, `entities/candle/`, `scenes/chapel.tscn` y `assets/audio/`.

Contar desde la última veladora. Integrar las tres campanadas iniciales con el
aviso sonoro de la puerta. Conservar los dos segundos de apertura de T-013.

| Tiempo de referencia | Si la partida sigue activa |
|---|---|
| 0–2 s | Suenan tres campanadas y se libera el paso al terminar el giro. |
| 10 s | Suena una cuarta, más grave, desde abajo. |
| 12 s | Las tres llamas se inclinan a la vez hacia la cripta. |
| 14 s | Un solo golpe profundo bajo la capilla. |
| 16 s | Cae polvo de las vigas y las llamas vuelven a su posición. |

- [x] La secuencia se ejecuta como máximo una vez por partida. Las oleadas,
      el daño y el control del jugador continúan. La puerta permanece abierta.
- [x] Escapar, morir o reiniciar cancela cualquier efecto pendiente. No hay
      mensaje de secreto ni premio jugable.

**Prueba.** Grabar una salida inmediata y otra después del polvo. Morir entre
la cuarta campanada y el golpe, reiniciar y comprobar que no se arrastran
efectos. Ejecutar `./run_tests.sh tests/test_win_condition.gd`.

**[Video y pruebas](validation/t030/README.md)** · Victoria inmediata y tras la
caída de cal. Se comprobó la cancelación al morir a los 12,8 s y el reinicio
limpio. Pasaron las 149 pruebas y diez reinicios.

---

### T-031 — Hacer que otras campanas respondan al escapar · Hecha
**Depende de** T-013 y T-022. Trabajar en `ui/end_screen.tscn`,
`ui/end_screen.gd` y `assets/audio/`. El juego ya está en pausa al mostrar
el resultado. Las respuestas se oyen durante la victoria.

- [x] Conservar la luz dorada del umbral y mostrar «Escapaste» en el idioma
      activo al cruzar. Se escucha viento, una campana distante, otra desde
      otro rumbo, después muchas a la vez y finalmente silencio.
- [x] Se oye una vez por victoria, tanto al salir enseguida como después
      de T-030. Nunca se oye tras una derrota. No se revela el cielo exterior.
- [x] Tanto R como el botón permiten reiniciar de inmediato y cortan el audio.

**Prueba.** Escapar con y sin cuarta campanada, perder y reiniciar a mitad
de las respuestas. Probar ambos idiomas y ambos métodos de reinicio. Repetir
la comprobación de reinicios de T-013 con `tests/check_restart.gd`.

**[Video y pruebas](validation/t031/README.md)** · Las dos salidas se comprobaron
en Compatibility y Forward+. La pista estéreo usa el canal de resultado de
T-022. Se comprobaron los cortes con R y el botón, las cinco derrotas y las
cinco victorias en ambos idiomas. Pasaron las 150 pruebas.

---

### T-032 — Comparar Compatibility con Forward+ en la capilla · ✅ HECHA
**Depende de** T-016 y T-017. Se conservó Forward+ en escritorio.

- [x] Capturar la entrada, el coro y la cripta con las veladoras apagadas y
      encendidas desde las mismas cámaras a 1280 × 720 en `scenes/game.tscn`.
- [x] Revisar sombras, materiales, llama, ojos, disparo y salida abierta.
      Comprobar los registros de sombreadores y el cruce a victoria.
- [x] Medir tres veces con diez zombis por renderizador y decidir si avanzar.

**Resultado** — Avanzar a T-033. Ambos alcanzaron el límite de 120 FPS en el
M5 Pro. En Compatibility se pierde detalle en las sombras y aparece un
rectángulo naranja en la escopeta en reposo. Se probaron ajustes de luz,
materiales y fogonazo solo en memoria. El rendimiento en navegadores queda
para T-034.

[Comparador local con 36 capturas](validation/t032/index.html) ·
[Resultados, datos y procedimiento](validation/t032/README.md)

---

### T-033 — Preparar la exportación web y los controles del navegador · ✅ HECHA
**Depende de** T-032. Se eligió Compatibility ajustado para Web y se
conservó Forward+ en escritorio.

- [x] Instalar las plantillas web de Godot 4.7.2, ajustar luz, materiales
      y fogonazo y generar el ZIP con `index.html` en la raíz.
- [x] Capturar el ratón y habilitar el audio con un clic sin gastar munición.
      Traducir las pantallas de inicio y reanudación al español e inglés.
- [x] Probar pantalla completa, pérdida y recuperación del foco, mira y HUD.

**Prueba** — ZIP servido por HTTP local en Chrome. Movimiento, apuntado,
interacción, combate, derrota y reinicio. Una segunda exportación de prueba
verificó las tres veladoras, la campanada, el cruce y la victoria. En escritorio
pasaron las 128 pruebas, diez reinicios y la comprobación de captura del ratón.

[Partida en Chrome](validation/t033/browser.mp4) ·
[Prueba de salida](validation/t033/route.mp4) ·
[Procedimiento y resultados](validation/t033/README.md)

---

### T-035 — Preparar efectos para evitar tirones en Web · ✅ HECHA
**Depende de** T-033. Completada antes de T-034.

- [x] Medir en Safari los tiempos por fotograma al encender las veladoras,
      disparar y abrir la puerta.
- [x] Preparar los efectos durante la carga sin alterar la partida ni el
      aspecto de Compatibility ajustado.
- [x] Comparar tres partidas consecutivas por versión, desde una carga nueva,
      con la misma ruta y el mismo tamaño de imagen.

**Resultado** — En Safari los enlaces de programas WebGL durante el primer
recorrido bajaron de 35 a cero. Las dos series de tres partidas con precarga
terminaron en victoria. En una hubo un pico aislado de 161 ms en la cripta
que no se reprodujo al repetir. Revisar en T-034.

[Comparar las tres partidas](validation/t035/index.html) ·
[Video en Safari](validation/t035/safari.mp4) ·
[Método y registros](validation/t035/README.md)

---

### T-034 — Probar la versión web en tres navegadores y en itch.io
**Depende de** T-035 y T-023. Registrar los resultados en `docs/07-TEST-PLAN.md`.

- [x] Probar el mismo ZIP en Chrome, Firefox y Safari de escritorio. Anotar
      versiones, equipo, tiempo de carga, FPS con diez zombis y errores de consola.
- [x] En cada navegador, escapar tras encender las tres veladoras, perder y
      reiniciar en español e inglés mediante el recorrido automatizado.
- [x] Verificar sonido del disparo, ratón, pantalla completa y recuperación
      al volver de otra pestaña en el ZIP jugable.
- [x] Aislar el aviso de Safari con páginas de control y comprobar el audio
      tras cuatro victorias y cuatro derrotas. [Resultados y prueba](validation/t034/restart/README.md).
- [ ] Repetir en una página de prueba privada de itch.io con el ZIP configurado
      para jugar en el navegador. Verificar el arranque desde la página y que
      las descargas de escritorio sigan disponibles cuando se añadan.
- [x] Documentar los fallos por navegador y la decisión de incluir o aplazar
      la publicación web en T-015.

**Validación local.** El pico de 161 ms no se repitió en 18 recorridos.
Al encender la veladora de la cripta el peor intervalo fue de 20 ms en
Safari, 10,5 ms en Chrome y 10 ms en Firefox. Se aplaza la publicación web
hasta completar las verificaciones pendientes y T-023.

[Comparar los navegadores](validation/t034/index.html) ·
[Registro y limitaciones](validation/t034/README.md)

**Prueba.** Abrir la página con caché vacía y repetir la partida tras recargarla.
Comprobar que el audio no se duplica y que se recupera el control al volver
de otra pestaña. Dejar la publicación pública para T-015.

---

## El último repique · recorrido aprobado

[Recorrido ilustrado y dos variantes de la huida](08-RECORRIDO.md).
La cadena de T-040 sustituirá la apertura automática de T-013. T-042
ajustará el reloj de T-030 a la bajada desde la torre. Los secretos de
T-026 a T-031 siguen siendo opcionales. Validar el conjunto antes de T-015.

### T-036 — Separar el encendido, el repique y la victoria · Hecha
**Depende de** T-013 y T-025. Revisar `docs/01-GDD.md`, `docs/03-SCOPE.md`,
`scenes/win_condition.gd`, `scenes/game.gd`, `tests/test_win_condition.gd`
y `tests/check_restart.gd`.

- [x] Actualizar el diseño y el alcance. Distinguir
      cada veladora protegida, liberada y encendida. Conservar los seis órdenes.
- [x] A 3/3 habilitar un único repique. Solo la puerta abierta permite ganar al
      cruzar. Repetir una acción o morir nunca concede progreso adicional.
- [x] Probar la lógica por separado. Conservar la salida actual en la escena
      jugable hasta que exista la interacción de T-040.

**Prueba** — Ejecutar `./run_tests.sh tests/test_win_condition.gd` con los
seis órdenes, intentos prematuros, doble activación y derrota en cada etapa.
Ejecutar también `tests/check_restart.gd` y `tests/check_fourth_bell.gd`
con Godot y `--headless --fixed-fps 60 -s`.

**Validación en Godot 4.7.2** — Pasaron las 7 pruebas de victoria y las 157
de la suite completa. Los diez reinicios cubrieron cinco victorias y cinco
derrotas, desde 0/3 hasta la puerta abierta. Se comprobó el corte de la
cuarta campanada al morir y la salida después de la caída de cal.
Las [seis rutas sin sonido de T-023](validation/t023/README.md) terminaron
en victoria. Estas mediciones corresponden al repique automático provisional.

---

### T-037 — Romper dos sellos en el retablo · Hecha
**Depende de** T-036. `scenes/chapel.tscn`, `scenes/game.gd`, `entities/wax_seal/`,
`entities/player/player.gd` y `entities/candle/candle.gd`.

- [x] Colocar dos sellos borgoña entre las molduras doradas, visibles desde la
      nave. Romper cada uno con un impacto directo en cualquier orden.
- [x] Al romper ambos, permitir encender la veladora con E. Conservar el daño
      ya hecho a los sellos si el jugador se retira.
- [x] Extender la chispa de T-025 a los sellos si faltan cartuchos. Impedir
      que atraviese obstáculos, haga daño o reponga munición.

**Prueba** — Intentar encender antes, después de un solo sello y después de
ambos. Repetir un impacto, salir y volver, probar con cero cartuchos y reiniciar.

**[Video y pruebas en Godot 4.7.2](validation/t037/README.md)** — Pasaron
161 pruebas y diez reinicios. Se completaron los seis órdenes sin sonido
disparando desde la nave y una partida con combate rompiendo los sellos
frente al altar. La cripta y el coro siguen libres hasta T-038 y T-039.

---

### T-038 — Identificar la lápida que golpea en la cripta · Pendiente
**Depende de** T-036 y del comportamiento existente de T-029. Trabajar en
`scenes/chapel.tscn`, `scenes/game.gd` y `tests/test_crypt_knocks.gd`.

- [ ] Localizar los golpes en una lápida. Una grieta con polvo suelto la
      distingue incluso durante las pausas. Cada golpe sacude la cal.
- [ ] Tocar la lápida correcta con E libera la veladora. Equivocarse permite
      reintentar de inmediato. Solo encenderla silencia los golpes y revela
      la pintura de T-027, aunque sea la primera o la última.
- [ ] Mantener transitable el pasillo detrás de las lápidas y restablecer
      polvo, golpes y pintura al reiniciar.

**Prueba** — Resolver sin audio antes del primer golpe. Repetir con sonido,
tocar otra lápida, alejarse, regresar y encender. Comprobar T-029 y T-027.

---

### T-039 — Liberar la veladora colgante desde el coro · Pendiente
**Depende de** T-036 y T-025. Trabajar en `scenes/chapel.tscn`,
`entities/candle/hanger/` y `tests/test_candle.gd`.

- [ ] Soltar con E el freno del contrapeso en el descanso del coro a 3,5 m.
      Levantar la rejilla una sola vez, sin tocar la campana de arriba.
- [ ] Bloquear el encendido antes de soltar el freno. Después admitir el
      disparo o la chispa de T-025 desde el coro o la nave con visión directa.
      Mantener la mecha fuera del alcance de E.
- [ ] Conservar el freno suelto al bajar y restablecerlo al reiniciar.

**Prueba** — Intentar el disparo antes y después de liberar la rejilla. Hacer
el coro primero y al final, con y sin cartuchos. Continuar hacia la cima
desde el barandal sin volver a la planta baja.

---

### T-040 — Tocar la campana y escapar de la torre · Pendiente
**Depende de** T-037, T-038 y T-039. Integrar `scenes/game.gd`,
`scenes/chapel.tscn`, `entities/exit_door/`, `entities/zombie/zombie.gd` y `ui/hud.gd`.

- [ ] Al llegar a 3/3 agitar la cadena. Mantener la puerta cerrada y aplazar
      el aviso de salida. Permitir visitar la cima a 7 m en cualquier momento.
- [ ] Jalar con E una vez. Trasladar aquí las tres campanadas de T-030. Abrir
      e iluminar ambas hojas en dos segundos, sin duplicar el sonido. Mostrar
      el aviso inferior de T-013 en español o inglés al quedar libre el paso.
- [ ] Desviar brevemente a los zombis cercanos hacia la base de la torre.
      Conservar ataques a corta distancia, daño, oleadas y control del jugador.
      Reanudar la persecución sin bloquear la única salida.
- [ ] Ganar solo al cruzar. Conservar la bajada por rampas y el salto
      por la ventana al coro. Confirmar desde allí el regreso a la nave.

**Prueba** — Jalar antes y después del 3/3, mantener E y repetir. Con diez
zombis probar ambas bajadas, morir durante la apertura y volver a jugar.

---

### T-041 — Revelar la marca de la campana bajo la cal · Pendiente
**Depende de** T-040 y T-026. Trabajar en `scenes/chapel.gd`,
`scenes/chapel.tscn` y `assets/chapel/`. Registrar recursos en `docs/05-ASSETS.md`.

- [ ] Revelar una raya dorada por veladora en la torre. Con la tercera,
      completar la silueta de la campana y hacer visible desde el acceso el
      movimiento de la cadena, incluso al encender lejos del coro.
- [ ] Al repicar, iluminar los vitrales en secuencia hasta la grieta del
      Sol del campanario. Mantener la lectura de enemigos y la paleta Cal y tinta.
- [ ] Conservar rutas y apariciones. Evitar pistas amarillas y requisitos de
      lectura. Restaurar cal, vitrales y cadena al reiniciar.

**Prueba** — Comparar capturas de 0/3 a 3/3 y del repique en Compatibility.
Recorrer sin audio con cada veladora como última. Revisar el primer uso en Web.

---

### T-042 — Conservar la cuarta campanada como secreto · Pendiente
**Depende de** T-040, T-030 y T-031. Revisar `scenes/fourth_bell.gd`,
`scenes/game.gd`, `ui/end_screen.gd` y `tests/check_fourth_bell.gd`.

- [ ] Contar desde el tirón de la cadena. Pasar más de 16 s con 3/3 sin
      repicar no dispara ningún efecto de T-030.
- [ ] Probar la cuarta desde el subsuelo a +10 s con el badajo quieto,
      llamas a +12 s, golpe a +14 s y cal a +16 s. Si el atajo no permite
      salir a tiempo, retrasar la secuencia conservando los intervalos.
- [ ] Permitir salir antes o durante el secreto. Cancelar lo pendiente al
      ganar, perder o reiniciar. Reproducir las respuestas de T-031 una
      sola vez en ambas victorias. Sin premio ni objetivo adicional.

**Prueba** — Grabar con audio una huida directa y otra tras la caída de cal.
Morir entre la cuarta y el golpe. Reiniciar con R y con el botón durante
las respuestas y comprobar que ninguna pista se arrastra a la partida nueva.

---

### T-043 — Medir la duración y validar las seis rutas · Pendiente
**Depende de** T-041 y T-042. Complementar T-023 y T-034. Registrar
evidencias en `docs/07-TEST-PLAN.md` y `docs/validation/t043/`.

- [ ] Observar primeras partidas sin ayuda y repeticiones por separado.
      Registrar tiempos por zona, muertes, desvíos, munición y dónde se pierde
      la pista. Contrastar con 4 min 40 s estimados y la meta de unos 5 min.
- [ ] Completar los seis órdenes sin sonido, probar cero cartuchos, vida
      completa al cerrar cada oleada y ninguna curación tras la derrota.
      Mantener la salida rápida sin oleadas obligatorias ni esperas.
- [ ] Probar diez zombis, las dos bajadas, los dos idiomas y los dos finales
      sonoros. Repetir tres partidas en Chrome, Safari y Firefox con
      Compatibility, midiendo tirones y verificando reinicios y audio.

**Prueba** — Ejecutar `./run_tests.sh`, registrar las rutas manuales y
automatizadas por separado y grabar una partida completa con audio. Comparar
con [T-023](validation/t023/README.md) antes de ajustar el balance.

---

## Formato

```markdown
### T-### — Título en imperativo
**Depende de:** T-### · **Archivos que puede tocar:** ruta/exacta.gd
**Contexto:** por qué existe, en dos líneas.
**Qué hacer:** concreto. Sin "etc.".
**Aceptación:** casillas verificables, no opinables.
**Cómo se prueba:** el comando o el procedimiento exacto.
**Fuera de alcance:** lo que NO se toca.
```

### Antipatrones

| Mal | Por qué | Bien |
|---|---|---|
| "Implementar el combate" | No se puede verificar ni terminar | "Aplicar daño por raycast de escopeta" |
| "Mejorar el movimiento" | Opinable | "Limitar la cámara vertical a ±90°" |
| "Arreglar bugs" | No es una tarea | Un ticket por bug con pasos de reproducción |
| "Hacerlo escalable" | Especulativo | Resolver el caso que existe hoy |
