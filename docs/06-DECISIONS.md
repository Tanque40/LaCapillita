# 06 — Bitácora de decisiones

> Una decisión sin registrar se vuelve a discutir cada tres semanas. Este
> archivo hace que una sesión nueva de IA (o tú en enero) no reabra lo cerrado.

Formato: contexto, opciones, elección, consecuencia. Nunca se borra una entrada;
si cambias de opinión, añades una nueva que reemplaza a la anterior.

---

## ADR-001 — Engine: Unreal Engine 5
**Fecha:** 2026-09-20 · **Estado:** ~~reemplazada por ADR-005~~

**Contexto.** Perfil: cómodo con C++, acceso a Mac (Apple Silicon) y a PC con
Windows, objetivo doble de indie comercial y empleabilidad.

**Opciones.**
- *Godot 4* — todo el proyecto es texto (`.tscn`, `.gd`), lo que lo hace el
  engine más legible para una IA; gratis sin regalías; mercado laboral casi
  inexistente; 3D aún flojo.
- *Unity 6* — punto medio, mercado laboral amplio en móvil y mediano formato,
  MCP oficial en el paquete AI Assistant; escenas en YAML, semi-legibles; secuela
  de la crisis de confianza de 2023.
- *Unreal Engine 5.8* — C++ real, MCP oficial de Epic (experimental) desde 5.8,
  el mercado laboral mejor pagado, gratis hasta el primer millón de dólares
  brutos por producto y 5% después.

**Decisión.** Unreal Engine 5, con C++ como lenguaje principal.

**Consecuencias.**
- (+) La habilidad que construyo es la más escasa y mejor pagada del mercado.
- (+) C++ es texto: la IA puede leerlo, escribirlo y testearlo de verdad.
- (−) Iteración más lenta que Godot o Unity. Builds pesadas.
- (−) Los `.uasset` son binarios y quedan fuera del alcance de la IA. Se mitiga
  con la regla de `CLAUDE.md` §3: la lógica vive en C++, no en Blueprints.
- (−) Es el engine más caro en tiempo para un desarrollador en solitario. Si en
  seis meses el objetivo comercial pesa más que el laboral, reevaluar.

---

## ADR-002 — La lógica de gameplay vive en C++, no en Blueprints
**Fecha:** 2026-09-20 · **Estado:** ~~reemplazada por ADR-005~~ (sin objeto fuera de Unreal)

**Contexto.** Los Blueprints se guardan como binarios; no hay diff, no hay
revisión de código, no hay test de texto, y una IA no puede trabajar con ellos.

**Decisión.** Blueprints solo como capa delgada sobre clases C++: asignar
assets, ajustar `UPROPERTY` expuestas, conectar animación, VFX y layout de UI.

**Consecuencias.** Más lento al empezar, mucho más rápido a los tres meses.
Además es exactamente lo que un estudio quiere ver en un portafolio.

---

## ADR-003 — Control de versiones
**Fecha:** 2026-09-21 · **Estado:** aceptada

**Contexto.** Revisada tras el cambio a Godot (ADR-005). El planteamiento
original comparaba Git LFS contra Perforce porque Unreal genera binarios grandes
y constantes. En Godot el proyecto entero — escenas, recursos, scripts,
configuración — es texto, así que el problema desaparece.

**Decisión.** Git normal. Git LFS **solo** para los binarios de arte y audio
(`*.png`, `*.wav`, `*.ogg`, `*.glb`), no para el proyecto. Perforce queda
descartado: no hay nada aquí que lo justifique.

**Consecuencias.**
- (+) Diffs legibles de todo el proyecto, incluidas las escenas. Puedes revisar
  lo que cambió una IA sin abrir el editor.
- (+) Ramas baratas de verdad: puedes probar una mecánica en una rama y tirarla.
- Añadir al `.gitignore`: `.godot/`, `export_presets.cfg` (lleva credenciales),
  `*.translation`, y la carpeta de builds.

---

## ADR-004 — Lumen y Nanite desactivados por defecto
**Fecha:** 2026-09-21 · **Estado:** ~~reemplazada por ADR-005~~ (sin objeto fuera de Unreal)

