# Arquitectura: mapa del proyecto

Una página para estudiar antes de la defensa. **Se actualiza en cada feature.**

## Estado actual
- `core/events.gd` (autoload `Events`): bus de señales globales.
- `core/game.gd` (autoload `Game`): flujo entre menú principal, pantallas de carga, niveles y `FlowOverlay` persistente.
- `core/health_component.gd` (`class_name HealthComponent`): vida y chaleco de cualquier entidad (contrato en `docs/contratos.md` sección 1).
- `project.godot`: autoloads, `run/main_scene` (`main_menu.tscn`) y capas de colisión con nombre.

## Features
| Feature | Dueño | Carpeta | Archivos principales | Estado |
|---|---|---|---|---|
| (ejemplo) Movimiento del jugador | eliseo | `features/player/` | `player.tscn`, `player.gd` | pendiente |
| Input Map (14 acciones, teclado y mando) | eliseo | `project.godot` | sección `[input]` | hecho |
| HealthComponent (vida, chaleco, muerte; lo usan todos) | eliseo | `core/` | `health_component.gd`, `test/health_component_test.tscn` | hecho |
| Movimiento y cámara (caminar, correr, saltar) | eliseo | `features/player/` | `player.tscn`, `player.gd`, `player_camera.gd`, `player_stats.gd`, `data/player/player_stats.tres`, `test/player_test.tscn` | hecho |
| Vida, chaleco y muerte del jugador | eliseo | `features/player/` | `player.gd` (`_setup_health`, `_on_died`), nodo `HealthComponent` en `player.tscn`, `test/damage_pad.gd` | hecho |
| Base de enemigo y hombre con palo | leonel | `features/enemies/` | `enemy_stats.gd`, `enemy_base.gd` (`start_chase()`, rodea con `flank_radius`), `spawn_limit.gd` (tope de 4 generados vivos), `enemy_mixamo_animator.gd` (arma en la mano y tinte), `club/club.gd`, `club/club.tscn`, `data/enemies/club.tres`, `club/test/club_test.tscn` | hecho |
| Leojobs, minijefe del Nivel 1 | leonel | `features/enemies/leojobs/` | `leojobs.gd` (una sola fase; avisa su vida a la barra del jefe), `leojobs.tscn`, `data/enemies/leojobs.tres`, `leojobs/test/leojobs_test.tscn` | hecho |
| Enemigo armado, guardia y proyectil | leonel | `features/enemies/` | `armed/armed.gd`, `armed/armed.tscn`, `projectile/projectile.gd`, `projectile/projectile.tscn`, `data/enemies/armed.tres`, `data/enemies/guard.tres`, `armed/test/armed_test.tscn` | hecho |
| Nivel 1: Infiltración en el Chapare | leonel | `features/levels/` | `nivel1.gd` (oleadas de monos), `nivel1.tscn`, `data/levels/niveles.json`, `data/levels/nivel1_stats.tres`, `level_stats.gd`, decorado guardado en la escena bajo `Landscape/` (`Ground`, `Fences`, `Mountains`, `Jungle` con MultiMesh por tramo, `RoadTrunks`), `ambient_birds.gd` (mueve las 6 aves `AmbientBirds/BirdN`, escena `ambient_bird.tscn`) (enemigos y Docmasita aparecen al empezar) | hecho |
| Mono con cuchillo | leonel | `features/enemies/monkey/` | `monkey.gd`, `monkey.tscn`, `data/enemies/monkey.tres`, `monkey/test/monkey_test.tscn` | hecho |
| Fusil (disparo, munición, recarga, apuntar) | eliseo | `features/weapons/` | `rifle.tscn`, `rifle.gd`, `rifle_stats.gd`, `bullet_tracer.gd` (efecto), `data/weapons/rifle.tres`; en el jugador: nodo `CameraPivot/Rifle`, zoom en `player_camera.gd`; prueba: `features/player/test/target.gd` | hecho |
| Cuerpo a cuerpo y cambio de arma (Q) | eliseo | `features/weapons/` | `melee.tscn`, `melee.gd`, `melee_stats.gd`, `data/weapons/melee.tres`; en el jugador: nodo `CameraPivot/Melee`, `_equip()` en `player.gd`; señal `player_weapon_changed` | hecho |
| Modelos de armas del jugador (M4A1 y cuchillo melee en mano) | eliseo | `features/player/`, `features/weapons/` | `rifle_in_hand.gd` (`BoneAttachment3D` para el M4A1), `player_animator.gd` (`BoneAttachment3D` para el cuchillo), `rifle_model.tscn`, `melee.tscn` | hecho |
| Objetos recogibles y drops (botiquín, balas, escudo) | eliseo | `features/pickups/` | `pickup.tscn`, `pickup.gd`, modelos y aros de cada tipo en `pickup.tscn` (`Visual/<Tipo>`, `Halos/<Tipo>`), `pickup_stats.gd`, `drop_spawner.tscn`, `drop_spawner.gd`, `data/pickups/{medkit,ammo,armor}.tres`; en el jugador: `collect()` | hecho |
| Animaciones del jugador (modelo de Eliseo) | eliseo | `features/player/` | `player_animator.gd` (en `Visual/Animator`), `Visual` = `assets/models/eliseo.glb`, librería `assets/animations/libraries/eliseo.tres`; señales `fired` (fusil) y `swung` (melee) | hecho |
| HUD conectado al juego (valores iniciales, cambio de arma, recarga) | eliseo (HUD de edwin) | `features/ui/hud/` | `hud.tscn` (todos los nodos del HUD), `hud.gd` (`_ready` conecta `Events`, `_on_weapon_changed`), componentes `hud_vital_bars.gd`, `hud_weapon_panel.gd`, `hud_boss_bar.gd`, `components/hud_docmasita_slot.gd`, efecto `components/docmasita_effect.tscn`; `player.gd` `_announce_state()`; `rifle.gd` emite `player_reload_started` | hecho |
| Docmasita (recoger con E, inmunidad 10 s con F) | eliseo | `features/player/`, `features/pickups/` | `docmasita_power.gd` (creado en `player.gd` `_add_docmasita_power()`), `docmasita_pickup.tscn/.gd`, `player_stats.gd` `docmasita_duration`; el HUD escucha `docmasita_collected` y `docmasita_activated`. Se conserva entre niveles con `Game.has_docmasita` (`core/game.gd`) | hecho |
| General ChuChus, fase 1 (persecución, melee y objetos lanzados) | edwin | `features/enemies/chuchus/` | `chuchus.gd`, `chuchus_thrower.gd`, `chuchus.tscn`, `chuchus_stats.gd`, `thrown_object.gd`, `thrown_object.tscn` (modelos `Visual/{Molotov,Crate,Can}` y esfera `Blast`), `data/bosses/chuchus.tres`, `test/chuchus_test.{gd,tscn}` | hecho |
| General ChuChus, fases 2 y 3 (escudo, reservas, hasta 4 refuerzos, rugido y +20%) | edwin | `features/enemies/chuchus/` | `chuchus_phases.gd`, `chuchus_waves.gd` (palos en Fase 1, monos en Fase 3), `chuchus_reinforcements.gd`, nodos `ShieldAura` y `RageAura` en `chuchus.tscn`, `chuchus_motion.gd`, nodo `ChuchusPhases` en `chuchus.tscn`, `data/bosses/chuchus.tres` | hecho |
| Nivel 2: La hacienda de ChuChus (terreno, atardecer, props y jefe) | edwin | `features/levels/` | `nivel2.gd` (+150 balas al empezar con `player.add_ammo()`), `nivel2.tscn`, `data/levels/nivel2_stats.tres` (Player, HUD, botiquines, DropSpawner y spawn de ChuChus) | hecho |
| Pantallas y flujo (menú completo, carga 5 s, pausa, Game Over y victoria) | edwin | `features/ui/`, `core/`, `data/ui/` | `core/game.gd`, `menu/{main_menu,settings_modal}.tscn/.gd`, `screens/{help_modal,credits_modal,level_transition,pause_overlay,game_over_overlay,victory_overlay,flow_overlay}.tscn/.gd`, `screens/{screen_flow_config,screen_ui_helper}.gd`, `components/tactical_button.gd` (clic de los botones), `data/ui/screens_flow.tres`, `project.godot` (`run/main_scene`) | hecho |
| Audio (música, ambiente, efectos y voces) | joel (sonidos), eliseo (conexión) | `core/audio/`, `data/audio/`, `assets/audio/` | `sound_set.gd` (`SoundSet`), `sfx.gd` (`Sfx.play_3d/play_2d/play_loop`), un `.tres` por sonido, `default_bus_layout.tres`, `features/player/player_sounds.gd`, `features/levels/level_audio.gd`; ganchos en `rifle.gd`, `melee.gd`, `enemy_base.gd`, `armed.gd`, `thrown_object.gd`, `pickup.gd`, `ui_theme_helper.gd`, `main_menu.gd`, `game_over_overlay.gd`, `victory_overlay.gd` | hecho |
| Cinemáticas de transición (intro, Nivel 2 y final) | joel | `features/ui/screens/`, `core/`, `assets/ui_assets/videos/` | `cutscene_player.gd` (`CutscenePlayer`), `cutscene_player.tscn`, `flow_overlay.gd` (cortina negra creada en `_build_curtain()` y fade de música), `core/game.gd` (`start_game`, `enter_level`), `core/cutscene_flow.gd` (`CutsceneFlow`: `play`, `finish`, `on_level_loaded`; se usa con `Game.cutscenes`), `level_transition.gd`, `nivel1.gd`, `data/ui/screens_flow.tres` | hecho |

