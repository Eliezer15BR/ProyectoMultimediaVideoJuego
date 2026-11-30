# Arquitectura: mapa del proyecto

Una página para estudiar antes de la defensa. **Se actualiza en cada feature.**

## Estado actual
- `core/events.gd` (autoload `Events`): bus de señales globales.
- `core/game.gd` (autoload `Game`): nivel actual, cambiar y reiniciar nivel.
- `core/health_component.gd` (`class_name HealthComponent`): vida y chaleco de cualquier entidad (contrato en `docs/contratos.md` sección 1).
- `project.godot`: autoloads, capas de colisión con nombre.

## Features
| Feature | Dueño | Carpeta | Archivos principales | Estado |
|---|---|---|---|---|
| (ejemplo) Movimiento del jugador | eliseo | `features/player/` | `player.tscn`, `player.gd` | pendiente |
| Input Map (14 acciones, teclado y mando) | eliseo | `project.godot` | sección `[input]` | hecho |
| HealthComponent (vida, chaleco, muerte; lo usan todos) | eliseo | `core/` | `health_component.gd`, `test/health_component_test.tscn` | hecho |
| Movimiento y cámara (caminar, correr, saltar, agacharse) | eliseo | `features/player/` | `player.tscn`, `player.gd`, `player_camera.gd`, `player_stats.gd`, `data/player/player_stats.tres`, `test/player_test.tscn` | hecho |
| Vida, chaleco y muerte del jugador | eliseo | `features/player/` | `player.gd` (`_setup_health`, `_on_died`), nodo `HealthComponent` en `player.tscn`, `test/damage_pad.gd` | hecho |
| Base de enemigo y hombre con palo | leonel | `features/enemies/` | `enemy_stats.gd`, `enemy_base.gd`, `club/club.gd`, `club/club.tscn`, `data/enemies/club.tres`, `club/test/club_test.tscn` | hecho |
| Leojobs, minijefe del Nivel 1 | leonel | `features/enemies/leojobs/` | `leojobs.gd`, `leojobs.tscn`, `data/enemies/leojobs.tres`, `leojobs/test/leojobs_test.tscn` | hecho |
| Enemigo armado, guardia y proyectil | leonel | `features/enemies/` | `armed/armed.gd`, `armed/armed.tscn`, `projectile/projectile.gd`, `projectile/projectile.tscn`, `data/enemies/armed.tres`, `data/enemies/guard.tres`, `armed/test/armed_test.tscn` | hecho |
| Nivel 1: Infiltración en el Chapare | leonel | `features/levels/` | `nivel1.gd`, `nivel1.tscn`, `data/levels/niveles.json`, `tools/build_nivel1.gd` | hecho |
| Mono con cuchillo | leonel | `features/enemies/monkey/` | `monkey.gd`, `monkey.tscn`, `data/enemies/monkey.tres`, `monkey/test/monkey_test.tscn` | hecho |

## Cómo cambiar cosas (chuleta)
Se completa con cada feature. Formato: "Quiero cambiar X → archivo → lugar".

| Quiero cambiar... | Archivo | Dónde |
|---|---|---|
| (ejemplo) Daño del fusil | `data/weapons/rifle.tres` | campo `damage` |
| Velocidades, salto, altura agachado, sensibilidad del mouse | `data/player/player_stats.tres` | Inspector (`walk_speed`, `jump_velocity`, `mouse_sensitivity`...) |
| Vida y chaleco del jugador (100 / 100, empieza en 50) | `data/player/player_stats.tres` | `max_health`, `max_armor`, `start_armor` |
| Vida o chaleco de una entidad | su escena, nodo `HealthComponent` | Inspector (`max_health`, `max_armor`, `start_armor`) |
| Cómo se reparte el daño entre chaleco y vida | `core/health_component.gd` | `take_damage()` |
| Distancia de la cámara | `features/player/player.tscn` | nodo `SpringArm3D`, `Spring Length` |
| La tecla o botón de una acción | Editor: Proyecto > Configuración del proyecto > Mapa de entradas | la acción (se guarda en `project.godot` `[input]`) |
| Vida, velocidad, detección o daño de un enemigo | `data/enemies/<tipo>.tres` | Inspector (`max_health`, `patrol_speed`, `chase_speed`, `attack_damage`, etc.) |

## Señales importantes (`Events`)
`player_health_changed`, `player_vest_changed`, `player_ammo_changed`, `player_died`, `enemy_died`, `boss_health_changed`, `boss_phase_changed`, `level_completed`.
