# 05 — Assets

> Los binarios son el punto ciego total de la IA: no puede leerlos, ni
> compararlos, ni arreglarlos. Este documento es el mapa que compensa eso.

## Presupuesto artístico

### Cal y tinta

La referencia elegida es [Cal y tinta](validation/t016/concept.png). Partimos
de la arquitectura rural de *La hora de la cal* y del contraste de grabado de
*Estampa de ánimas*. La lámina se generó con la herramienta de imágenes de
OpenAI a partir de las propuestas del proyecto. Sirve de guía visual. Los
modelos del juego se construyeron en Blender y los materiales en Godot.

El dinero del pueblo se ve en dos lugares. La puerta de dos hojas y el
retablo repiten la madera de cedro anaranjado oscuro, las molduras con filo
de oro y el sol radial de la veladora. La altura disponible bajo el coro
obliga a rebajar el arco de la puerta. En el resto de la nave se ven las
reparaciones pendientes, el tabique bajo la cal, el zócalo rojo, el barro y
ocho bancas de tablones estrechos. Tres tienen el respaldo astillado.

| Muestra de referencia | Uso |
|---|---|
| `#170E16` y `#311324` | Negro y ciruela cálido en huecos y sombras |
| `#760721` y `#870922` | Vidrio borgoña y esmalte de la veladora |
| `#9C431F` | Cedro oscuro de altar y portada |
| `#FFBD43` y `#FFE389` | Oro iluminado, rayos y filigrana |
| `#FF8508` y `#FFC121` | Cempasúchil intacto tras la mecha |
| `#EEE1CB` y `#CFB79B` | Ramos secos, pétalos y bordado envejecido |

La [iluminación de la capilla](validation/t021/README.md) proyecta el sol
a través de las cuatro ventanas del oeste. Los once vidrios contribuyen
al volumen precalculado de luz difusa de los materiales de la capilla.
El ajuste `window_gain` de 1,07 aumenta un 7 % el sol directo, los haces
y la luz difusa sin cambiar la iluminación ambiental.
El [quinqué del último servicio](validation/t021/lamps/altar.png) ilumina
el misal y proyecta la sombra de las flores sobre el retablo.
En la cripta, las tres ofrendas de aceite dejan en penumbra la pintura
bajo la cal. El coro conserva la luz natural y el umbral se ilumina al abrir.
Si cambia la arquitectura o el sol, hay que regenerar el volumen.

El vaso conserva el borgoña al arder. La cruz, el corazón y las guías
florales recuerdan un exvoto. El aro de luz y las motas nacen con la llama.
La bandeja colgante usa esmalte granate. Evitar azules y turquesa en estos
materiales. Los ramos blancos a los lados pierden pétalos y el cempasúchil
del altar conserva su color. Los pétalos del piso forman parte del decorado.

Los [nichos, la cripta y el campanario](validation/t020/README.md) usan
cantera, madera y bronce con pigmentos de la misma paleta. El modelo de
detalle se superpone a las colisiones del nivel. Los [tres vitrales](validation/t026/README.md)
repiten la misma sierra. El agua ocupa `Details/FontGlass`, la cueva queda en
`NavigationRegion3D/Blockout/window_choir` y el fuego en `Details/TowerGlass`.
Los dibujos se proyectan sobre el vidrio original y conservan los marcos.

La [pintura entre los nichos](validation/t027/README.md) recupera el Sol,
la montaña y la cueva del coro en pigmento rojizo. El material de
`Chapel/CryptMural` es local a cada partida. La señal `lit` de
`Candles/Crypt` enciende el reflejo en los nichos y revela el dibujo.

El [exvoto de los Ortega](validation/t028/README.md) está en el muro sur
del confesionario. El dibujo de la familia y la capilla se pintó en SVG.
La escena `Offering` añade el óxido en los cantos y dos rótulos sobre la
lámina con las claves `OFFERING_THANKS` y `OFFERING_SIGNATURE`.

Para el zombi se toma como referencia a un campesino del norte de México,
con sombrero de palma, camisa roja de trabajo remangada, cinturón y botas.
Párpados caídos, ojeras, barba crecida y cabeza ladeada sugieren agotamiento.
El ojo negro tiene iris borgoña y un único punto luminoso de oro.

La escopeta de dos cañones lleva madera de nogal, acero oscurecido, una
atadura borgoña y un sol de latón con esmalte en el centro. El guante de
cuero y el puño de tela cruda acompañan el movimiento del arma. En Blender,
los grupos de vértices permiten seleccionar cada parte. El color se pinta
por cara. La coordenada U distingue metal (0.25), madera (0.50) y tela o
cuero (0.75) para aplicar grano, vetas y desgaste en Godot.