## Cómo cambiar cosas (chuleta)
Se completa con cada feature. Formato: "Quiero cambiar X → archivo → lugar".

| Quiero cambiar... | Archivo | Dónde |
|---|---|---|
| Daño, cadencia, cargador, reserva, recarga y alcance del fusil | `data/weapons/rifle.tres` | `damage`, `fire_rate`, `magazine_size`, `start_reserve`, `max_reserve`, `reload_time`, `max_range` |
| Daño, espera y alcance del golpe | `data/weapons/melee.tres` | `damage`, `cooldown`, `max_range` |
| Con qué arma se empieza | `features/player/player.gd` | `_ready()`, `_equip(_rifle)` |
| Cuánto da cada objeto | `data/pickups/medkit.tres`, `ammo.tres`, `armor.tres` | `amount` |
| Probabilidad de que caiga un objeto | `features/pickups/drop_spawner.tscn` | `ammo_chance`, `armor_chance` |
| Qué pasa al recoger cada tipo | `features/player/player.gd` | `collect()` |
| Cuándo pasa de caminar a correr en la animación | `features/player/player_animator.gd` | `RUN_THRESHOLD`, `MOVE_THRESHOLD` |
| Posición o tamaño de una cobertura, spawn o trigger | `data/levels/niveles.json` | su `"pos"`, `"tam"`, `"rot_y"` (y regenerar la escena) |
| Qué nivel arma el constructor | la escena del nivel, nodo raíz | `level_id` |
| Posición, giro o tamaño del fusil en la mano | `features/weapons/rifle_model.tscn` | nodo `Visual`, Transform en el Inspector |
| Zoom al apuntar | `data/player/player_stats.tres` | `normal_fov`, `aim_fov`, `aim_zoom_speed` |
| Qué golpea la bala | `features/weapons/rifle.gd` | constante `HIT_MASK` |
| Velocidades, salto, sensibilidad del mouse por defecto | `data/player/player_stats.tres` | Inspector (`walk_speed`, `jump_velocity`, `mouse_sensitivity`...). La sensibilidad elegida en Configuraciones la guarda `SettingsStore` y tiene prioridad |
| Vida y chaleco del jugador (100 / 100, empieza en 50) | `data/player/player_stats.tres` | `max_health`, `max_armor`, `start_armor` |
| Vida o chaleco de una entidad | su escena, nodo `HealthComponent` | Inspector (`max_health`, `max_armor`, `start_armor`) |
| Cómo se reparte el daño entre chaleco y vida | `core/health_component.gd` | `take_damage()` |
| Distancia de la cámara | `features/player/player.tscn` | nodo `SpringArm3D`, `Spring Length` |
| La tecla o botón de una acción | Editor: Proyecto > Configuración del proyecto > Mapa de entradas | la acción (se guarda en `project.godot` `[input]`) |
| Texto del arma en el HUD | `features/ui/hud/hud.gd` | `_on_weapon_changed()` |
| Qué señales escucha el HUD | `features/ui/hud/hud.gd` | `_ready()` |
| Posición, tamaño, colores o fuentes del HUD y de cualquier pantalla | su `.tscn` en `features/ui/` | nodo en el Inspector (los que usa el script tienen nombre único, ej. `%HealthBar`) |
| Duración de la inmunidad de la Docmasita | `data/player/player_stats.tres` | `docmasita_duration` |
| Vida, velocidad, detección o daño de un enemigo | `data/enemies/<tipo>.tres` | Inspector (`max_health`, `patrol_speed`, `chase_speed`, `attack_damage`, etc.) |
| Vida, velocidad, melee, lanzamiento, tiempos de vuelo o radio de molotov de ChuChus | `data/bosses/chuchus.tres` | Inspector (`max_health`, `move_speed`, `melee_*`, `throw_*`, `min_flight_time`, `max_flight_time`, `molotov_*`, `crate_damage`, `can_damage`) |
| Apariencia placeholder de molotov, caja, lata o explosión | `features/enemies/chuchus/thrown_object.tscn` | nodos `Visual/Molotov`, `Visual/Crate`, `Visual/Can` y `Blast`, en el editor |
| Umbral Fase 2, alcance con escudo, radar de refuerzos o bonos Fase 3 | `data/bosses/chuchus.tres` | Inspector (`phase2_health_threshold`, `phase2_throw_range_multiplier`, `reinforcement_detection_range`, `guard_radar_range`, `phase3_*_multiplier`) |
| Oleadas de ChuChus (palos en Fase 1, monos en Fase 3) y avance al lanzar en Fase 3 | `data/bosses/chuchus.tres` | Inspector (`phase1_club_*`, `phase3_monkey_*`, `phase3_throw_move_factor`) |
| Oleadas de monos del Nivel 1 y balas extra del Nivel 2 | `data/levels/nivel1_stats.tres`, `nivel2_stats.tres` | Inspector (`monkey_wave_count`, `monkey_wave_interval`, `bonus_ammo`) |
| Selva, cercas, montañas o suelo del Nivel 1 | `features/levels/nivel1.tscn` | nodos bajo `Landscape/`, en el editor (cada tramo de `Jungle` es un MultiMeshInstance3D) |
| Color o tamaño del escudo de Fase 2 y aura rojiza de Fase 3 | `features/enemies/chuchus/chuchus.tscn` | nodos `ShieldAura` y `RageAura`, en el editor |
| Atardecer, texturas, perímetro o helipuerto del Nivel 2 | `features/levels/nivel2.tscn` | nodos `WorldEnvironment`, `Sun` y el decorado, en el editor |
| Helicóptero, reservas de planta, selva o cerros del Nivel 2 | `features/levels/nivel2.tscn` | sus nodos, en el editor |
| Duración de carga (5 s) y fades de pantallas/modales | `data/ui/screens_flow.tres` | Inspector (`transition_min_seconds`, `modal_fade_seconds`, `screen_fade_seconds`) |
| Respiros, fundido a negro y tiempos de cinemáticas | `data/ui/screens_flow.tres` | Inspector (`post_loading_cutscene_delay`, `menu_pre_cutscene_delay`, `level1_pre_cutscene_delay`, `victory_pre_cutscene_delay`, `curtain_fade_seconds`, `black_hold_seconds`, `cutscene_fade_*`, `skip_prompt_delay_seconds`) |
| Qué video reproduce cada cinemática | `core/game.gd` | constante `CUTSCENES` (`intro`, `nivel2_intro`, `ending`) |
| Textos o imágenes de las pantallas de carga | `features/ui/screens/level_transition.gd` | diccionario `LEVEL_INFO` |
| Fade de las pantallas (funciona en pausa) | `features/ui/screens/screen_ui_helper.gd` | `fade_in()` |
| Controles mostrados en Ayuda o integrantes en Créditos | `features/ui/screens/help_modal.tscn`, `credits_modal.tscn` | textos de los `Label` en el Inspector |
| Botones o imágenes de Pausa, Game Over y Victoria | `features/ui/screens/{pause,game_over,victory}_overlay.tscn` (aspecto) y `.gd` (qué hace cada botón en `_ready()`), `flow_overlay.gd` | `_on_player_died()`, `_on_level_completed()` |
| Escena inicial al pulsar F5 | `project.godot` | sección `[application]`, `run/main_scene` |