**Contexto.** Hardware real: Mac M5 Pro con 24 GB unificada (principal) y laptop
Windows con Ryzen 9 serie 4000 y RTX 2060 de ~6 GB (secundaria). Epic recomienda
32 GB de RAM y 8 GB de VRAM para el editor; ambas máquinas quedan por debajo. La
RTX 2060 cumple justo el mínimo de Nanite y Lumen (serie RTX-2000 o superior),
pero cumplir el mínimo no es poder usarlo con holgura.

Un proyecto nuevo de UE5 activa Lumen, Nanite y TSR por defecto. Esa
configuración es la causa más común de que un proyecto de principiante vaya a
rastras, tarde una eternidad en compilar shaders y se vuelva imposible de iterar.

**Opciones.**
- Dejar los valores por defecto y sufrir la iteración.
- Apagar Lumen y Nanite; iluminación horneada o dinámica simple, static meshes
  con LODs manuales, antialiasing distinto de TSR (que además va mal en Apple
  Silicon).

**Decisión.** Apagados. SM6 se deja activado por si se reactivan más adelante.

**Consecuencias.**
- (+) Iteración mucho más rápida en ambas máquinas y menos tiempo de compilación
  de shaders, que es donde se va el día.
- (+) Empuja hacia un estilo estilizado y contenido, que es el correcto para un
  proyecto en solitario aunque el hardware fuera mejor.
- (−) Se renuncia a la iluminación global dinámica y a la geometría densa. Si el
  juego llega a exigirlas de verdad, se reabre con un ADR nuevo y con una prueba
  de rendimiento en la laptop, no por preferencia estética.

---

## ADR-005 — Cambio de engine: de Unreal Engine 5 a Godot 4
**Fecha:** 2026-09-21 · **Estado:** aceptada · **Reemplaza a:** ADR-001, ADR-002, ADR-004

**Contexto.** La ADR-001 eligió Unreal optimizando para **empleabilidad**. Un día
después la prioridad declarada cambió: **publicar juegos indie y ganar dinero
pesa más que conseguir empleo en un estudio.** El criterio de decisión es otro,
así que la decisión también.

Datos que enmarcan el cambio: la mediana de ingresos brutos de un juego indie en
Steam está entre 5.000 y 15.000 dólares de por vida, con 500 a 2.000 copias; la
mitad inferior no llega a 15.000 y solo el 5% supera el millón. Con esa
distribución, lo que mueve la aguja no es la calidad del engine sino el **número
de intentos terminados** y lo que se aprende del mercado en cada uno.

**Decisión.** Godot 4.7, GDScript con tipado estático.

**Por qué, en orden de peso.**
1. **Iteración.** Sin muro de compilación de shaders ni builds de C++ de minutos.
   En el mismo tiempo caben tres juegos pequeños en vez de uno.
2. **Todo es texto** (`.tscn`, `.tres`, `.gd`). Un agente de IA lee y escribe el
   proyecto completo y puede hacer diff de lo que rompe. En Unreal, la mitad del
   proyecto es binario e inalcanzable. Siendo el trabajo asistido por IA una
   premisa del proyecto, esto pasa de ventaja a razón principal.
3. **Hardware.** Mac M5 Pro con 24 GB unificada y laptop con RTX 2060 de 6 GB,
   ambas por debajo de lo recomendado por Epic. Godot no las exige.
4. **2D.** Coordenadas 2D reales, no 3D con cámara ortográfica. El 2D de Unreal
   está abandonado, y el 2D es donde vive la mayoría del éxito indie en solitario.
5. **Tamaño de build y fricción de publicación** mucho menores.

**Lo que se pierde, asumido conscientemente.**
- **Consolas.** No vienen de fábrica; se pasa por W4 Consoles (~2.000 USD/año por
  todas las plataformas en el tier de entrada). Problema del año tres.
- **El seguro de empleabilidad.** El mercado laboral de Godot es delgado. Se
  acepta porque ya hay una carrera estable fuera de los videojuegos y porque un
  juego publicado y vendido pesa más en un portafolio que un vertical slice sin
  terminar.
