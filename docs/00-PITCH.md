# 00 — Pitch

Dos juegos en cola. El #1 existe para aprender; el #2 es el que intenta vender.
Están juntos a propósito: el trainer es un ensayo temático del real, así que el
código, el estilo y el game feel se reutilizan casi enteros.

---

# Juego #1 — La Capillita

El objetivo es completar y publicar un primer juego gratuito en itch.io y
aprender qué podemos reutilizar en el segundo proyecto.

El jugador resiste oleadas de zombis dentro de una capilla, enciende tres
veladoras y escapa por la puerta. Buscamos partidas de unos cinco minutos,
con una estética de terror mexicano de pocos polígonos. El alcance de la
versión 1.0 está en [03-SCOPE.md](03-SCOPE.md).

**Qué se prueba con él, que es lo que de verdad importa:**

| Sistema | Por qué está aquí |
|---|---|
| `CharacterBody3D` + mouselook | Si el movimiento en primera persona se siente mal, no hay juego |
| Disparo por raycast y munición por oleada | El núcleo del género |
| Enemigo con `NavigationAgent3D` | Lo que más gente subestima y lo que más rompe |
| Oleadas que escalan | El loop de Zombies en miniatura |
| Tres interactuables → condición de victoria | Ensayo a escala del mecanismo central del juego #2 |
| Localización inglés/español | Gratis ahora, carísima después (ADR-006) |
| Exportar y publicar en itch.io | La parte que nadie practica y todos sufren |

El juego estará terminado cuando una persona pueda descargarlo, entender el
objetivo y completar la partida sin ayuda, en español o en inglés.

El puzzle de **orden** en las veladoras es del juego #2. Aquí se encienden en
cualquier orden: lo que se ensaya es el mecanismo (interactuable → estado →
victoria), no su dificultad.

---

# Juego #2 — zombis en México (concepto)

## Frase única
Un shooter de supervivencia por oleadas en \_\_\_\_\_\_\_ (un lugar concreto de
México) donde sobrevivir no basta: el nivel solo termina si descifras el secreto
que el mapa esconde.

## Fantasía del jugador
\_(por escribir — ¿se siente como profanar algo que no debías? ¿como un velorio
que se salió de control? ¿como aprenderte una casa hasta poder recorrerla a
oscuras?)\_

## Los 3 pilares
1. **El mapa es el juego.** Conocer la geometría — rutas, cuellos de botella,
   puertas que cambian la topología — es la habilidad principal.
2. **El secreto es el contenido.** El easter egg no es un extra escondido: es la
   condición de victoria y la razón de rejugar.
3. **México específico, no genérico.** Un lugar real y reconocible, no "ambiente
   latino". Esto es lo que nadie más puede hacer igual.

## Antipilares — lo que NO es
- No es un mundo abierto. Es **un mapa**, y ese mapa se pule hasta el hueso.
- No tiene multijugador. _(Si el juego funciona, se reconsidera con un ADR. El
  cooperativo es el motor natural del género — y también triplica el trabajo.)_
- No tiene historia contada en cinemáticas. Lo que hay que saber está en el mapa.
- No es fotorrealista. Low-poly tipo PS1, que es barato, está de moda, le sienta
  al horror y es exactamente donde Godot 3D es más fuerte.

## Referencias
| Obra | Qué le robo | Qué NO le robo |
|---|---|---|
| COD Zombies | El loop de oleadas, las puertas que abren el mapa, la cultura del easter egg | El presupuesto, el arsenal enorme, los perks infinitos |
| Cruelty Squad | Que lo feo y estilizado vende, y que Godot aguanta un FPS comercial | La estética concreta |
| Signalis / horror PS1 | Silueta fuerte, poca resolución, mucha atmósfera | El ritmo lento |

## La pregunta incómoda
¿Por qué alguien jugaría esto en vez de volver a Zombies, que es gratis si ya
tienen el COD?

**Respuesta provisional:** porque el easter egg es más difícil y más justo, y
porque el lugar no lo han visto nunca. **Esta respuesta hay que endurecerla
antes de empezar a producir.**

## El presupuesto manda, y cambia la conversación

A 5 horas por semana el año tiene unas **260 horas**. Un mapa de Zombies con un
easter egg de verdad son entre 350 y 600 horas si se hace en solitario. Es decir
**entre un año y medio y dos años y medio**, y eso descontando que el juego #1
dona ya resueltos la vida, el arma, las oleadas, la navegación, la localización y
el pipeline de exportación.

Por eso este juego **no se define con una lista de features, se define con un
presupuesto de horas**. Propuesta: **300 horas**, que a este ritmo son unos 14
meses. Todo lo que no quepa ahí no existe. Esa cifra se fija cuando el juego #1
esté publicado y tengamos tu velocidad real medida, no estimada.

## Por decidir
- El lugar exacto. Una hacienda, un pueblo minero, un panteón, una iglesia
  colonial, un mercado. Cada uno cambia el mapa entero.
- Qué convierte el easter egg en algo que la gente quiera grabar y compartir.
- Precio y duración objetivo.

## Lo estratégico que no hay que perder de vista
**El easter egg es el plan de distribución.** La comunidad de Zombies vive de
resolver secretos, hacer videos guía y correr por el primer hallazgo. Un secreto
difícil, justo y vistoso genera ese contenido solo. Eso es lo que la mayoría de
los indies no tiene y tú sí: una razón para que alguien hable del juego.
