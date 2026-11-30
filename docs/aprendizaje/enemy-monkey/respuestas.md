# Respuestas: Mono (enemy-monkey)

**No abrir hasta terminar el examen.**

## 1. Mono a 7 m/s
`data/enemies/monkey.tres` → campo `chase_speed` = `7.0`.

## 2. `attack_cooldown = 0.0`
`_attack_timer` siempre es `<= 0` (empieza en 0 y `maxf(0 - delta, 0)` = 0 siempre). El mono llama `_perform_attack` en cada frame de física (~60 veces por segundo), lo que baja la vida del jugador decenas de veces por segundo. El jugador muere prácticamente al instante.

## 3. Conectar el modelo real de Joel
1. En Godot, abrir `monkey.tscn`.
2. Seleccionar el nodo `Visual` (el `MeshInstance3D` naranja) y eliminarlo.
3. Arrastrar `assets/models/monkey.glb` como hijo del nodo raíz `Monkey` y renombrarlo `Visual`.
4. Ajustar la escala/posición si hace falta (el pivote del modelo debe estar en los pies, como indica `docs/assets_contrato.md`).
5. En el Inspector del nodo raíz `Monkey`, activar `use_model = true`.

## 4. Diferencia entre mono y hombre con palo en código
**Comparten:** toda la lógica de `EnemyBase` (estados, gravedad, detección, ataque por `HealthComponent`, muerte y emisión de `Events.enemy_died`).
**Lo que cambia:** únicamente los valores en sus archivos `.tres` (`attack_damage`, `attack_cooldown`, `attack_range`, `chase_speed`, `patrol_speed`) y el tamaño del `CollisionShape3D` y `Visual` en la escena (1,0 m vs 1,8 m). `monkey.gd` agrega solo la opción `use_model` para ocultar el placeholder.

## Práctica 1
1. `data/enemies/monkey.tres` → `attack_damage = 20`, `attack_cooldown = 1.0`.
2. F6 en `monkey_test.tscn`: cada mensaje `"Blanco cortado"` muestra vida bajando de 20 en 20 y una vez por segundo.
3. Devolver `attack_damage = 12`, `attack_cooldown = 0.8`.

## Práctica 2
1. En Godot, abrir `monkey.tscn` → nodo `Visual` → `StandardMaterial3D` → `Albedo Color` → elegir amarillo.
2. F6 en `monkey_test.tscn`: el placeholder aparece amarillo.
3. Deshacer el cambio de color (devolver a naranja).

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
