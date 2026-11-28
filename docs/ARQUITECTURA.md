# Arquitectura: mapa del proyecto

Una página para estudiar antes de la defensa. **Se actualiza en cada feature.**

## Estado actual
- `core/events.gd` (autoload `Events`): bus de señales globales.
- `core/game.gd` (autoload `Game`): nivel actual, cambiar y reiniciar nivel.
- `project.godot`: autoloads, capas de colisión con nombre.

## Features
| Feature | Dueño | Carpeta | Archivos principales | Estado |
|---|---|---|---|---|
| (ejemplo) Movimiento del jugador | eliseo | `features/player/` | `player.tscn`, `player.gd` | pendiente |
| Input Map (14 acciones, teclado y mando) | eliseo | `project.godot` | sección `[input]` | hecho |
| Movimiento y cámara (caminar, correr, saltar, agacharse) | eliseo | `features/player/` | `player.tscn`, `player.gd`, `player_camera.gd`, `player_stats.gd`, `data/player/player_stats.tres`, `test/player_test.tscn` | hecho |

## Cómo cambiar cosas (chuleta)
Se completa con cada feature. Formato: "Quiero cambiar X → archivo → lugar".

| Quiero cambiar... | Archivo | Dónde |
|---|---|---|
| (ejemplo) Daño del fusil | `data/weapons/rifle.tres` | campo `damage` |
| Velocidades, salto, altura agachado, sensibilidad del mouse | `data/player/player_stats.tres` | Inspector (`walk_speed`, `jump_velocity`, `mouse_sensitivity`...) |
| Distancia de la cámara | `features/player/player.tscn` | nodo `SpringArm3D`, `Spring Length` |
| La tecla o botón de una acción | Editor: Proyecto > Configuración del proyecto > Mapa de entradas | la acción (se guarda en `project.godot` `[input]`) |

## Señales importantes (`Events`)
`player_health_changed`, `player_vest_changed`, `player_ammo_changed`, `player_died`, `enemy_died`, `boss_health_changed`, `boss_phase_changed`, `level_completed`.
