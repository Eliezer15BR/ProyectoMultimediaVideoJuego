# Respuestas: animaciones del jugador

1. La librería es el **archivo** con las animaciones guardadas (con nombre). El `AnimationPlayer` es el **nodo** que las reproduce sobre el modelo con `play()`.
2. Sí. El movimiento está en `player.gd` (`velocity` y `move_and_slide`). El animador solo lee el estado y elige qué se ve.
3. Al correr la velocidad pasa a 6, que es mayor o igual que `RUN_THRESHOLD` (4,5), así que sale `run`. Por debajo de 4,5 pero desde 0,5 (`MOVE_THRESHOLD`) es `walk`.
4. `reload`: tiene prioridad sobre `shoot` (`_action in ["", "shoot"]`). Si te golpean, `hit` reemplaza a la recarga en la animación (la recarga del fusil sigue).
5. Señales hacia arriba: el arma no debe conocer quién la escucha. Así el fusil funciona igual con o sin animaciones (o con otro personaje).
6. No. `_on_health_changed` solo pone `hit` si `current < _last_health`, y 100 no es menor que 60.
7. Porque al jugador lo mueve el `CharacterBody3D`. Si la animación también avanzara, el modelo se iría por delante de la colisión y volvería al reiniciar el bucle.
8. Es el tiempo de mezcla: durante 0,15 s se mezclan la animación anterior y la nueva para que el cambio sea suave.
9. El clip dura 0,6 s y el salto más; como se llamaba `play("jump")` siempre que estaba en el aire, al terminar volvía a empezar (y el clip encoge las rodillas al inicio y al final). Ahora se pone una vez y se congela con `pause()` en 0,27 s. Mientras está en pausa `current_animation` es "", así que se pregunta por `assigned_animation` (la última asignada) para no ponerlo otra vez.

Práctica: 1, `RUN_THRESHOLD = 3.5` en `player_animator.gd`. 3, quitar (o comentar) la línea `_rifle.fired.connect(...)` en `_ready()` del animador.