- **Rendimiento 3D de gama alta.** Fuera del alcance previsto de todos modos.

**Lo que NO se pierde.** La arquitectura de gameplay — estados, componentes,
desacoplar sistemas — transfiere entera. C++ sigue disponible vía GDExtension si
algún cuello de botella lo justifica, y GDScript se aprende en un fin de semana
viniendo de C++.

**Punto de reevaluación.** Si en algún momento el objetivo vuelve a ser el empleo
en un estudio, se reabre con un ADR nuevo. El coste de haber pasado por Godot es
bajo; el de no haber publicado nada, no.

---

## ADR-006 — Código en inglés, documentación en español, juegos bilingües
**Fecha:** 2026-09-21 · **Estado:** aceptada

**Contexto.** Proyecto de un desarrollador hispanohablante con intención de
vender fuera de México.

**Decisión, en tres partes.**

1. **Todo el código en inglés**: archivos, carpetas, escenas, nodos, clases,
   variables, funciones, señales, claves de traducción, ramas y commits. Sin
   acentos ni ñ en identificadores, aunque GDScript los acepte.
2. **Toda la documentación en español**: `docs/`, `CLAUDE.md` y los comentarios
   explicativos dentro del código.
3. **Todos los juegos soportan inglés y español desde la primera línea**, no como
   una fase al final.

**Por qué.**
- El código en inglés se puede publicar, enseñar y pegar en un foro sin traducir.
  Toda la API de Godot está en inglés y mezclar idiomas en una línea se lee mal.
- La documentación en español es la que se piensa y se discute; traducirla no
  aporta nada y frena.
- El inglés multiplica el mercado alcanzable. Retrofitear i18n cuesta días;
  hacerlo desde el principio cuesta minutos. La única manera de que salga gratis
  es que sea obligatorio desde el primer prototipo, incluido el que se tira.

**Consecuencias.**
- Ninguna cadena visible para el jugador se escribe literal: siempre una clave de
  traducción. Las reglas operativas están en `CLAUDE.md` §3 y §8.
- La definición de "hecho" incluye que el texto exista en los dos idiomas.
- Godot no soporta pluralización: singular y plural son claves distintas.
- Coste real estimado en el juego #1: unas 2 horas. Es el seguro más barato del
  proyecto.

---

## ADR-007 — Un repositorio de git por juego
**Fecha:** 2026-09-21 · **Estado:** aceptada

**Contexto.** El repo se creó con la raíz en `GAMES/`, que es el contenedor de
todos los proyectos. Con un segundo juego, ambos compartirían historia, etiquetas
y numeración de versiones sin tener nada que ver entre sí.

**Decisión.** La raíz del repositorio es la carpeta del juego
(`GAMES/la-capillita/`). `GAMES/` no es un repositorio: es el vault de Obsidian
y el contenedor.

**Consecuencias.**
- La documentación y `CLAUDE.md` viven **dentro** del repo del juego, no fuera.
  Describen este juego y se versionan con él.
- Un proyecto nuevo no hereda nada automáticamente: se copian `CLAUDE.md`, las
  plantillas de `docs/`, `run_tests.sh` y el addon, y se adaptan. Hay duplicación
  y es deliberada — es más barata que cualquier mecanismo para compartirlos.
- Las decisiones que valen para todos los juegos (ADR-003, 005, 006 y esta) se
  arrastran al repo siguiente como entradas heredadas.
- Cada juego puede etiquetar `v1.0` sin colisionar con los demás.

**Nota sobre la migración.** Re-enraizar con `git filter-branch
--subdirectory-filter` conserva la historia, pero **despliega el árbol reescrito
en la raíz de trabajo antigua** al terminar. Eso movió todos los archivos a
`GAMES/` y borró lo que no estaba en el árbol nuevo, incluida la configuración de
Obsidian. Se recuperó el proyecto desde los objetos de git; la configuración del
vault se perdió. Si vuelve a hacer falta, hay que hacer copia de lo que esté
fuera del subdirectorio **antes** de ejecutarlo.

