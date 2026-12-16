# 05 — Assets

> Los binarios son el punto ciego total de la IA: no puede leerlos, ni
> compararlos, ni arreglarlos. Este documento es el mapa que compensa eso.

## Presupuesto artístico

Sé brutal aquí. El arte es lo que mata los proyectos en solitario.

- Estilo elegido:
- Por qué ese estilo es **barato** para ti:
- Qué compro hecho:
- Qué hago yo:
- Qué genero:

Estrategias que funcionan en solitario: low-poly plano, silueta fuerte con
paleta limitada, pixel art, monocromo con un color de acento, todo en gris con
iluminación como protagonista.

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
| `assets/chapel/chapel_blockout.glb` (+ `source/chapel_blockout.blend`) | Nivel 3D, blockout | Hecho por Claude en Blender vía MCP | Propio | Blockout | `scenes/chapel.tscn` |
| `entities/candle/votive.glb` (+ `source/votive.blend`) | Veladora con medallón y cempasúchil | Modelo original en Blender | Propio | Integrado | `entities/candle/candle.tscn` |
| `entities/candle/hanger/hanger.glb` (+ `source/hanger.blend`) | Bandeja con cadenas y aureola de latón | Modelo original en Blender | Propio | Integrado | `scenes/game.tscn` |
| `ui/defeat_emblem.svg` | Calavera con flores y rayos | Dibujo vectorial original de La Capillita | Propio | Integrado | `ui/end_screen.tscn` |
| `entities/exit_door/leaf.glb` (+ `source/leaf.blend`) | Hoja de madera y herrajes | Modelo original en Blender | Propio | Integrado | `entities/exit_door/exit_door.tscn` |
| `entities/exit_door/dawn.gdshader` | Amanecer en la sierra | Shader original | Propio | Integrado | `entities/exit_door/exit_door.tscn` |
| `entities/exit_door/open.wav` | Campanadas y apertura de la puerta | Síntesis original | Propio | Integrado | `entities/exit_door/exit_door.tscn` |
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

Presupuesto por asset:
- Props: _____ tris, texturas _____ px
- Personajes: _____ tris
- Huesos por personaje: _____
