# 03 — Alcance · Juego #1 "Chapel"

> El alcance manda sobre el diseño, no al revés. Un juego indie no muere por mal
> diseño, muere por alcance.

## El presupuesto manda

- **Horas disponibles: 5 por semana.** Dato real, no aspiracional.
- **Presupuesto: 12 semanas × 5 h = 60 horas.**
- **Trabajo estimado: 50 horas** (desglose por tarea en `04-BACKLOG.md`).
- **Colchón: 10 horas.** Se va a consumir. Siempre se consume.

## El contrato

- **Fecha de publicación: domingo 13 de diciembre de 2026.**
- **Dónde:** itch.io, gratis.
- **Duración jugable:** 5 minutos.
- **Terminado significa:** un desconocido descarga el .zip, lo abre, juega en
  inglés o en español sin que le expliques nada, y llega a la puerta abierta.

La fecha no se mueve. Lo que se mueve es el contenido.

## Dentro

| # | Feature | Horas | Por qué es imprescindible |
|---|---|---|---|
| 1 | Movimiento en primera persona | 5 | Sin esto no hay nada |
| 2 | Escopeta: raycast, munición | 4 | El verbo central del género |
| 3 | Un zombi que navega y golpea | 8 | Lo que más se subestima y más rompe |
| 4 | Oleadas que escalan | 4 | El loop de Zombies en miniatura |
| 5 | Tres veladoras → puerta → fin | 5 | Ensayo del mecanismo central del juego #2 |

Más la infraestructura que no es feature pero sin la cual no hay juego: montaje
y localización (4), mapa (3), HUD (3), muerte y reinicio (2), game feel (5),
exportar y publicar (5).

## Fuera — explícitamente

| Feature | Se reconsidera cuando |
|---|---|
| Recarga del arma | el juego #2 |
| Segunda arma | el juego #2 |
| Segundo tipo de enemigo | el juego #2 |
| Puntos, compra, perks | el juego #2 |
| Segunda habitación | el juego #2 |
| Orden correcto en las veladoras | el juego #2 — aquí se encienden en cualquier orden |
| Menú de opciones, guardado, logros | nunca en este juego |
| Animaciones de personaje decentes | nunca en este juego |
| **Que se vea bien** | **nunca en este juego** |

Ese último renglón es el que más te va a costar respetar. Este juego tiene
permiso de ser feo; si te pones a pulirlo, dejó de cumplir su función.

## Cambios de alcance

| Fecha | Cambio | Coste estimado | De dónde sale |
|---|---|---|---|
| 2026-10-14 | La capilla crece: nave de 12 × 28 m con coro de madera, bautisterio, confesionario y cripta como **nichos abiertos** (no son segunda habitación), y un campanario con rampas que sube al coro | ~0 h tuyas en modelado (lo hizo Claude); el riesgo real se mueve a **T-006**, porque el zombi tiene que subir rampas | Colchón de 10 h, si T-006 se alarga |

Si T-006 se complica por la verticalidad, el primer recorte es **cerrar el
campanario** (tapar la puerta de la torre): el coro se queda como plataforma
inaccesible y el resto del mapa sigue funcionando.

## Regla de corte

Si llega el 13 de diciembre y el juego no está, **no se extiende la fecha: se
publica lo que haya**. Orden en que se recorta, decidido hoy en frío:

1. **Game feel baja de 5 h a 2 h.** Solo sacudida de cámara y sonido de disparo.
2. **Las veladoras bajan de 3 a 1.** Una interacción abre la puerta.
3. **Las oleadas se fijan en 3** en vez de escalar indefinidamente.
4. **Se publica solo para Windows**, no las tres plataformas.

Después de T-008 ya hay algo jugable. Si solo llegas ahí, eso es lo que se
publica.

## Registra tus horas reales

En `04-BACKLOG.md` cada tarea tiene estimación y un hueco para lo que tardó de
verdad. **Llénalo.** Es el único modo de tener un número de velocidad propio con
el que dimensionar el juego #2 — que, a 5 h por semana, es una decisión de años,
no de meses, y no se puede tomar con optimismo.