---

## ADR-008 — Claude escribe el código, Bruno revisa y valida
**Fecha:** 2026-09-24 · **Estado:** aceptada

**Contexto.** Tres tareas estimadas en 11 h costaron 1 h de Bruno porque Claude
escribió el código. Eso plantea una tensión real: `00-PITCH.md` dice que el juego
#1 "existe para aprender", y si Claude escribe cada línea, el juego se publica
pero el aprendizaje no ocurre.

**Opciones.** Claude escribe las pruebas en rojo y Bruno implementa (máximo
aprendizaje, más lento) · Claude escribe el código y Bruno revisa y valida
(máxima velocidad) · mixto por tarea.

**Decisión.** Claude escribe el código. Bruno revisa, prueba y valida el feel.

**Consecuencias.**
- Se publica antes y con menos fricción.
- **El canal de aprendizaje pasa a ser la revisión**, no la escritura. Por eso el
  código lleva comentarios que explican *por qué*, no *qué*, y por qué se
  descartó la alternativa obvia — el comentario de `approach_velocity` sobre por
  qué no se hace eje por eje es el modelo a seguir.
- Se acepta explícitamente que al terminar el juego #1 Bruno sabrá dirigir un
  proyecto de Godot mejor de lo que sabrá escribirlo desde cero.
- Reversible por tarea: basta con pedir las pruebas en rojo en cualquier momento.

---

## ADR-009 — Pipeline de niveles: Blender → `.glb` con colisiones por sufijo
**Fecha:** 2026-10-14 · **Estado:** aceptada

**Contexto.** La capilla (T-003) se modeló en Blender con el MCP en vez de con
CSG dentro de Godot, en parte para ensayar el pipeline que el juego #2 va a
necesitar. `05-ASSETS.md` dejaba pendiente elegir entre `.glb` y `.blend`.

**Opciones.** CSG en el `.tscn` (todo texto, sin pipeline) · importar el `.blend`
directamente (cómodo, pero ata el proyecto a tener Blender instalado) · exportar
`.glb`.

**Decisión.**
- Se exporta **glTF 2.0 binario (`.glb`)**. El `.blend` fuente se guarda al lado
  en una carpeta `source/` con un `.gdignore`, para que Godot no intente
  importarlo.
- **Colisión por sufijo de nombre:** cada objeto de Blender que deba chocar se
  llama `algo-col`; al importar, Godot le crea un `StaticBody3D` con forma
  trimesh. Nada de colisiones puestas a mano en el editor.
- La navmesh es un **recurso aparte** (`scenes/chapel_navmesh.tres`), no un
  subrecurso del `.tscn`, para que el diff de la escena siga siendo legible.
  Se hornea desde colisiones estáticas.
- **Celda de navegación de 0.1 m** (`navigation/3d/default_cell_size` y
  `default_cell_height` en `project.godot`). Con el valor por defecto de 0.25 m,
  los vanos de 1.2–1.5 m y las rampas de 1.75 m de la torre desaparecían de la
  malla y el coro quedaba inalcanzable — lo detectó `test_chapel.gd`.
- Agente de navegación: radio **0.5** (el cuerpo mide 0.4; los 10 cm de margen
  evitan que las rutas rocen las esquinas y los zombis se empotren en los
  marcos), alto 1.8, escalón 0.3, pendiente 40°.
- Git LFS para `*.glb`, `*.blend`, `*.png`, `*.wav`, `*.ogg`, como pedía
  ADR-003 y no estaba configurado.

**Consecuencias.**
- (+) El nivel se edita en Blender y se reexporta sin tocar el `.tscn`.
- (+) Celda fina = navmesh precisa en pasillos estrechos; el horneado tarda un
  poco más y la malla pesa ~23 KB. Irrelevante a este tamaño.
- (−) Los binarios no tienen diff: la verdad del nivel vive en el `.blend`.
  Reexportar y re-hornear es un paso manual que hay que recordar.
