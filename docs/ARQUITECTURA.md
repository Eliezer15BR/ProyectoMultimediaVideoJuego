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

## Cómo cambiar cosas (chuleta)
Se completa con cada feature. Formato: "Quiero cambiar X → archivo → lugar".

| Quiero cambiar... | Archivo | Dónde |
|---|---|---|
| (ejemplo) Daño del fusil | `data/weapons/rifle.tres` | campo `damage` |

## Señales importantes (`Events`)
`player_health_changed`, `player_vest_changed`, `player_ammo_changed`, `player_died`, `enemy_died`, `boss_health_changed`, `boss_phase_changed`, `level_completed`.