#### Comparación en Godot

Las capturas usan cámara de inspección a 1280 × 720 sin interfaz. El encuadre
de la nave incluye un campesino colocado para evaluar la silueta. Repetir en
`scenes/game.tscn` desde la entrada, a un paso de la mesa y bajo el coro.

| Comprobación | Capturas |
|---|---|
| Separación entre zombi, pasillo y retablo | [Nave](validation/t016/nave.png) · [Altar](validation/t016/altar.png) |
| La aureola aparece solo al encender la mecha | [Apagada](validation/t016/off.png) · [Encendida](validation/t016/lit.png) · [Colgante](validation/t016/loft.png) |
| Contraste del altar con el abandono de la nave | [Ramos secos](validation/t016/flowers.png) · [Bancas](validation/t016/pews.png) |
| Las hojas separan el sol y despejan la salida | [Cerrada](validation/t016/door.png) · [Abierta](validation/t016/open.png) |

## Fuentes

| Fuente | Qué hay | Licencia | Coste |
|---|---|---|---|
| Kenney.nl | 2D y low-poly 3D, enorme y coherente | CC0 | Gratis |
| itch.io (asset packs) | Pixel art y 2D, mucha calidad | Revisar por paquete | Mixto |
| OpenGameArt | De todo, calidad irregular | Revisar por asset | Gratis |
| Poly Pizza | Low-poly 3D | CC0 / CC-BY | Gratis |
| Sketchfab | 3D de todo tipo | Revisar por modelo | Mixto |
| Freesound / Pixabay | Audio | Revisar por archivo | Gratis |

CC0 es tu mejor amigo: sin atribución, sin ataduras, sin sorpresas al publicar.

**Regla:** anota la licencia **el día que descargas el asset**, no antes de
publicar. Si no está anotada aquí, no entra en la build de release. Esto no es
burocracia: es lo que te evita retirar el juego de Steam.

## Manifiesto

