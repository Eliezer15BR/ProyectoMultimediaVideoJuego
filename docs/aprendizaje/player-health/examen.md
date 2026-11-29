# Examen: vida, chaleco y muerte del jugador

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/player-health`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué campo cambias para que el jugador empiece cada nivel con 75 de chaleco?

**2. (Qué pasa si)** En la escena de prueba pisas la placa roja 2 veces. ¿Con cuánta vida y cuánto chaleco quedas? ¿Qué señales de `Events` se emitieron?

**3. (Qué pasa si)** ¿Qué pasa si borras `set_physics_process(false)` de `_on_died()`?

**4. (Qué pasa si)** El HUD de Edwin escucha `Events.player_health_changed`. ¿Qué pasa si borras la línea `_health.health_changed.connect(Events.player_health_changed.emit)`? ¿La vida baja igual?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** El jugador es muy frágil. Haz que tenga 150 de vida máxima y que la placa roja haga solo 20 de daño. Comprueba con el texto de la escena de prueba.

**Práctica 2.** Haz una segunda placa, **verde**, que **cure 30 de vida** al pisarla. Pista: copia `damage_pad.gd` y usa `heal()` en vez de `take_damage()`. Comprueba que primero bajas la vida con la roja y luego la recuperas con la verde, sin pasar de la máxima.
