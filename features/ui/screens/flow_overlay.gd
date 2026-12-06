class_name FlowOverlay
extends CanvasLayer
## Capa que siempre está encima del juego (la crea Game) y coordina las
## pantallas de Pausa, Game Over y Victoria (instancias en flow_overlay.tscn)
## y la cortina negra de las cinemáticas.
## Funciona aunque el juego esté en pausa (process_mode = Always en la escena).

const FINAL_LEVEL_ID: String = "nivel2"
const MUSIC_BUS_NAME: String = "Music"
const MUTED_DB: float = -40.0

var _curtain: ColorRect
var _curtain_tween: Tween = null
var _is_transitioning: bool = false

@onready var _pause: PauseOverlay = %Pause
@onready var _game_over: GameOverOverlay = %GameOver
@onready var _victory: VictoryOverlay = %Victory


func _ready() -> void:
	_build_curtain()
	_connect_signals()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if not Game.is_in_gameplay() or _is_end_screen_open() or _is_transitioning:
		return
	get_viewport().set_input_as_handled()
	if _pause.visible:
		_handle_pause_back()
	else:
		_open_pause()


## Cierra los overlays sin tocar la cortina negra (al cambiar de escena).
func close_overlays() -> void:
	_pause.close_screen()
	_game_over.close_screen()
	_victory.close_screen()


## Cierra todos los overlays y limpia la cortina antes de cambiar de escena.
func hide_all() -> void:
	close_overlays()
	clear_curtain()


## Espera un respiro, funde a negro bajando la música y ejecuta on_done.
func fade_to_black(delay: float, fade_time: float, hold_time: float, on_done: Callable) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_pause.close_screen()
	if _curtain_tween != null:
		_curtain_tween.kill()
	_curtain.visible = true
	_curtain.modulate.a = 0.0
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	_curtain_tween = create_tween()
	_curtain_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if delay > 0.0:
		_curtain_tween.tween_interval(delay)
	var fade_dur: float = maxf(fade_time, 0.05)
	_curtain_tween.tween_property(_curtain, "modulate:a", 1.0, fade_dur)
	_curtain_tween.parallel().tween_method(_set_music_db, _get_music_db(), MUTED_DB, fade_dur)
	if hold_time > 0.0:
		_curtain_tween.tween_interval(hold_time)
	_curtain_tween.tween_callback(on_done)


## Oculta la cortina negra y restaura el volumen del bus de música.
func clear_curtain() -> void:
	if _curtain_tween != null:
		_curtain_tween.kill()
		_curtain_tween = null
	_is_transitioning = false
	_curtain.visible = false
	_curtain.modulate.a = 0.0
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_music_db(0.0)


## Muestra la pantalla de Victoria al terminar la cinemática final.
func open_victory() -> void:
	if _is_end_screen_open():
		return
	clear_curtain()
	_pause.close_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_victory.open_screen()


## Crea la cortina negra encima de todas las pantallas (para los fundidos).
func _build_curtain() -> void:
	_curtain = ColorRect.new()
	_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_curtain.color = Color.BLACK
	_curtain.visible = false
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_curtain)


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
	if not Game.is_in_gameplay() or _is_end_screen_open() or _is_transitioning:
		return
	_pause.close_screen()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_game_over.open_screen()


func _on_level_completed(level_id: String) -> void:
	if level_id != FINAL_LEVEL_ID or _is_end_screen_open() or _is_transitioning:
		return
	_protect_player()
	Game.play_cutscene("ending")


func _protect_player() -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var health: HealthComponent = player.get_node_or_null("HealthComponent") as HealthComponent
	if health != null:
		health.invulnerable = true


func _get_music_db() -> float:
	var idx: int = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	return AudioServer.get_bus_volume_db(idx) if idx != -1 else 0.0


func _set_music_db(volume_db: float) -> void:
	var idx: int = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if idx != -1:
		AudioServer.set_bus_volume_db(idx, volume_db)
