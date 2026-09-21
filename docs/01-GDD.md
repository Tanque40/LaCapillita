# 01 — Diseño de juego (solo lo que se publica)

> No documentes el juego soñado. Documenta lo que está en `03-SCOPE.md`.
> Este archivo lo lee la IA antes de implementar cualquier mecánica.

## Core loop

Descríbelo en tres escalas. Si una escala está vacía, ahí está tu problema.

- **Segundo a segundo** (qué hace el jugador con las manos):
- **Minuto a minuto** (qué decisión toma cada minuto):
- **Sesión a sesión** (por qué vuelve mañana):

## Verbos del jugador

Todo lo que el jugador puede *hacer*. Si un verbo no está aquí, no existe.

| Verbo | Input | Precondición | Efecto | Feedback (visual/audio) |
|---|---|---|---|---|
| Moverse | | | | |
| | | | | |

## Estados del jugador
Máquina de estados explícita: de qué estado se puede pasar a cuál.

```
Idle -> Moving -> ...
```

## Reglas sagradas
Reglas que la IA (y tú) no pueden romper "para arreglar" otra cosa.

1.
2.

## Progresión y economía
- Qué gana el jugador:
- Cómo lo gasta:
- Qué lo limita:
- Curva objetivo (en palabras, no en números todavía):

## Dificultad y fracaso
- Qué significa perder:
- Qué pierde el jugador al perder:
- Cuánto tarda en volver a la acción tras perder: _(objetivo: < 5 segundos)_

## Controles
| Acción | Teclado/Ratón | Mando |
|---|---|---|
| | | |

## Contenido mínimo para publicar
Números concretos: cuántos enemigos, cuántas armas, cuántas salas.

- Enemigos distintos:
- Armas / habilidades:
- Espacios jugables:
- Piezas de música:

## Game feel
Lo que separa un prototipo de un juego. Lista de lo que hay que sentir:
screen shake, hit stop, partículas, sonido al impactar, coyote time, input buffer.

-
