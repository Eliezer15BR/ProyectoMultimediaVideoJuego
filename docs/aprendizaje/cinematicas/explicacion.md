# Cinemáticas de transición: explicación

## Qué hace la feature
El juego muestra tres videos (cinemáticas): uno al empezar la partida, otro al pasar del Nivel 1 al Nivel 2 y otro al derrotar a ChuChus, justo antes de la pantalla de Victoria. Antes de cada video la pantalla se funde a negro y la música baja poco a poco. El nivel siguiente se carga **antes** del video (en la pantalla de carga), así al terminar el video se entra al nivel sin esperar. El jugador puede omitir el video con Espacio, Esc, Enter o el botón "OMITIR".

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `core/cutscene_flow.gd` (`CutsceneFlow`) | Decide qué cinemática va, cuándo y a dónde se pasa al terminar. Es un nodo hijo de `Game` (no es autoload); se usa con `Game.cutscenes.<función>()`. |
| `core/game.gd` | Crea `cutscenes`. `start_game()` y `restart_game()` pasan por la cinemática `intro`. `enter_level()` entra al nivel. `_prepare_scene_switch()` llama `cutscenes.reset()`. |
| `features/ui/screens/cutscene_player.gd` + `.tscn` (`CutscenePlayer`) | Pantalla que reproduce el video en 16:9, con fade de entrada/salida y botón de omitir. |
| `features/ui/screens/fade_curtain.gd` (`FadeCurtain`) | Cortina negra a pantalla completa. Funde a negro y baja el bus de música `Music`. |
| `features/ui/screens/flow_overlay.gd` | Crea la cortina (`_build_curtain`), la expone con `fade_to_black()` / `clear_curtain()`, y al completar el Nivel 2 lanza la cinemática `ending`. `open_victory()` abre la Victoria al acabar ese video. |
| `features/ui/screens/level_transition.gd` | Al terminar de cargar, entrega la escena cargada a `Game.cutscenes.on_level_loaded(packed)` en vez de cambiar de escena ella misma. |
| `features/levels/nivel1.gd` | En `_on_fin_trigger_entered` pide `change_level_with_cutscene("nivel2", "nivel2_intro", ...)`. Hace al jugador invulnerable y detiene la oleada de monos. |
| `features/ui/menu/main_menu.gd` | `_is_starting` evita que Jugar arranque la partida dos veces. |
| `features/ui/screens/screen_flow_config.gd` + `data/ui/screens_flow.tres` | Los tiempos de todos los fundidos y esperas. |
| `assets/ui_assets/videos/escena1.ogv`, `escena2.ogv`, `escena3.ogv` | Los videos (formato Ogg Theora, el que lee Godot). |

## Cómo funciona, paso a paso

### A) Jugar desde el menú (cinemática `intro`)
1. Botón Jugar → `MainMenu._on_play_pressed()` → `Game.start_game()`.
2. `start_game()` pone `has_docmasita = false` y llama `cutscenes.change_level_with_cutscene("nivel1", "intro", "menu_pre_cutscene_delay")`.
3. `CutsceneFlow` guarda `_pending_cutscene_id = "intro"` y llama `_fade_and_switch()`: lee los tiempos de `screens_flow.tres` y pide `FlowOverlay.fade_to_black(...)`.
4. `FadeCurtain.fade_to_black()` espera el `delay`, oscurece la pantalla y baja la música a la vez, espera `black_hold_seconds` y llama `_switch_to_scene(TRANSITION_SCENE)`.
5. Se abre la pantalla de carga. En su `_ready` llama `Game.cutscenes.on_screen_ready()` → la cortina se quita.
6. Al llegar al 100 %, `LevelTransition._finish_loading()` llama `Game.cutscenes.on_level_loaded(packed)`.
7. Como hay cinemática pendiente, `on_level_loaded` guarda el nivel ya cargado en `_preloaded_level` y llama `play("intro")` → otro fundido → se abre `cutscene_player.tscn`.
8. `CutscenePlayer._start_video()` pide la ruta con `Game.cutscenes.get_video_path()` y reproduce el video.
9. Cuando el video termina (señal `finished`) o se omite → `_finish_cutscene()` hace fade-out y llama `Game.cutscenes.finish()`.
10. `finish()` mira el campo `"next"` de la cinemática (`"nivel1"`) y llama `Game.enter_level(packed)` con el nivel ya cargado.

