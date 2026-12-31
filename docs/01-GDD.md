# 01 — Diseño de juego de La Capillita

**El último repique** forma parte del [alcance de la v1.0](03-SCOPE.md).
El [recorrido ilustrado](08-RECORRIDO.md) muestra una ruta posible. El
[backlog](04-BACKLOG.md) distingue la lógica implementada de las interacciones
que faltan en la capilla.

## Una partida

El jugador empieza bajo el coro, de espaldas a la salida. Las oleadas lo
obligan a decidir cuándo disparar, cuándo rodear las bancas y cuándo abandonar
un ritual para volver más tarde. Puede resolver el altar, la cripta y el coro
en cualquier orden. Dejar el coro para el final permite subir a la torre de
una sola vez.

El objetivo de unos cinco minutos corresponde a una primera partida sin ayuda.
Se puede escapar en cuanto se abre la puerta, incluso con enemigos vivos.

## Interacciones del recorrido aprobado

| Lugar | Cómo liberar la veladora | Cómo encenderla | Señal en la capilla |
|---|---|---|---|
| Altar · T-037 | Romper de un disparo cada uno de los dos sellos del retablo | E de cerca | La cera se desprende del oro |
| Cripta · T-038 | Tocar con E la lápida que desprende polvo y de la que vienen los golpes | E de cerca | Cesan los golpes y aparece la pintura |
| Coro · T-039 | Soltar con E el freno del contrapeso a media altura | Disparar a la mecha con visión directa | Se levanta la rejilla y la mecha queda expuesta |

Cada veladora pasa de **protegida** a **liberada** y después a **encendida**.
Soltar el mecanismo no suma una llama. El progreso persiste al retirarse.
Una acción repetida no vuelve a contar. Sin cartuchos, un clic nuevo sobre
un blanco ritual de disparo produce una chispa que no daña a los zombis.

## De las tres llamas al umbral

1. **Encendido.** El HUD cuenta las veladoras distintas encendidas. Una marca
   dorada por llama va revelando una campana bajo la cal de la torre.
2. **3/3.** La cadena empieza a moverse. El jugador puede jalarla con E desde
   la cima. Intentarlo antes no reserva un repique para más tarde.
3. **Repique.** Un solo tirón produce tres campanadas. Se iluminan los vitrales
   y ambas hojas de la puerta. Los zombis cercanos se desvían hacia la torre.
   Mientras dura el giro de dos segundos, el paso sigue bloqueado.
4. **Huida.** Al quedar libre el paso aparece el aviso inferior de salida.
   El jugador puede bajar por las rampas o dejarse caer por la ventana al coro.
   Cruzar la puerta abierta concede la victoria. Responden las iglesias lejanas.

La cuarta campanada es opcional. Su reloj comienza con el repique. Si el
jugador sigue dentro, oye una respuesta bajo la cripta con la campana de
arriba inmóvil. La secuencia no afecta la puerta ni retrasa la victoria.

## Supervivencia y reinicio

- El jugador se mueve con WASD, apunta con el ratón, dispara con clic izquierdo
  e interactúa con E. El entorno comunica las acciones sin pistas amarillas.
  Todas las rutas deben poder completarse sin sonido y en ambos idiomas.
- Al terminar una oleada se recupera toda la vida. La escopeta se abastece
  al empezar la siguiente. El progreso de los rituales se conserva.
- El jugador sigue expuesto al daño hasta cruzar. Si se queda sin vida antes,
  pierde. El primer resultado es definitivo aunque se reciban dos señales
  en el mismo paso de física.
- Victoria y derrota cancelan los efectos pendientes de la partida. R o el
  botón de reinicio crean una partida nueva sin progreso ni audio anterior.

## Transición en Godot

En T-036 se separan las reglas de liberación, encendido, repique y cruce.
El [altar de T-037](validation/t037/README.md) ya exige romper los dos sellos.
La cripta y el coro empiezan liberados hasta T-038 y T-039, respectivamente.
Hasta T-040, el tercer encendido solicita el repique
automáticamente y conserva el aviso y la salida actuales. T-041 y T-042
completan las señales ambientales y la secuencia opcional. T-043 mide el
recorrido con jugadores y contrasta las seis rutas.
