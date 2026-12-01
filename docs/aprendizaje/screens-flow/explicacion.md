# Explicación: Pantallas y flujo (`edwin/screens-flow`)

## 1. Qué hace esta feature
Conecta todo el ciclo de vida jugable de **La captura del ChuChus** sin duplicar código en cada nivel ni crear autoloads extra:

```text
F5 (main_scene)
  └─▶ MainMenu (Jugar / Ayuda / Configuraciones / Créditos / Salir)
        └─▶ Game.start_game()
              └─▶ LevelTransition (pantalla_carga_1.jpg · 5 s)
                    └─▶ Nivel 1 (Pausa con Esc · Game Over al morir)
                          └─▶ N1_T_FIN llama Game.change_level("nivel2")
                                └─▶ LevelTransition (pantalla_carga_2.jpg · 5 s)
                                      └─▶ Nivel 2 (Pausa · Game Over · Victoria al derrotar a ChuChus)
```

## 2. Por qué se diseñó así (decisiones clave)
1. **Solo 2 autoloads (`Events` y `Game`):** en lugar de crear un tercer autoload para los overlays, `core/game.gd` instancia un único `FlowOverlay` (`CanvasLayer` capa `20`, `process_mode = PROCESS_MODE_ALWAYS`) al arrancar. Así Pausa, Game Over y Victoria existen en cualquier nivel (incluso si abres `nivel2.tscn` directamente con `F6`).
2. **Detección segura de partida activa (`Game.is_in_gameplay()`):** comprueba si la escena actual está dentro de `LEVEL_SCENES.values()`. Gracias a esto:
   - Pulsar `Esc` (`pause`) en el Menú Principal o en la pantalla de carga **no** abre el menú de pausa.
   - Si abres `nivel1.tscn` o `nivel2.tscn` suelto con `F6`, Pausa, Game Over y Victoria funcionan igual.
3. **Respeto a `main_menu.tscn` en modo prueba:** `MainMenu` solo llama a `Game.start_game()` si `auto_start_game` es `true` y `get_tree().current_scene == self`. Así el sandbox de UI (`ui_sandbox_test.tscn`) sigue pudiendo previsualizar el menú sin disparar el cambio de escena.
4. **Carga asíncrona + duración configurable (`LevelTransition` + `data/ui/screens_flow.tres`):** usa `ResourceLoader.load_threaded_request()` en segundo plano y lee `transition_min_seconds` (`5.0 s`) desde `data/ui/screens_flow.tres` (`ScreenFlowConfig`). Calcula `minf(time_ratio, load_ratio)` para que la barra avance fluida y solo cambie a la escena cuando terminan **ambos**: el tiempo mínimo y la carga real.
5. **Reutilización visual (`ScreenUiHelper`):** los fondos con fallback (`add_screen_background`), los fades compatibles con pausa (`fade_in`), las tarjetas tácticas (`make_card_panel`) y los modales centrados (`build_centered_modal`) viven en `features/ui/screens/screen_ui_helper.gd` para evitar código repetido y colores mágicos.
6. **Integración con las ilustraciones dedicadas:**
   - `pantalla_carga_1.jpg` y `pantalla_carga_2.jpg` muestran la tarjeta de carga abajo a la izquierda para no tapar el logo inferior derecho ni el foco de la escena.
   - `img_game_over.jpg` ya incluye el texto **"HAS MUERTO"** en el centro, así que `GameOverOverlay` coloca los botones abajo sin tapar el arte ni el casco.
   - `img_victory.jpg` ya incluye **"MISIÓN CUMPLIDA"** en la mitad izquierda, así que `VictoryOverlay` coloca sus botones debajo a la izquierda dejando libre al soldado y el helicóptero.
   - Todas las pantallas tienen **fallback** oscuro con título de texto por si faltara alguna imagen.
7. **Pausa limpia (`PROCESS_MODE_ALWAYS`):** cuando el juego se pausa (`get_tree().paused = true`), los nodos de gameplay se congelan, pero `FlowOverlay` y sus hijos (`PauseOverlay`, `SettingsModal`, `GameOverOverlay`, `VictoryOverlay`, `CreditsModal`) siguen respondiendo al mouse y a sus tweens (`Tween.TWEEN_PAUSE_PROCESS`). Antes de cambiar o recargar escena, `Game._prepare_scene_switch()` llama a `_flow_overlay.hide_all()` y quita la pausa.

## 3. Mapa de archivos
- `core/game.gd`: orquestador del flujo (`current_level_id`, `start_game`, `go_to_menu`, `change_level`, `restart_level`, `restart_game`, `is_in_gameplay`).
- `data/ui/screens_flow.tres` y `features/ui/screens/screen_flow_config.gd`: `Resource` editable con los tiempos de transición (`5 s`) y fades.
- `features/ui/screens/screen_ui_helper.gd`: colores compartidos, carga del `.tres`, fondos con fallback, `fade_in`, `make_card_panel` y `build_centered_modal`.
- `features/ui/menu/main_menu.gd`: añade botones `AYUDA`, `CRÉDITOS` y `SALIR`, libera el mouse al entrar y conecta `JUGAR` con `Game.start_game()`.
- `features/ui/screens/help_modal.gd`: modal con los controles de `docs/controles.md` y objetivo de los dos niveles.
- `features/ui/screens/credits_modal.gd`: modal de créditos reutilizado por el Menú Principal y por la pantalla de Victoria.
- `features/ui/screens/level_transition.gd`: pantalla de carga con `ResourceLoader` en hilo y datos de Nivel 1 / Nivel 2.
- `features/ui/screens/pause_overlay.gd`: menú de pausa con `Reanudar`, `Configuraciones` (reutiliza `SettingsModal`), `Reiniciar nivel` y `Menú principal`.
- `features/ui/screens/game_over_overlay.gd`: pantalla de derrota con `Reiniciar nivel`, `Reiniciar juego` y `Menú principal`.
- `features/ui/screens/victory_overlay.gd`: pantalla de victoria con `Jugar de nuevo`, `Créditos` y `Menú`.
- `features/ui/screens/flow_overlay.gd`: `CanvasLayer` persistente (capa `20`) que escucha `"pause"`, `Events.player_died` y `Events.level_completed`.
- `features/ui/tools/build_screens_scenes.gd`: `@tool EditorScript` que genera `features/ui/screens/level_transition.tscn`.
- `project.godot`: configura `run/main_scene="res://features/ui/menu/main_menu.tscn"` delimitado con comentarios `; [INICIO edwin/screens-flow]` y `; [FIN edwin/screens-flow]`.
