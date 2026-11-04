# 04 — Backlog · Juego #1 "Chapel"

> Una tarea bien escrita es la diferencia entre que la IA te ahorre un día o te
> cueste dos. La prueba: **¿puedo saber sin discutir si está hecha o no?**

**Presupuesto: 60 h (12 semanas × 5 h). Estimado: 50 h.** Código en inglés,
documentación en español, todo texto con clave de traducción (`CLAUDE.md` §3 y §8).

**Anota tus horas reales en la columna `real`.** Es el único modo de saber tu
velocidad y dimensionar el juego #2 con datos.

| Tarea | Est. | Real | Estado |
|---|---|---|---|
| T-001 Montar el proyecto | 4 h | 0 h* | **hecha** |
| T-002 Controlador en primera persona | 5 h | 1 h* | **hecha** |
| T-003 Blockout de la capilla | 3 h | | **hecha** |
| T-004 Componente de vida | 2 h | 0 h* | **hecha** |
| T-005 Escopeta | 4 h | 0 h* | **hecha** |
| T-006 Zombi que navega | 5 h | | **código listo · falta que lo valides** |
| T-007 El zombi golpea | 2 h | | **hecha** |
| T-008 El zombi muere | 1 h | | **hecha** |
| T-009 Oleadas | 4 h | | **hecha** |
| T-010 HUD | 3 h | | **código listo · falta que lo veas** |
| T-011 Morir y reiniciar | 2 h | | pendiente |
| T-012 Veladoras | 3 h | | pendiente |
| T-013 Puerta y victoria | 2 h | | pendiente |
| T-014 Game feel | 5 h | | pendiente |
| T-015 Exportar y publicar | 5 h | | pendiente |
| | **50 h** | | |

\* Horas **tuyas**. Claude escribió el código de T-001, T-002 y T-004; lo tuyo
fue probar, reportar y validar el feel.

## Lo que dicen las horas reales — y lo que NO dicen

Tres tareas estimadas en 11 h consumieron **1 h tuya**. Eso **no** significa que
vayas once veces más rápido. Significa que la tarea cambió de naturaleza: la
estimación era para *escribirlo tú como principiante*, y lo que hiciste fue
probar y corregir.

**La restricción se movió de sitio.** Ya no son tus horas de escribir código:
son tus horas en lo que solo tú puedes hacer, más el tiempo de revisar lo que
yo escribo. Repartiendo lo que queda:

| | Tareas | Estimado |
|---|---|---|
| Verificable sin ti (lógica pura) | T-005, T-008, T-009, T-013 y parte de T-007 | ~13 h |
| **Solo tú** (espacial, visual, feel, publicar) | T-003, T-006, T-010, T-012, T-014, T-015 | ~24 h |

A 5 h por semana, tus 24 h son unas cinco semanas más el tiempo de revisión.
**El 13 de diciembre deja de ser apretado.** No lo muevo todavía: primero
queremos ver horas reales tuyas en T-003, que es la primera que es enteramente
tuya y por tanto la primera medición honesta.

Las tres primeras tardarán más de lo estimado porque estás aprendiendo el motor.
Las últimas, menos. No ajustes la fecha por las primeras.

---

### T-001 — Montar el proyecto · 4 h · ✅ HECHA (2026-09-21)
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

### T-002 — Controlador en primera persona · 5 h · ✅ HECHA (2026-09-24)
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

**Ronda 1 de feedback (2026-09-24).** Reportaste tirones al cambiar de dirección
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

### T-003 — Blockout de la capilla · 3 h · ✅ HECHA (2026-10-14, la hizo Claude, validada por Bruno)
**Depende de:** T-002 · **Archivos:** `assets/chapel/chapel_blockout.glb`,
`assets/chapel/source/chapel_blockout.blend`, `scenes/chapel.tscn`,
`scenes/chapel_navmesh.tres`, `scenes/dev_chapel.tscn`, `tests/test_chapel.gd`

