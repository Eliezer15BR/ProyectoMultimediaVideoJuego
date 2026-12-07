# Respuestas: cinemáticas de transición

No abrir hasta terminar el examen.

1. En `core/cutscene_flow.gd`, la constante `CUTSCENES`, entrada `"nivel2_intro"`: `"video": VIDEO_DIR + "escena2.ogv"` y `"next": "nivel2"`.

2. `data/ui/screens_flow.tres`, valor `curtain_fade_seconds`: de `0.75` a `1.5` (se edita desde el Inspector; el campo está declarado en `screen_flow_config.gd`).

3. Se crea en `core/game.gd`, `_ready()`: `cutscenes = CutsceneFlow.new(_flow_overlay)` y `add_child(cutscenes)`. Queda como nodo hijo del autoload `Game`, así que se usa con `Game.cutscenes.<función>()`, por ejemplo `Game.cutscenes.get_video_path()` y `Game.cutscenes.finish()` en `cutscene_player.gd`.

4. La barra llega al 100 % pero nadie cambia de escena: el juego se queda en la pantalla de carga. Antes, `level_transition.gd` cambiaba de escena él mismo; ahora le entrega el nivel cargado a `CutsceneFlow`, que decide si va primero una cinemática o se entra directo (`Game.enter_level`).

5. `CutscenePlayer._start_video()` ve que el archivo no existe (`ResourceLoader.exists`), muestra un `push_warning` y llama `Game.cutscenes.finish.call_deferred()`. Se salta el video y se entra al Nivel 2 normalmente. (Es posible que Godot también muestre un error de importación al abrir el proyecto.)

6. Primero la pantalla de carga y después la cinemática. Así el Nivel 1 se carga mientras se ve la barra, y al terminar el video se entra sin esperar. El nivel ya cargado se guarda en `_preloaded_level` (en `CutsceneFlow.on_level_loaded`) y se usa en `finish()` → `Game.enter_level(packed)`.

7. Pasos:
   - `data/ui/screens_flow.tres` → `skip_prompt_delay_seconds` = `0.5`.
   - `features/ui/screens/cutscene_player.gd`, `_build_ui()`: cambiar `"OMITIR [ESPACIO]"` por `"SALTAR [ESPACIO]"`.
   - Probar: Jugar → al empezar el video, el botón sale casi enseguida con el texto nuevo.

8. En `core/game.gd`, `start_game()`, reemplazar
   `cutscenes.change_level_with_cutscene("nivel1", "intro", "menu_pre_cutscene_delay")`
   por `change_level("nivel1")` (deja `has_docmasita = false`). No se toca `nivel1.gd` ni `flow_overlay.gd`, así que `nivel2_intro` y `ending` siguen igual. `change_level` llama `_prepare_scene_switch` → `cutscenes.reset()`, que deja sin cinemática pendiente; por eso `on_level_loaded` entra directo al nivel. (Opcional: hacer lo mismo en `restart_game()` si "reiniciar juego" tampoco debe mostrarla.)
