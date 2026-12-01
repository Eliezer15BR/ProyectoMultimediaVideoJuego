class_name FlowOverlay
extends CanvasLayer
## Capa persistente (capa 20) que coordina Pausa, Game Over y Victoria.

const OVERLAY_LAYER: int = 20
const FINAL_LEVEL_ID: String = "nivel2"

var _pause: PauseOverlay
var _game_over: GameOverOverlay
var _victory: VictoryOverlay


func _ready() -> void:
	layer = OVERLAY_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_screens()
	_connect_signals()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if not Game.is_in_gameplay() or _is_end_screen_open():
		return
	get_viewport().set_input_as_handled()
	if _pause.visible:
		_handle_pause_back()
	else:
		_open_pause()


## Cierra todos los overlays antes de cambiar o recargar una escena.
func hide_all() -> void:
	_pause.close_screen()
	_game_over.close_screen()
	_victory.close_screen()


func _build_screens() -> void:
	_pause = PauseOverlay.new()
	_game_over = GameOverOverlay.new()
	_victory = VictoryOverlay.new()
	add_child(_pause)
	add_child(_game_over)
	add_child(_victory)


func _connect_signals() -> void:
	_pause.resume_requested.connect(_resume_game)
	_pause.restart_level_requested.connect(Game.restart_level)
	_pause.menu_requested.connect(Game.go_to_menu)
	_game_over.restart_level_requested.connect(Game.restart_level)
	_game_over.restart_game_requested.connect(Game.restart_game)
	_game_over.menu_requested.connect(Game.go_to_menu)
	_victory.play_again_requested.connect(Game.restart_game)
	_victory.menu_requested.connect(Game.go_to_menu)
	Events.player_died.connect(_on_player_died)
	Events.level_completed.connect(_on_level_completed)


func _is_end_screen_open() -> bool:
	return _game_over.visible or _victory.visible


func _open_pause() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_pause.open_screen()


func _handle_pause_back() -> void:
	if _pause.is_settings_open():
		_pause.close_settings()
		return
	_resume_game()


func _resume_game() -> void:
	_pause.close_screen()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_player_died() -> void:
	if not Game.is_in_gameplay() or _is_end_screen_open():
		return
	_pause.close_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_game_over.open_screen()


func _on_level_completed(level_id: String) -> void:
	if level_id != FINAL_LEVEL_ID or _is_end_screen_open():
		return
	_pause.close_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_victory.open_screen()
