# Respuestas: movimiento y cámara

**No abrir hasta terminar el examen.**

## 1. Correr a 8 m/s
`data/player/player_stats.tres` → campo `run_speed` = 8 (en el Inspector, grupo "Movimiento"). En `player.gd` no hay números: `_current_speed()` (línea ~55) devuelve `stats.run_speed`. La regla del proyecto es "sin números mágicos": el balance vive en `.tres` para cambiarlo sin tocar código.

## 2. Cámara más lejos
`features/player/player.tscn` → nodo `CameraPivot/SpringArm3D` → propiedad `Spring Length` (ahora 3). Subirla, por ejemplo a 4.

## 3. Sin `is_on_floor()` en `_try_jump()`
Se puede saltar en el aire cada vez que se presiona Espacio: salto infinito (volar a saltos).

## 4. Sin `transform.basis *`
La dirección ya no se gira según el cuerpo: W siempre empuja hacia -Z del **mundo**. Si giras la cámara 90° a la derecha y presionas W, el jugador se mueve hacia su izquierda (hacia donde miraba al principio), no hacia adelante.

## 5. Sin el `if` de `aim` en `_current_speed()`
El orden de los `if` es la prioridad. Sin ese `if`, al apuntar con Shift presionado se llega al `if` de `run` y el jugador corre (6 m/s) mientras apunta. Con el `if`, apuntar siempre obliga a caminar (3 m/s).

## 6. `delta` en el stick y no en el mouse
El stick se lee **cada frame** en `_process`: si no se multiplica por `delta` (segundos del frame), con 120 FPS giraría el doble que con 60. Así `joystick_look_speed` significa "radianes por segundo". El mouse llega como evento con los **píxeles que se movió** desde el último evento: eso ya es una cantidad total, no depende de los FPS.

## Práctica 1
1. Abrir `data/player/player_stats.tres` (doble clic en el panel Sistema de archivos).
2. Inspector → `Walk Speed` = 4, `Jump Velocity` = 7. Guardar (Ctrl+S).
3. F6 en `player_test.tscn`: caminando el texto dice 4.0 m/s; al saltar, la Y sube más que antes (unos 2,5 m).

## Práctica 2
1. Abrir `player.tscn` → nodo `Visual` → Inspector → `Mesh` → `Material` → `Albedo` → `Color`: elegir verde.
2. Abrir `player_stats.tres` → `Pitch Max Degrees` = 60.
3. F6: el jugador es verde y se puede mirar más hacia arriba.

## Práctica 3
En `features/player/player.gd`, función `_current_speed()`, borrar estas dos líneas:
```gdscript
if Input.is_action_pressed("aim"):
	return stats.walk_speed
```
F6: mantener clic derecho y Shift; el texto de la escena de prueba muestra 6.0 m/s.

## Práctica 4
`data/player/player_stats.tres` → `Joystick Look Speed` de 3 a 6. `mouse_sensitivity` no se toca: el mouse usa otro campo. Probar con F6 y el mando.

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