| Asset | Tipo | Fuente | Licencia | Estado | Usado en |
|---|---|---|---|---|---|
| `assets/chapel/chapel_blockout.glb` (+ `source/chapel_blockout.blend`) | Nivel base y colisiones | Hecho por Claude en Blender vía MCP | Propio | Base de navegación | `scenes/chapel.tscn` |
| `assets/chapel/furnishings.glb` (+ `source/furnishings.blend`) | Bancas, portal, retablo, flores y máscara de sombras | Blender, pintura por vértice | Propio | Integrado | `scenes/chapel.tscn` |
| `assets/chapel/chapel_details.glb` (+ `source/chapel_details.blend`) | Pila, paloma, confesionario, nichos, lápidas, campana, vigas, cenefas y marcos | Blender, pintura por vértice | Propio | Integrado | `scenes/chapel.tscn` |
| `assets/chapel/offering/` | Exvoto de los Ortega | Dibujo SVG y shader originales, fuentes del sistema | Propio | Integrado | `scenes/chapel.tscn`, `translations/strings.csv` |
| `assets/chapel/crypt/` | Pintura bajo la cal | Dibujo SVG, shader y animación de luz originales | Propio | Integrados | `scenes/chapel.tscn`, `scenes/game.tscn` |
| `assets/chapel/lamps/last_service.glb` y `source/last_service.blend` | Quinqué, misal, cinta, candelero caído, pétalos y cera | Blender | Propio | Integrados | `last_service.tscn` |
| `assets/chapel/lamps/sanctuary_lamp.glb` y `assets/chapel/source/sanctuary_lamp.blend` | Lámpara del Santísimo, vidrio rubí, latón y cadenas | Blender y shaders originales `ruby.gdshader` y `brass.gdshader` | Propio | Alternativa inactiva | `sanctuary_lamp.tscn` |
| `assets/chapel/lamps/niche_lamp.glb` y `source/niche_lamp.blend` | Lámpara de barro, vidrio, repisa y flores secas | Blender | Propio | Tres instancias | `niche_lamp.tscn` |
| `assets/chapel/atmosphere/` | Luz diurna, haces de sol y polvo | Volumen 3D precalculado, dos MultiMesh y shaders originales | Propio | Integrados | `scenes/chapel.tscn`, `scenes/chapel.gd` |
| `assets/chapel/glass/` | Agua, refugio y fuego | Tres dibujos SVG y shader de vidrio originales | Propio | Integrados | `scenes/chapel.tscn` |
| `assets/chapel/limewash.gdshader`, `pigment.gdshader` | Cal, tabique, losetas, madera, vidrio y pigmentos | Shaders originales | Propio | Integrados | `scenes/chapel.tscn`, puerta |
| `entities/candle/enamel.gdshader`, `flame.gdshader` | Vidrio, oro, llama y aureola | Shaders originales | Propio | Integrados | Veladoras |
| `entities/zombie/farmhand.glb` (+ `source/farmhand.blend`) y `farmhand.gdshader` | Campesino de 2 668 triángulos, pintura por vértice, grano procedural y ojos emisivos | Modelo y shader originales | Propio | Con esqueleto de 16 huesos y siete clips | `entities/zombie/zombie.tscn` |
| `entities/candle/votive.glb` (+ `source/votive.blend`) | Veladora borgoña, filigrana, corazón y cempasúchil | Modelo original en Blender | Propio | Integrado | `entities/candle/candle.tscn` |
| `entities/wax_seal/seal.glb` (+ `source/seal.blend`) | Sello de cera borgoña con corazón votivo, diez gajos y filigrana dorada | Modelo original en Blender, esmalte de la veladora | Propio | [Video de ruptura](validation/t037/sellos.mp4) | `entities/wax_seal/wax_seal.tscn` |
| `entities/candle/hanger/hanger.glb` (+ `source/hanger.blend`) | Bandeja con cadenas y aureola de latón | Modelo original en Blender | Propio | Integrado | `scenes/game.tscn` |
| `ui/defeat_emblem.svg` | Calavera con flores y rayos | Dibujo vectorial original de La Capillita | Propio | Integrado | `ui/end_screen.tscn` |
| `entities/exit_door/leaf.glb` (+ `source/leaf.blend`) | Hoja de cedro, relieve solar y filos dorados | Modelo original en Blender | Propio | Integrado | `entities/exit_door/exit_door.tscn` |
| `entities/exit_door/dawn.gdshader` | Resplandor dorado del umbral, con rayos y textura de grabado | Shader original | Propio | Integrado | `entities/exit_door/exit_door.tscn` |
| `entities/player/shotgun/shotgun.glb`, `source/shotgun.blend`, `finish.gdshader` y `flare.gdshader` | Escopeta y brazo de apoyo, 4 618 triángulos en una superficie y fogonazo en un plano | Blender y shaders originales | Propio | [Video en primera persona](validation/t019/shotgun.mp4) | `entities/player/shotgun/shotgun_view.tscn` |
| `assets/audio/chapel/moan1.wav` a `moan4.wav` | Gemidos de los campesinos | [Darsycho · zombie moans.ogg](https://freesound.org/people/Darsycho/sounds/442123/) · Cuatro fragmentos editados en mono, con fundidos y reverberación | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | Integrados, 24 kHz | `scenes/chapel_audio.gd` |
| `assets/audio/chapel/tile*.wav`, `boards*.wav`, `drag*.wav` | Pisadas en baldosa y madera, arrastre de los campesinos | Síntesis original de impactos, grano y resonancias | Propio | Dos variantes por tipo, 24 kHz | `scenes/chapel_audio.gd`, `entities/zombie/zombie.gd` |
| `assets/audio/chapel/wind.wav`, `timber.wav`, `bronze.wav` | Viento en bucle estéreo, madera que cruje y campana ambiental | Síntesis original de ruido filtrado, fricción y parciales de bronce | Propio | Integrados, 24 kHz | `scenes/chapel_audio.tscn` |
| `assets/audio/chapel/buried_bell.wav` | Cuarta campanada bajo la capilla | Campana generada con OpenAI Sound, afinada más grave y mezclada con la resonancia original de la cripta | Generado y editado para el proyecto | Mono a 24 kHz, [video y pruebas](validation/t030/README.md) | `scenes/fourth_bell.gd`, `scenes/chapel.tscn` |
| `assets/audio/chapel/foundation_hit.wav` | Golpe bajo la capilla | Síntesis original de impacto y piedra | Propio | Mono a 24 kHz, [video y pruebas](validation/t030/README.md) | `scenes/fourth_bell.gd`, `scenes/chapel.tscn` |
| `assets/chapel/atmosphere/falling_lime.gdshader` | Cal que cae de las vigas | Partículas procedurales agrupadas en un MultiMesh | Propio | Compatibility y Forward+ | `scenes/fourth_bell.gd` |
| `assets/audio/chapel/crypt_knocks.wav` | Golpes amortiguados, tierra suelta y gravilla | Síntesis original de impactos, resonancias y ruido filtrado con reverberación | Propio | Mono a 24 kHz, [video y pruebas](validation/t029/README.md) | `scenes/chapel.tscn`, `assets/chapel/crypt/knocks.gd` |
| `assets/audio/chapel/defeat.wav` | Latidos de derrota | Síntesis original | Propio | Integrado, 24 kHz | `scenes/chapel_audio.gd` |
| `assets/audio/chapel/escape.wav` | Viento y campanas lejanas al escapar | Viento propio y campana de OpenAI Sound de T-030, con variaciones de registro, distancia y dirección | Generado y editado para el proyecto | Estéreo a 24 kHz, [video y pruebas](validation/t031/README.md) | `scenes/chapel_audio.gd` |
| `assets/audio/shotgun.wav`, `flesh.wav`, `masonry.wav` | Escopeta, impacto corporal y golpe contra la mampostería | Síntesis original de ruido filtrado, transitorios y reflexiones | Propio | Integrados, mono a 44.1 kHz | `entities/player/player.tscn` |
| `entities/player/combat_feedback.gdshader`, `entities/zombie/impact_burst.gdshader` | Fogonazo, borde de daño, gotas borgoña y motas doradas | Shaders originales | Propio | Integrados | Jugador y zombi |
| `entities/exit_door/open.wav` | Tres campanadas y apertura de la puerta | Tañido de bronce generado con OpenAI Sound, editado y mezclado con el movimiento y el golpe de la puerta original | Generado y editado para el proyecto | Mono a 44,1 kHz | `entities/exit_door/exit_door.tscn` |
| `ui/victory_emblem.svg` | Tres veladoras y cempasúchil | Dibujo vectorial original con motivos del emblema de derrota | Propio | Integrado | `ui/end_screen.tscn` |

## Nomenclatura

`snake_case` y **en inglés**, igual que el resto del código (ADR-006,
`CLAUDE.md` §3 y §7):

`wooden_crate.png`, `zombie_grunt.tscn`, `metal_impact_01.wav`,
`zombie_grunt_stats.tres`

Cada entidad vive con sus assets en su propia carpeta bajo `/entities/`. Los
assets compartidos van en `/assets/`. Nada de una carpeta `textures/` global con
400 archivos.

Si un asset descargado viene con nombre en otro idioma o con espacios, se
renombra al entrar. No se negocia: un nombre raro se propaga a todas las
referencias del proyecto.

## Pipeline Blender → Godot

Tienes el MCP de Blender en este equipo, así que la IA puede modelar, texturizar
y exportar. Dos cautelas:

1. **La IA modela a ciegas.** Genera geometría válida y visualmente equivocada.
   Pide siempre un screenshot del viewport y míralo tú.
2. **Fija el pipeline una vez y no lo cambies:** escala 1 unidad = 1 metro,
   -Z hacia adelante y +Y arriba (convención de Godot), origen en el suelo del
   objeto, aplicar transformaciones antes de exportar.

**Exporta a glTF 2.0 (`.glb`), no a FBX.** Es el formato nativo de Godot, es
abierto y no arrastra las rarezas de FBX. Godot también puede importar archivos
`.blend` directamente si tienes Blender instalado, lo cual es cómodo para iterar
pero ata el proyecto a tu instalación de Blender — decide una y anótalo.

**Decidido (ADR-009):** `.glb`, con el `.blend` fuente en `source/` junto a un
`.gdignore`. Colisión por sufijo `-col` en el nombre del objeto. Blender exporta
con +Y arriba, así que el +Y de Blender acaba siendo el −Z de Godot: modela con
el "frente" del nivel hacia +Y.

### Presupuesto por asset

- Estética PS1, siluetas angulares y color por vértice. Para mapas de
  imagen, usar 64 × 64 en objetos pequeños y hasta 128 × 128 en personajes
  y texturas repetibles, con filtro de vecino más cercano. Los materiales
  nuevos usan grano procedural y colores de malla, sin mapas externos.
- Hasta 500 triángulos por banca, 2 500 por hoja, 5 100 por veladora con
  sus adornos y 35 000 para el conjunto fijo de mobiliario. Revisar primero
  los ramos secos si se necesita simplificar.
- Hasta 3 000 triángulos por campesino. T-018 usa 16 de los 24 huesos previstos.
  Las acciones editables de Blender se exportan en el mismo GLB. `Idle` y
  `Walk` se repiten. `Attack`, `HitLeft`, `Hit`, `HitRight` y `Death` se
  reproducen una vez. Los ojos siguen la cabeza. El hueso `Hat`, hijo de
  `Head`, permite que el sombrero se balancee al recibir el impacto.
  Ver [marcha, ataque y muerte](validation/t018/farmhand.mp4) y
  [reacciones a los disparos](validation/t018/impacts.mp4).
- El rendimiento de referencia en RTX 2060 sigue por medir.