**Cambió de dueño y de tamaño.** Estaba pensada como tuya y como la primera
medición honesta de tus horas; la modeló Claude en Blender dirigido por ti, así
que **ya no mide tu velocidad**. La siguiente medición honesta es T-006 o T-010.
Además creció respecto a la spec original (ver `03-SCOPE.md`, "Cambios de
alcance"): nave de 12 × 28 m con coro de madera, nichos laterales y campanario.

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

### T-004 — Componente de vida · 2 h · ✅ HECHA (2026-09-24, la hizo Claude)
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

### T-005 — Escopeta · 4 h · ✅ HECHA (2026-11-04, validada por Bruno tras el arreglo de node_paths; ver T-009)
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
- [ ] **Se siente bien disparar.** Tuyo.

El reparto de perdigones usa `sqrt(aleatorio)` para el radio. Sin eso se
apelotonan en el centro del cono, porque un disco tiene más área cuanto más
lejos del centro; con sqrt quedan parejos, que es lo que se espera de una
escopeta. Hay prueba de que no salen todos iguales.

`entities/test_target/` es andamiaje del sandbox: cubos que se ponen rojos al
recibir daño y desaparecen al morir, solo para poder verificar el arma a mano.
**Se borraron en T-008** (2026-10-29): ahora se valida disparándole a los zombis.

**Fuera de alcance:** recarga, modelo de arma, animación.

---

### T-006 — Zombi que navega · 5 h · 🔸 CÓDIGO LISTO (2026-10-14), FALTA TU VALIDACIÓN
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
- [ ] **Diez a la vez no bajan de 60 fps en la laptop.** Tuyo: `dev_chapel.tscn`
      ya trae diez persiguiéndote; míralo en el monitor de FPS del depurador en
      la laptop con Windows. En el Mac, en headless, los diez añaden ~1.5 ms de
      física por paso; la medición headless no vale como cifra de fps.
- [ ] **Se ve bien persiguiendo.** Tuyo.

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

### T-007 — El zombi golpea · 2 h · ✅ HECHA (2026-10-29)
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
- [x] **Validado por Bruno** (2026-10-29, log de Godot: 75, 50, 25, 0). En `dev_chapel.tscn`, deja que te alcancen y mira
      `Player/Health/current` en el árbol remoto del depurador: tiene que bajar
      de 25 en 25, uno por segundo por zombi. Todavía no pasa nada al llegar a
      cero; morir y reiniciar es T-011, y la barra de vida es T-010. Mientras
      tanto, cada golpe imprime `[debug] player health: N/100` en la consola
      de Salida (temporal, se borra en T-010). Ojo: el zombi va a 3 m/s y tú a
      5, así que si caminas te escapas; quédate quieto para verlo bajar a 0.

Con 100 de vida y 25 por golpe, un zombi te mata en cuatro golpes y dos en
dos segundos. Es un primer número para ajustar jugando.

---

### T-008 — El zombi muere · 1 h · ✅ HECHA (2026-11-04, validada por Bruno)
**Depende de:** T-005, T-006 · **Archivos:** `entities/zombie/zombie.gd`,
`tests/test_zombie.gd`, `scenes/dev_chapel.tscn`, `scenes/dev_sandbox.tscn`

Al morir, el zombi apaga su física, su golpe y su `AttackArea` en ese mismo
instante, emite `died` y hace `queue_free()`. Así no puede colarse un último
golpe en el frame en que muere.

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
- [ ] **Tuyo:** en `dev_chapel.tscn`, dos tiros de cerca y el zombi desaparece,
      sin nada rojo en la pestaña Errores del depurador. Esto también cierra T-005.

**Dianas borradas:** `entities/test_target/` ya no existe. En `dev_sandbox.tscn`
las tres dianas son ahora tres zombis quietos (sin objetivo y sin navmesh, no
persiguen; pero si te acercas, pegan). En `dev_chapel.tscn` se quitaron las
tres dianas y quedan los diez zombis.

> **Aquí ya hay un juego.** Te mueves, disparas, algo te persigue y se muere.
> Si el 13 de diciembre solo llegaste hasta aquí, publicas esto.

---

### T-009 — Oleadas · 4 h · ✅ HECHA (2026-11-04, validada por Bruno)
**Depende de:** T-008 · **Archivos:** `scenes/game.gd`, `scenes/game.tscn`,
`resources/wave_config.gd`, `resources/waves.tres`, `tests/test_waves.gd`

`scenes/game.tscn` es ya **la escena principal** (F5). Monta la capilla, al
jugador y seis puntos de aparición (`SpawnPoints`): pasillo de la cripta,
bautisterio, confesionario, dos detrás del altar y la base de la torre. Emite
`wave_started(wave_number)` y `wave_cleared(wave_number)`; el HUD (T-010) va a
escuchar la primera. `dev_chapel.tscn` se queda como está, con sus diez zombis
fijos, para probar cosas sueltas.

Números en `waves.tres`: la oleada 1 trae 4 zombis y cada una suma 2 (4, 6, 8,
10…). Nunca hay más de 10 vivos a la vez; los que faltan esperan a que muera
alguno. Sale uno cada 1.5 s, la primera oleada empieza a los 3 s y entre
oleadas hay 6 s de respiro. Solo escala la cantidad; más vida o velocidad por
oleada, si hace falta, se decide jugando.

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
**Jugándolo** (Bruno, 2026-10-29): "no puedo disparar, no hay feedback". Se
disparaba (clic izquierdo), pero el cargador era de 8 y no hay recarga: a los
cuatro zombis el clic dejaba de hacer algo, y sin mira, sonido ni reacción no
se notaba nada. Arreglos:
- La escopeta se **rellena al empezar cada oleada** (`Game._start_next_wave`) y
  el cargador sube de 8 a **24** en `shotgun.tres`. Con 2 tiros por zombi, la
  oleada 5 (12 zombis) ya pide 24 justos: si fallas, te quedas sin balas y la
  oleada no se puede terminar. **Pendiente de decidir** si eso se resuelve con
  recarga automática o con otra regla; ver `03-SCOPE.md`.
- **Mira**: un punto blanco en el centro (`ui/crosshair.tscn`, dentro del
  jugador). El HUD de T-010 se la puede quedar.
- **Destello rojo** en el zombi durante 0.12 s por impacto
  (`test_flashes_when_hit_and_then_stops`).
- La munición sale en la consola como `[debug] ammo: N/24`, igual que la vida;
  se borra en T-010.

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
que un jugador nuevo lo habría sufrido siempre en su primer impacto. Ahora el
destello es un material con las mismas opciones que la piel (solo color) y
reutiliza su shader: el frame del primer impacto mide lo mismo que los demás.
**Regla para T-014:** cualquier efecto nuevo que aparezca a mitad de partida
(partículas, decals, materiales) tiene que compilarse antes, o congela.

- [ ] **Tuyo:** F5 y aguanta tres oleadas. Mira si alguna vez ves a un zombi
      aparecer de la nada, y si el ritmo (4 → 6 → 8, 6 s de respiro) se siente
      bien o aburrido. Todo se ajusta en `waves.tres` sin tocar código. Ojo: si
      llegas a 0 de vida no pasa nada todavía (T-011) y no hay número de oleada
      en pantalla (T-010).

---

### T-010 — HUD · 3 h · 🔸 CÓDIGO LISTO (2026-11-04), FALTA QUE LO VEAS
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
- [ ] **Tuyo:** F5, juega una oleada y dime si se lee bien y si la mira (un
      punto de 4 px) te basta

---

### T-011 — Morir y reiniciar · 2 h
**Depende de:** T-007
- [ ] Al llegar a 0 aparece una pantalla con la oleada alcanzada
- [ ] Una tecla reinicia y todo vuelve al estado inicial
- [ ] Reiniciar cinco veces seguidas no deja errores ni nodos huérfanos
- [ ] Texto con claves, en los dos idiomas

---

### T-012 — Veladoras · 3 h
**Depende de:** T-003 · **Archivos:** `entities/candle/`
- [ ] Tres veladoras interactuables con `E` mirándolas de cerca
- [ ] Al encenderse cambian visiblemente (luz + material) y emiten `lit(index: int)`
- [ ] Encender una ya encendida no hace nada
- [ ] **Se encienden en cualquier orden** — el puzzle de orden es del juego #2

---

### T-013 — Puerta y victoria · 2 h
**Depende de:** T-012 · **Archivos:** `scenes/game.gd`, `tests/test_win_condition.gd`
- [ ] Con las tres encendidas, la puerta se abre de forma visible y audible
- [ ] Cruzarla termina el nivel con pantalla de victoria
- [ ] La lógica de la condición está probada sin instanciar escenas
- [ ] Texto con claves, en los dos idiomas

---

### T-014 — Game feel · 5 h
**Depende de:** T-008
- [ ] Sacudida de cámara al disparar
- [ ] Destello y sonido de disparo
- [ ] Sonido distinto al impactar zombi y al impactar pared
- [ ] Retroalimentación visible al recibir daño

Estas 5 horas cambian más la percepción del juego que una semana de features.
Son las primeras que se recortan si vas tarde, y las que más duele recortar.

---

### T-015 — Exportar y publicar · 5 h
**Depende de:** T-013, T-014
- [ ] Builds de Windows, macOS y Linux que arrancan sin Godot instalado
- [ ] 60 fps en la laptop con RTX 2060
- [ ] El juego arranca en el idioma del sistema y se puede cambiar
- [ ] Licencias de todos los assets anotadas en `05-ASSETS.md`
- [ ] Página de itch.io con capturas, descripción y controles, en inglés y español
- [ ] **Publicado y accesible por URL**
- [ ] Alguien que no seas tú lo jugó entero sin explicaciones

---

## Hecho

_(mueve aquí las tareas terminadas con la fecha y las horas reales.)_

---

## Formato

```markdown
### T-### — Título en imperativo · Xh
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
