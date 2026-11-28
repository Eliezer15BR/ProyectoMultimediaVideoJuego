# Examen: HealthComponent

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/health-component`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Qué pasa si)** El jugador tiene chaleco 30 y vida 100. Recibe `take_damage(50)`. ¿Con cuánto chaleco y cuánta vida queda? ¿Qué señales se emiten y en qué orden?

**2. (Dónde)** ¿En qué parte del código se asegura que `died` se emita una sola vez, aunque le sigan disparando a un enemigo muerto?

**3. (Qué pasa si)** ¿Qué ocurre si borras la línea `reset()` de `_ready()`?

**4. (Dónde)** Un enemigo nuevo tiene que tener 200 de vida. ¿Dónde lo cambias? (No toques `health_component.gd`).

**5. (Qué pasa si)** ¿Qué pasa si alguien renombra el nodo `HealthComponent` de un enemigo a `Vida`? ¿Por qué?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** En la escena de prueba, haz que el componente empiece con el **chaleco lleno** (100). Corre la escena (F6): ¿qué casos fallan ahora y por qué? Luego déjalo como estaba.

**Práctica 2.** Cambia el componente para que **curar nunca dé más de 25 de vida de una vez**, aunque pidan más (`heal(100)` suma solo 25). Agrega un caso a la escena de prueba que lo compruebe y verifica que imprime OK.
