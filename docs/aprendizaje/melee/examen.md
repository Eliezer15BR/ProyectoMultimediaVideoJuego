# Examen: cuerpo a cuerpo y cambio de arma

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿Por qué el rayo del golpe sale del pecho del jugador y no de la cámara como el fusil?
2. ¿Qué significa `-shooter.global_basis.z`? ¿Por qué lleva el signo menos?
3. ¿Qué pasaría si `melee.gd` usara `is_action_pressed("shoot")` en vez de `is_action_just_pressed`?
4. Haces clic 3 veces muy rápido (en 0,3 s) frente a un blanco. ¿Cuánta vida pierde? ¿Por qué?
5. ¿Qué hace `set_process(false)` en el arma que no está en la mano? ¿Qué problema evita?
6. Estás recargando el fusil, cambias al cuerpo a cuerpo y vuelves. ¿Terminó la recarga? ¿Por qué?
7. ¿Qué texto recibe el HUD con `player_weapon_changed` y de dónde sale?
8. ¿Para qué sirve el `Tween`? ¿Afecta al daño?

## Práctica (en el editor, sin IA)
1. Cambia el alcance del golpe a 3 m y comprueba que pegas desde más lejos. Vuelve a 1,8.
2. Haz que el jugador empiece con el cuerpo a cuerpo en vez del fusil. ¿Qué línea cambiaste?
3. Baja la espera a 0,2 s y prueba. Vuelve a 0,6.
