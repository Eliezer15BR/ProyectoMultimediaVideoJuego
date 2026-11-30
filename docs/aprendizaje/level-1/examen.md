# Examen: Nivel 1

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/level-1`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Qué pasa si)** El jugador derrota a Leojobs y llega a `N1_T_FIN`, pero la señal `Events.enemy_died` nunca se emitió (por ejemplo, si se borra la línea `Events.enemy_died.emit(self)` en `enemy_base.gd`). ¿Qué ocurre en el Nivel 1?

**2. (Dónde)** ¿En qué función y en qué variable se registra que Leojobs fue derrotado? ¿Qué condición verifica `N1_T_FIN` antes de cambiar al Nivel 2?

**3. (Qué pasa si)** ¿Qué ocurre si el nodo `N1_BOSS_LEOJOBS` (el `Marker3D`) no existe en `nivel1.tscn`?

**4. (Dónde)** ¿Dónde están las coordenadas de los 14 enemigos y cómo las usa el constructor de niveles?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** Haz que cruzar `N1_T_FIN` **siempre** cargue el Nivel 2 sin importar si Leojobs está vivo (para pruebas). Modifica solo `nivel1.gd`. Comprueba abriendo el proyecto y cruzando el trigger. Luego vuelve al código original.

**Práctica 2.** Añade en `nivel1.gd` un `print` que diga `"Leojobs ha aparecido"` al instanciarlo y otro que diga `"Leojobs derrotado: puerta abierta"` cuando `_leojobs_defeated` pasa a `true`. Prueba que aparecen en el panel Salida jugando el Nivel 1.
