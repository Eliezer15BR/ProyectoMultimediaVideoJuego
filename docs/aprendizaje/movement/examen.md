# Examen: movimiento y cámara

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/movement`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿Qué archivo y qué campo cambias para que el jugador corra a 8 m/s? ¿Por qué no se cambia el número dentro de `player.gd`?

**2. (Dónde)** ¿En qué nodo y qué propiedad cambias para que la cámara quede más lejos del jugador?

**3. (Qué pasa si)** ¿Qué ocurre si en `_try_jump()` borras la condición `is_on_floor()`?

**4. (Qué pasa si)** En `_apply_movement()`, ¿qué pasa si cambias `transform.basis * Vector3(...)` por solo `Vector3(...)`? Pruébalo pensando: giras la cámara 90° a la derecha y presionas W.

**5. (Qué pasa si)** En `_current_speed()`, ¿qué pasa si borras el `if` que revisa la acción `aim`? Prueba pensando: mantienes clic derecho y Shift a la vez.

**6. (Qué pasa si)** En `player_camera.gd`, ¿por qué el giro del stick se multiplica por `delta` y el del mouse no?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** El jugador es lento y salta poco. Haz que camine a 4 m/s y que salte más alto (impulso 7). Compruébalo con el texto de la escena de prueba.

**Práctica 2.** El jugador es azul. Hazlo verde y haz que la cámara pueda mirar hasta 60° hacia arriba.

**Práctica 3.** Haz que el jugador **sí** pueda correr mientras apunta. Compruébalo en la escena de prueba.

**Práctica 4.** Con el mando, la cámara gira demasiado lento. Haz que el stick derecho gire el doble de rápido, sin tocar la velocidad del mouse.