- (−) Las colisiones trimesh son huecas: la navmesh aparece también "dentro" de
  las rampas macizas y encima de los techos. Islas inalcanzables, aceptadas.

---

## ADR-010 — Capas de física: los enemigos no chocan entre sí
**Fecha:** 2026-10-14 · **Estado:** aceptada

**Contexto.** Con diez zombis persiguiendo, los que tenían que pasar por la
torre (puerta de 2 m, rampas de 1.75 m) se empujaban entre sí y se taponaban:
solo 3 de 10 llegaban al coro. Hasta ahora todo vivía en la capa 1.

**Opciones.** Evitación RVO del `NavigationAgent3D` (los aparta entre sí, pero
no conoce las paredes y en pasillos estrechos los empuja contra ellas) ·
pasillos más anchos (no arregla el tapón, solo lo retrasa) · que los zombis no
colisionen entre ellos, que es lo que hace la mayoría de juegos de hordas.

**Decisión.** Tres capas con nombre en `project.godot`:

| Capa | Nombre | Quién vive ahí | Choca con (máscara) |
|---|---|---|---|
| 1 | `world` | La capilla y todo lo estático | — |
| 2 | `player` | El jugador | `world` + `enemies` |
| 3 | `enemies` | Los zombis | `world` + `player` |

Los rayos de la escopeta usan la máscara por defecto (todas las capas), así
que siguen dando a todo.

**Consecuencias.**
- (+) Los tapones desaparecen: 10 de 10 llegan al coro y al campanario.
- (−) Sin nada más, los zombis se funden: jugando, después de saltar desde el
  campanario los diez acabaron en el mismo punto exacto y parecían uno solo.
  Se resolvió con **separación suave**: cada zombi detecta a sus vecinos con
  un `Area3D` (máscara `enemies`) y se aparta de ellos hasta
  `separation_speed` m/s (`zombie.tres`, 2.5). No es colisión, así que no
  vuelve a taponar la torre. Se prefirió a RVO porque RVO no ve las paredes y
  en la torre los empujaría contra ellas.
- Cualquier entidad nueva tiene que elegir su capa y su máscara a propósito.

---

## ADR-011 — Separar el desbloqueo de la puerta del final de partida

**Estado** — Aceptada.

**Contexto** — El jugador todavía puede perder mientras vuelve a la entrada
con las tres veladoras encendidas. El reinicio de T-011 ya funcionaba en pausa.

**Decisión** — `WinCondition` registra índices únicos y evalúa el cruce sin
depender de la escena. En la capilla, una instancia de `ExitDoor` sustituye la
puerta provisional del modelo importado. Conservamos la malla de navegación y
desactivamos la puerta provisional y su colisión en la escena. La nueva salida
libera el paso al terminar la animación y avisa cuando cruza el jugador.

**Consecuencias** — `Game` conserva el primer resultado si coinciden derrota
y victoria. Ambas comparten `EndScreen`, el manejo de entradas en pausa y la
recarga completa. Si se sustituye el modelo de la capilla, hay que revisar el
hueco bajo el coro y probar que el jugador atraviesa la puerta abierta.

---

## ADR-012 — Una reacción corporal por zombi y disparo

**Estado** — Aceptada.

**Contexto** — Varios perdigones de una descarga pueden alcanzar al mismo
zombi. Reproducir un clip de cuerpo entero durante la persecución detiene la
marcha visual mientras el agente continúa avanzando.

**Decisión** — `Weapon` agrupa los impactos por componente `Health` y aplica
el daño total con la posición media de esos impactos. Si sobrevive, `Health`
emite `wounded`. El zombi elige el clip según el lado en su espacio local.
Para daño sin posición usa el clip central.

**Consecuencias** — Cada blanco recibe una actualización de vida por descarga.
`HitReaction` usa `SkeletonModifier3D` para superponer la reacción al movimiento
del torso y los brazos. Solo mezcla las piernas en reposo. El ataque mantiene
su ritmo y la muerte cancela la reacción de inmediato.

---

## ADR-013 — Separar los efectos de impacto de la reacción corporal

**Estado** — Aceptada.