### B) Del Nivel 1 al Nivel 2 (`nivel2_intro`)
`nivel1.gd` → `_on_fin_trigger_entered` (solo si Leojobs cayó) → `Game.cutscenes.change_level_with_cutscene("nivel2", "nivel2_intro", "level1_pre_cutscene_delay")` → igual que A desde el paso 3.

### C) Final (`ending`)
ChuChus muere → `Events.level_completed("nivel2")` → `FlowOverlay._on_level_completed` hace invulnerable al jugador y llama `Game.cutscenes.play("ending")` → video → `finish()` ve `"next": "victory"` → `FlowOverlay.open_victory()`.

## Dónde viven los valores
- **Qué video va en cada cinemática y a dónde lleva:** el diccionario `CUTSCENES` en `core/cutscene_flow.gd`.
- **Tiempos** (en `data/ui/screens_flow.tres`, editables desde el Inspector):
  - `menu_pre_cutscene_delay` (0.2), `level1_pre_cutscene_delay` (0.5), `post_loading_cutscene_delay` (0.35), `victory_pre_cutscene_delay` (1.8): espera antes de empezar a oscurecer.
  - `curtain_fade_seconds` (0.75): lo que tarda en ponerse negro.
  - `black_hold_seconds` (0.35): tiempo en negro total.
  - `cutscene_fade_in_seconds` (0.4) / `cutscene_fade_out_seconds` (0.5): fade del video.
  - `skip_prompt_delay_seconds` (1.5): cuándo aparece el botón OMITIR.
- **Volumen al que baja la música:** `MUTED_DB = -40.0` en `fade_curtain.gd`.
- **Tiempo antes de poder omitir con tecla:** `SKIP_GRACE_SECONDS = 0.35` en `cutscene_player.gd`.

## Cómo cambiar X
1. **Cambiar el video de una cinemática:** pon el `.ogv` en `assets/ui_assets/videos/` y cambia el `"video"` de esa entrada en `CUTSCENES` (`core/cutscene_flow.gd`).
2. **Quitar la cinemática del inicio:** en `core/game.gd`, `start_game()`, cambia la línea por `change_level("nivel1")`.
3. **Fundido más lento:** sube `curtain_fade_seconds` en `data/ui/screens_flow.tres`.
4. **Más tiempo para ver caer a ChuChus:** sube `victory_pre_cutscene_delay`.
5. **Que el botón OMITIR salga antes:** baja `skip_prompt_delay_seconds`.
6. **Cambiar las teclas para omitir:** en `cutscene_player.gd`, `_unhandled_input`, la lista de acciones (`jump`, `pause`, `ui_accept`). Siempre acciones del Input Map.
7. **Que la música no baje durante el fundido:** en `fade_curtain.gd`, `fade_to_black()`, quita la línea `tween_method(_set_music_db, ...)`.
8. **Cambiar el texto del botón:** `"OMITIR [ESPACIO]"` en `cutscene_player.gd`, `_build_ui()`.

## Qué pasa si se borra o se rompe cada pieza
- **Un `.ogv` no existe:** `_start_video()` muestra un aviso y llama `finish()` → se salta el video y el juego sigue.
- **`Game.cutscenes.on_screen_ready()` en `level_transition.gd` o `cutscene_player.gd`:** la cortina negra nunca se quita; la pantalla queda en negro.
- **`Game.cutscenes.on_level_loaded(packed)` en `level_transition.gd`:** la carga llega al 100 % y no pasa nada; se queda en la pantalla de carga.
- **`cutscenes.reset()` en `Game._prepare_scene_switch()`:** si vas al menú a mitad de una transición puede quedar una cinemática "pendiente" o `_is_transitioning` en true, y el siguiente Jugar no hace nada.
- **La línea `"next": "victory"` de `ending`:** al acabar el último video se vuelve al menú en vez de mostrar Victoria.
- **`_is_starting` en `main_menu.gd`:** con doble clic en Jugar podría lanzarse dos veces el flujo (el `is_fading` de la cortina también lo frena).
- **`health.invulnerable = true` en `nivel1.gd` o `flow_overlay.gd`:** un enemigo puede matarte durante el fundido y se abriría Game Over encima de la cinemática.
