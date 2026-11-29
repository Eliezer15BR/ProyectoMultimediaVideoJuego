# Examen: fusil

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿De dónde sale el rayo del disparo y por qué del centro de la pantalla y no del cañón del arma?
2. `HIT_MASK` vale `0b101`. ¿Qué capas son? ¿Qué pasaría si fuera solo `0b100`?
3. ¿Por qué se excluye al jugador del rayo?
4. El fusil golpea un muro y luego un enemigo. ¿Cómo sabe a cuál quitarle vida? ¿Por qué el fusil no necesita saber qué tipo de enemigo es?
5. Tienes 7 balas en el cargador y 15 en reserva y recargas. ¿Cuánto queda en cada uno? Explica la línea con `mini`.
6. ¿Qué impide que se disparen 60 balas por segundo si mantienes el clic?
7. ¿Por qué el fusil avisa la munición con `Events` en vez de que el HUD lea `in_magazine` directamente?
8. ¿Qué hace `lerpf` en el zoom y por qué se multiplica por `delta`?
9. ¿Por qué no se ve la bala? ¿Qué es la línea amarilla y qué pasaría con el daño si borras `bullet_tracer.gd` y su llamada?

## Práctica (en el editor, sin IA)
1. Cambia el daño a 50 y comprueba que los blancos caen en 2 disparos. Déjalo en 25.
2. Cambia el cargador a 10 y prueba que recarga cada 10 balas. Vuelve a 30.
3. Haz que el zoom sea más fuerte (FOV 35). ¿En qué archivo lo cambiaste?
4. Pon un blanco detrás de una caja y dispara: ¿le llega la bala? ¿Por qué?