**Contexto** — Un disparo letal debe producir la salpicadura y apagar los
ojos aunque `Death` sustituya la reacción de T-018. Reponer vida tampoco
debe producir efectos.

**Decisión** — `Health.damaged` incluye el punto y si el daño fue letal.
`wounded` sigue reservado al daño no letal. Cada zombi reutiliza un
`MultiMesh` para las gotas, las motas y los dos halos. Los halos siguen
la pose final de la cabeza. El material de la piel recibe parámetros por
instancia para evitar iluminar a toda la horda.

**Consecuencias** — El arma avisa una sola vez por descarga con impacto. Si
hay perdigones en el cuerpo y en la pared, se oye el impacto corporal. El
jugador conserva la orientación de la cámara y de los rayos al sacudirse la
imagen. Si cambia el modelo de la cabeza, revisar los centros de los ojos
en `ImpactBurst.EYES`.

---

## ADR-014 — Animar la escopeta dentro de la cámara

**Estado** — Aceptada.

**Contexto** — La animación de la marcha y el retroceso deben seguir la
vista del jugador sin mover los rayos de la escopeta ni la interacción con
las veladoras. Las paredes cercanas pueden tapar parte del modelo.

**Decisión** — `ShotgunView` es hijo de `Camera3D`. Se balancea según la
distancia horizontal recorrida y recibe los giros del jugador. Solo la señal
`Weapon.fired` inicia el retroceso y alterna el fogonazo de cañón. El modelo
y el fogonazo usan una franja de profundidad junto al plano cercano. El HUD
se dibuja encima. La malla carece de colisión y no proyecta sombras.

**Consecuencias** — La vista compensa el desplazamiento de cámara de T-014
y se oculta al cambiar a otra cámara. Se mantienen cadencia, dispersión,
daño, cartuchos y origen de los rayos. Al cambiar de renderizador, comprobar
el orden de las superficies y la vista junto a la puerta y el altar.

---

## ADR-015 — Usar Compatibility ajustado en la versión web

**Estado** — Aceptada.

**Contexto** — La comparación T-032 mostró una pérdida de detalle en las
sombras y un rectángulo naranja sobre la escopeta en Compatibility.

**Decisión** — Usar el ajuste de Web en `project.godot`. En Compatibility,
la capilla usa luz ambiental 0.54 y sol 1.30. Se aplica la curva de color
del ensayo a la cal, los pigmentos, la escopeta, las veladoras y los zombis.
La intensidad del fogonazo multiplica el color aditivo para que, en reposo,
su aporte sea cero. Forward+ conserva los valores originales.

**Consecuencias** — El preset Web exporta en un solo hilo. La partida
empieza al confirmar la captura del puntero y soltar el clic. Si el navegador
libera el puntero, se pausa hasta el siguiente clic. La pantalla de fin
mantiene el control del reinicio. Se validó en Chrome y se reservó la
prueba en otros navegadores y en itch.io para T-034.

---

## ADR-016 — Preparar los efectos de Web antes del primer clic

**Estado** — Aceptada.

**Contexto** — Safari enlazaba programas WebGL al aparecer el primer zombi,
al encender las veladoras y al abrir y cruzar la puerta. En T-033 la
última veladora coincidió con un intervalo de 59 ms en la primera partida.

**Decisión** — En Web, mostrar una cubierta opaca y dibujar los efectos en
la cámara de juego con la simulación pausada. Esperar cuadros dibujados,
restaurar el estado visual y habilitar el clic de entrada. Conservar una
marca en el viewport raíz para omitir la precarga al reiniciar la escena.

**Consecuencias** — El primer arranque asume el coste de preparación. Las
veladoras conservan su estado, la barrera permanece activa y los efectos
de prueba se retiran sin gastar munición ni iniciar audio. Si se añaden
materiales o luces, repetir [la comparación en Safari](validation/t035/README.md).

---

## ADR-___ — _(plantilla)_
**Fecha:** · **Estado:** propuesta | aceptada | reemplazada por ADR-___

**Contexto.**

**Opciones.**

**Decisión.**

**Consecuencias.**