## Chuleta de audio
| Quiero cambiar... | Archivo | Dónde |
|---|---|---|
| Volumen, variación o audio de un sonido | `data/audio/<sonido>.tres` | Inspector (`streams`, `volume_db`, `pitch_variation`, `bus`) |
| Sonidos de un tipo de enemigo | `data/enemies/<tipo>.tres` | `hit_sound`, `death_sound`, `attack_sound` |
| Música, ambiente o pasos de un nivel | `data/levels/nivel1_stats.tres`, `nivel2_stats.tres` | `music`, `boss_phase3_music`, `ambient`, `footstep_sound` |
| Cada cuántos metros suena un paso | `features/player/player_sounds.gd` | `STEP_DISTANCE` |
| Buses de audio | `default_bus_layout.tres` | panel Audio del editor |

## Señales importantes (`Events`)
`player_health_changed`, `player_vest_changed`, `player_ammo_changed`, `player_weapon_changed`, `player_died`, `enemy_died`, `boss_health_changed`, `boss_phase_changed`, `level_completed`, `player_reload_started`, `docmasita_collected`, `docmasita_activated`.

## Herramientas de editor (borradas)
Las herramientas que generaron niveles, escenas y librerías de animación (`tools/*.gd`, `level_builder.gd`, etc.) se borraron porque el juego no las usa. Están en el tag de git `herramientas-respaldo`: `git checkout herramientas-respaldo -- tools/`.
