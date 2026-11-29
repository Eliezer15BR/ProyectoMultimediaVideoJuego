# Examen: Base de enemigo y hombre con palo

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/enemy-club`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué campo cambias para que el hombre con palo haga 25 de daño en vez de 15?

**2. (Qué pasa si)** ¿Qué ocurre si en `_on_died()` de `enemy_base.gd` pones `queue_free()` **antes** de `Events.enemy_died.emit(self)` o borras la línea del `emit`?

**3. (Dónde)** ¿En qué método y en qué archivo se busca al jugador en la escena, y qué grupo usa para encontrarlo?

**4. (Qué pasa si)** ¿Qué pasa si en `data/enemies/club.tres` pones `lose_target_range = 10.0` mientras `detection_range = 20.0` y el jugador se coloca a 15 m del enemigo?

**5. (Qué pasa si)** ¿Qué ocurre si quitas el nodo `HealthComponent` de `club.tscn`?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** Haz que el hombre con palo sea más rápido al perseguir (`6.0 m/s`) y golpee más lento (cada `2.0 s`), sin tocar ningún `.gd`. Pruébalo en `club_test.tscn` y luego vuelve a los valores originales.

**Práctica 2.** Agrega una constante o ajuste en `enemy_base.gd` (o en `club_test.gd`) para que cuando el enemigo cambie al estado `CHASE`, imprima en Salida `"Enemigo detectó al jugador"`. Comprueba en `club_test.tscn` que aparece una vez al entrar al rango de detección.
