# GAMES — sistema de desarrollo asistido por IA

Este repo no es un juego todavía. Es el **andamio** que hace que un agente de IA
pueda trabajar en un juego sin inventarse cosas.

## Regla mental

La IA no falla por falta de inteligencia, falla por falta de contexto verificable.
Cada documento aquí existe para cerrar un hueco concreto:

| Documento              | Hueco que cierra                                       |
| ---------------------- | ------------------------------------------------------ |
| `CLAUDE.md`            | La IA no sabe tus convenciones ni cómo compilar/probar |
| `docs/00-PITCH.md`     | La IA no sabe qué se siente al jugar esto              |
| `docs/01-GDD.md`       | La IA no sabe qué reglas son sagradas                  |
| `docs/02-TDD.md`       | La IA inventa arquitectura nueva en cada sesión        |
| `docs/03-SCOPE.md`     | La IA (y tú) añaden features para siempre              |
| `docs/04-BACKLOG.md`   | Las tareas son demasiado grandes para verificarlas     |
| `docs/05-ASSETS.md`    | Los binarios son el punto ciego total de la IA         |
| `docs/06-DECISIONS.md` | Cada sesión nueva vuelve a discutir lo ya decidido     |
| `docs/07-TEST-PLAN.md` | El código "se ve bien" pero nadie lo ejecutó           |

## Orden de llenado

1. `00-PITCH.md` — una tarde.
2. `03-SCOPE.md` — antes que el GDD. El alcance manda sobre el diseño.
3. `01-GDD.md` — solo de lo que se publica, no del juego soñado.
4. `02-TDD.md` — con la IA, es buena en esto.
5. `CLAUDE.md` — ya está escrito para Godot 4. Ajústalo cuando la IA se equivoque:
   cada error que se repite es una línea que falta ahí.
6. El resto se llena sobre la marcha.

## Cómo abrir una sesión de trabajo con la IA

> Lee `CLAUDE.md`, `docs/02-TDD.md` y la tarea `T-###` de `docs/04-BACKLOG.md`.
> Implementa solo esa tarea. No toques nada fuera de los archivos listados ahí.
> Godot 4.7, GDScript tipado, código en inglés, todo texto con clave de
> traducción. Al terminar, corre las pruebas y dime el resultado.

Sesiones cortas y con un solo objetivo. Una sesión larga y difusa produce
código plausible y equivocado.
