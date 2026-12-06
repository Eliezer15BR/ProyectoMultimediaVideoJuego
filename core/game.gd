extends Node
## Estado global del juego: flujo de menú, transiciones y niveles activos.
## Es uno de los dos únicos autoloads permitidos (el otro es Events).

const MENU_SCENE: String = "res://features/ui/menu/main_menu.tscn"
const TRANSITION_SCENE: String = "res://features/ui/screens/level_transition.tscn"
const FLOW_OVERLAY_SCENE: PackedScene = preload("res://features/ui/screens/flow_overlay.tscn")
const CUTSCENE_SCENE: String = "res://features/ui/screens/cutscene_player.tscn"
const VIDEO_DIR: String = "res://assets/ui_assets/videos/"
const LEVEL_SCENES: Dictionary = {
	"nivel1": "res://features/levels/nivel1.tscn",
	"nivel2": "res://features/levels/nivel2.tscn",
}
const CUTSCENES: Dictionary = {
	"intro":
	{"video": VIDEO_DIR + "escena1.ogv", "next": "nivel1", "delay": "post_loading_cutscene_delay"},
	"nivel2_intro":
	{"video": VIDEO_DIR + "escena2.ogv", "next": "nivel2", "delay": "post_loading_cutscene_delay"},
	"ending":
	{"video": VIDEO_DIR + "escena3.ogv", "next": "victory", "delay": "victory_pre_cutscene_delay"},
}

var current_level_id: String = "nivel1"
var current_cutscene_id: String = ""
## True si el jugador tiene la Docmasita guardada (sin usar). Vive aquí para
## que no se pierda al cambiar de escena (del Nivel 1 al Nivel 2).
var has_docmasita: bool = false
var _flow_overlay: FlowOverlay
var _is_transitioning: bool = false
var _pending_cutscene_id: String = ""
var _preloaded_level: PackedScene = null


func _ready() -> void:
	_flow_overlay = FLOW_OVERLAY_SCENE.instantiate()
	add_child(_flow_overlay)


## Atajo skip_level (F12): en el Nivel 1 salta directo al Nivel 2.
func _process(_delta: float) -> void:
	if current_level_id == "nivel1" and Input.is_action_just_pressed("skip_level"):
		change_level("nivel2")


## Inicia partida desde el menú: carga Nivel 1 y luego reproduce la cinemática 1.
func start_game() -> void:
	has_docmasita = false
	change_level_with_cutscene("nivel1", "intro", "menu_pre_cutscene_delay")


## Funde a negro, abre pantalla de carga y programa una cinemática al 100%.
func change_level_with_cutscene(level_id: String, cutscene_id: String, delay_key: String) -> void:
	if _is_transitioning or not LEVEL_SCENES.has(level_id) or not CUTSCENES.has(cutscene_id):
		return
	current_level_id = level_id
	_pending_cutscene_id = cutscene_id
	_preloaded_level = null
	_fade_and_switch(delay_key, _switch_to_scene.bind(TRANSITION_SCENE))


## Inicia una cinemática con respiro breve, fundido a negro y cambio de escena.
func play_cutscene(cutscene_id: String) -> void:
	if _is_transitioning or not CUTSCENES.has(cutscene_id):
		return
	current_cutscene_id = cutscene_id
	var info: Dictionary = CUTSCENES[cutscene_id] as Dictionary
	_fade_and_switch(str(info["delay"]), _switch_to_scene.bind(CUTSCENE_SCENE))


## Retira la cortina negra cuando la pantalla destino ya montó su fondo.
func on_screen_ready() -> void:
	_is_transitioning = false
	if _flow_overlay != null:
		_flow_overlay.clear_curtain()


## Recibe el nivel ya precargado desde LevelTransition y decide si va cinemática.
func on_level_loaded(packed: PackedScene) -> void:
	if not _pending_cutscene_id.is_empty():
		var next_cutscene: String = _pending_cutscene_id
		_pending_cutscene_id = ""
		_preloaded_level = packed
		play_cutscene(next_cutscene)
		return
	_enter_level(packed)


## Devuelve la ruta del video de la cinemática activa.
func get_current_cutscene_path() -> String:
	var info: Dictionary = CUTSCENES.get(current_cutscene_id, {}) as Dictionary
	return str(info.get("video", ""))


## Avanza al nivel precargado o pantalla final al terminar la cinemática.
func finish_cutscene() -> void:
	var info: Dictionary = CUTSCENES.get(current_cutscene_id, {}) as Dictionary
	var next_target: String = str(info.get("next", ""))
	_is_transitioning = false
	current_cutscene_id = ""
	if next_target == "victory":
		_flow_overlay.open_victory()
		return
	if LEVEL_SCENES.has(next_target):
		current_level_id = next_target
		var packed: PackedScene = _preloaded_level
		_preloaded_level = null
		_enter_level(packed)
		return
	go_to_menu()


## Vuelve al menú principal limpiando pausa y liberando el mouse.
func go_to_menu() -> void:
	_prepare_scene_switch(true)
	get_tree().change_scene_to_file(MENU_SCENE)


## Carga el nivel indicado pasando por la pantalla de transición.
func change_level(level_id: String) -> void:
	if not LEVEL_SCENES.has(level_id):
		push_warning("Game.change_level: nivel desconocido '%s'." % level_id)
		return
	current_level_id = level_id
	_prepare_scene_switch(true)
	get_tree().change_scene_to_file(TRANSITION_SCENE)


## Reinicia el nivel actual (opción "reiniciar nivel" de Pausa y Game Over).
func restart_level() -> void:
	_sync_current_level_id()
	_prepare_scene_switch(false)
	get_tree().reload_current_scene()


## Reinicia el juego completo omitiendo el menú (carga Nivel 1 -> escena1 -> Nivel 1).
func restart_game() -> void:
	has_docmasita = false
	change_level_with_cutscene("nivel1", "intro", "menu_pre_cutscene_delay")


## Devuelve true si la escena activa corresponde a uno de los niveles jugables.
func is_in_gameplay() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	return scene.scene_file_path in LEVEL_SCENES.values()


## Devuelve la ruta .tscn correspondiente a un ID de nivel.
func get_level_scene_path(level_id: String) -> String:
	return str(LEVEL_SCENES.get(level_id, LEVEL_SCENES["nivel1"]))


func _fade_and_switch(delay_key: String, on_done: Callable) -> void:
	_is_transitioning = true
	var cfg: ScreenFlowConfig = ScreenUiHelper.load_config()
	_flow_overlay.fade_to_black(
		float(cfg.get(delay_key)), cfg.curtain_fade_seconds, cfg.black_hold_seconds, on_done
	)


func _switch_to_scene(scene_path: String) -> void:
	if _flow_overlay != null:
		_flow_overlay.close_overlays()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(scene_path)


func _enter_level(packed: PackedScene) -> void:
	_prepare_scene_switch(false)
	if packed != null:
		get_tree().change_scene_to_packed(packed)
		return
	get_tree().change_scene_to_file(get_level_scene_path(current_level_id))


func _prepare_scene_switch(show_cursor: bool) -> void:
	_is_transitioning = false
	current_cutscene_id = ""
	_pending_cutscene_id = ""
	_preloaded_level = null
	if _flow_overlay != null:
		_flow_overlay.hide_all()
	get_tree().paused = false
	if show_cursor:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _sync_current_level_id() -> void:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	for level_id: String in LEVEL_SCENES.keys():
		if LEVEL_SCENES[level_id] == scene.scene_file_path:
			current_level_id = level_id
			return
