# Movimiento y cámara: explicación

## Qué hace la feature
El jugador (Eliseo) es un `CharacterBody3D` que camina (3 m/s), corre con Shift (6 m/s), salta con Espacio y se agacha manteniendo Ctrl (1,5 m/s). La cámara es en tercera persona, estilo shooter: el mouse gira el cuerpo del jugador a los lados y la cámara arriba/abajo. Todos los números viven en `data/player/player_stats.tres`. **En el aire la velocidad no cambia:** se guarda la que llevaba al despegar (`_air_speed`), así no se puede empezar a correr ni frenar en pleno salto; sí se puede cambiar de dirección.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/player/player_stats.gd` | Clase `PlayerStats` (Resource): declara los valores del jugador con `@export`. |
| `data/player/player_stats.tres` | Los valores reales que usa el juego (se editan en el Inspector). |
| `features/player/player.gd` | Movimiento: gravedad, salto, caminar/correr, agacharse. |
| `features/player/player_camera.gd` | Cámara: captura el mouse y gira cuerpo y pivote. |
| `features/player/player.tscn` | La escena del jugador (árbol abajo). |
| `features/player/test/player_test.tscn` + `player_test.gd` | Escena de prueba: suelo, cajas, techo bajo, postes y texto de posición/velocidad. Esc suelta el mouse. |

### Árbol de `player.tscn`
```
Player (CharacterBody3D, player.gd)   capa 2 player, máscara 1 world
├─ CollisionShape3D (cápsula 1,8 m, y = 0,9)   el origen está en los pies
├─ Visual (cápsula azul, el placeholder)
└─ CameraPivot (Node3D, y = 1,6, player_camera.gd)
   └─ SpringArm3D (3 m hacia atrás, 0,5 m a la derecha)
      └─ Camera3D
```
El `SpringArm3D` acerca la cámara si hay una pared detrás, para que no la atraviese.

## Cómo funciona, paso a paso
Cada frame de física, `_physics_process` (`player.gd`) llama en orden:
1. `_apply_gravity(delta)`: si no está en el suelo, suma `get_gravity() * delta` a `velocity` (la gravedad del proyecto, 9,8).
2. `_update_crouch()`: si se mantiene `crouch`, se agacha; al soltar, primero `_can_stand_up()` usa `test_move` para probar si el cuerpo cabe hacia arriba. Si hay techo, sigue agachado. `_set_height()` cambia la altura de la cápsula, aplasta el `Visual` y baja el `CameraPivot`.
3. `_try_jump()`: con `jump` recién presionado, en el suelo y de pie, pone `velocity.y = jump_velocity`.
4. `_apply_movement()`: `Input.get_vector(...)` junta WASD en un `Vector2`; `transform.basis *` lo gira según hacia dónde mira el cuerpo; se multiplica por `_current_speed()` (agachado > corriendo > caminando).
5. `move_and_slide()`: Godot mueve el cuerpo con esa `velocity` y lo hace deslizar contra paredes y suelo.

**La cámara** (`player_camera.gd`): hay dos entradas y las dos terminan en la misma función `_look(yaw, pitch)`:
- **Mouse** (`_unhandled_input`): cuando llega un `InputEventMouseMotion` y el mouse está capturado, usa los píxeles movidos × `mouse_sensitivity`.
- **Stick derecho** (`_process`, cada frame): `Input.get_vector("look_left", "look_right", "look_up", "look_down")` da cuánto está inclinado (de -1 a 1) y se multiplica por `joystick_look_speed * delta` (así gira igual de rápido con cualquier cantidad de FPS).

Dentro de `_look`:
- `relative.x` (mouse a los lados) → `_player.rotate_y(...)`: gira **todo el cuerpo**. Por eso W siempre va hacia donde miras.
- `relative.y` (mouse arriba/abajo) → `rotation.x` del pivote, limitado con `clampf` entre `pitch_min_degrees` y `pitch_max_degrees`.

## Dónde viven los valores (`data/player/player_stats.tres`)
| Campo | Valor | Qué controla |
|---|---|---|
| `walk_speed` | 3 | Velocidad caminando (m/s) |
| `run_speed` | 6 | Velocidad corriendo |
| `crouch_speed` | 1,5 | Velocidad agachado |
| `jump_velocity` | 5 | Impulso del salto (unos 1,2 m) |
| `stand_height` / `crouch_height` | 1,8 / 1,0 | Altura de pie / agachado (m) |
| `mouse_sensitivity` | 0,002 | Giro por píxel de mouse (radianes) |
| `joystick_look_speed` | 3 | Giro con el stick derecho a fondo (radianes por segundo) |
| `pitch_min_degrees` / `pitch_max_degrees` | -60 / 40 | Cuánto se puede mirar abajo / arriba |

Si abres el `.tres` como texto parece vacío: Godot solo guarda los valores distintos del valor por defecto (que está en `player_stats.gd`). En el Inspector sí se ven todos.
La distancia de la cámara (3 m) y el hombro (0,5 m) están en el nodo `SpringArm3D` de `player.tscn` (Inspector: `Spring Length` y `Position`).

## Cómo cambiar X
1. **Correr más rápido:** `player_stats.tres` → `run_speed`.
2. **Saltar más alto:** `player_stats.tres` → `jump_velocity` (por ejemplo, 7).
3. **Mouse más sensible:** el jugador lo cambia en Configuraciones (se guarda en `user://settings.cfg`). `player_stats.tres` → `mouse_sensitivity` es solo el valor por defecto si nunca se guardó (más grande = más rápido).
4. **Poder mirar más arriba:** `player_stats.tres` → `pitch_max_degrees`.
5. **Cámara más lejos:** `player.tscn` → `SpringArm3D` → `Spring Length`.
6. **Cambiar el color del jugador:** `player.tscn` → `Visual` → Mesh → Material → `Albedo Color`.
7. **Agacharse más bajo:** `player_stats.tres` → `crouch_height`.
8. **Stick derecho más rápido:** `player_stats.tres` → `joystick_look_speed`.
9. **Permitir saltar agachado:** `player.gd`, `_try_jump()`: quitar `and not _is_crouching`.

## Qué pasa si se borra o rompe cada pieza
- **`move_and_slide()`**: el jugador no se mueve nada (la velocidad se calcula pero nunca se aplica).
- **`_apply_gravity`**: al saltar sube y nunca baja; flota.
- **`is_on_floor()` en `_try_jump`**: se puede saltar en el aire infinitas veces.
- **`transform.basis *` en `_apply_movement`**: W va siempre hacia el mismo lado del mundo, aunque gires la cámara.
- **El `* delta` del stick**: la cámara gira muchísimo más rápido y la velocidad depende de los FPS.
- **El `clampf` de la cámara**: se puede girar la cámara hasta dar la vuelta completa y ver al revés.
- **`stats` vacío en el Inspector** (sin `.tres`): error "Invalid access to property ... on a null instance" al iniciar.
- **`_can_stand_up()`**: al soltar Ctrl bajo un techo, el jugador se levanta dentro del techo y queda atascado o sale disparado.
- **`add_to_group("player")`**: los enemigos no encuentran al jugador (`get_first_node_in_group("player")` da `null`).
