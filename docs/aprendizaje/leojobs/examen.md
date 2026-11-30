# Examen: Leojobs

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Qué pasa si)** ¿Qué ocurre si borras la línea `add_to_group("leojobs")` de `leojobs.gd`? ¿Puede el jugador llegar al Nivel 2?

**2. (Dónde)** ¿En qué archivo y en qué función se detecta que Leojobs fue derrotado para habilitar la puerta?

**3. (Qué pasa si)** ¿Qué ocurre si no llamas `super._ready()` al inicio de `leojobs.gd`?

**4. (Dónde)** ¿Qué archivo y qué campo cambias para que Leojobs golpee cada 0,8 s en vez de 1,2 s?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** Sin tocar ningún `.gd`, haz que Leojobs tenga 250 de vida (la mitad). Pruébalo en `leojobs_test.tscn`: ahora lo derrotas con 5 veces la tecla K. Vuelve al valor original.

**Práctica 2.** Agrega en `leojobs.gd` un `print("¡Leojobs ha entrado en combate!")` cuando pasa de `PATROL` a `CHASE`. Comprueba en `leojobs_test.tscn` que aparece una sola vez. Luego borra el `print`.
