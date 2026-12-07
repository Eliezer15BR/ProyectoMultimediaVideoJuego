class_name CutsceneFlow
extends Node
## Flujo de las cinemáticas (videos .ogv entre niveles). Es un nodo hijo de
## Game: se usa desde cualquier script con Game.cutscenes.<función>().
## Game sigue encargándose de cambiar de escena; aquí solo se decide qué
## cinemática va, cuándo y a dónde se pasa al terminar.

const CUTSCENE_SCENE: String = "res://features/ui/screens/cutscene_player.tscn"
const VIDEO_DIR: String = "res://assets/ui_assets/videos/"
## Cada cinemática: su video, a dónde va al terminar y qué espera usa antes.
const CUTSCENES: Dictionary = {
	"intro":
	{"video": VIDEO_DIR + "escena1.ogv", "next": "nivel1", "delay": "post_loading_cutscene_delay"},
	"nivel2_intro":
	{"video": VIDEO_DIR + "escena2.ogv", "next": "nivel2", "delay": "post_loading_cutscene_delay"},
	"ending":
	{"video": VIDEO_DIR + "escena3.ogv", "next": "victory", "delay": "victory_pre_cutscene_delay"},
}

var current_cutscene_id: String = ""
var _flow_overlay: FlowOverlay
var _is_transitioning: bool = false
var _pending_cutscene_id: String = ""
var _preloaded_level: PackedScene = null


func _init(flow_overlay: FlowOverlay) -> void:
	_flow_overlay = flow_overlay


## Funde a negro, abre la pantalla de carga y deja programada la cinemática.
func change_level_with_cutscene(level_id: String, cutscene_id: String, delay_key: String) -> void:
	if _is_transitioning or not Game.LEVEL_SCENES.has(level_id):
		return
	if not CUTSCENES.has(cutscene_id):
		return
	Game.current_level_id = level_id
	_pending_cutscene_id = cutscene_id
	_preloaded_level = null
	_fade_and_switch(delay_key, _switch_to_scene.bind(Game.TRANSITION_SCENE))


## Inicia una cinemática: espera un poco, funde a negro y cambia de escena.
func play(cutscene_id: String) -> void:
	if _is_transitioning or not CUTSCENES.has(cutscene_id):
		return
	current_cutscene_id = cutscene_id
	var info: Dictionary = CUTSCENES[cutscene_id] as Dictionary
	_fade_and_switch(str(info["delay"]), _switch_to_scene.bind(CUTSCENE_SCENE))


## Quita la cortina negra cuando la pantalla nueva ya está lista.
func on_screen_ready() -> void:
	_is_transitioning = false
	_flow_overlay.clear_curtain()


## La pantalla de carga terminó: si había cinemática pendiente va primero.
func on_level_loaded(packed: PackedScene) -> void:
	if _pending_cutscene_id.is_empty():
		Game.enter_level(packed)
		return
	var next_cutscene: String = _pending_cutscene_id
	_pending_cutscene_id = ""
	_preloaded_level = packed
	play(next_cutscene)


## Devuelve la ruta del video de la cinemática que se está mostrando.
func get_video_path() -> String:
	var info: Dictionary = CUTSCENES.get(current_cutscene_id, {}) as Dictionary
	return str(info.get("video", ""))


## Al terminar el video: entra al nivel ya cargado o abre la Victoria.
func finish() -> void:
	var info: Dictionary = CUTSCENES.get(current_cutscene_id, {}) as Dictionary
	var next_target: String = str(info.get("next", ""))
	var packed: PackedScene = _preloaded_level
	reset()
	if next_target == "victory":
		_flow_overlay.open_victory()
	elif Game.LEVEL_SCENES.has(next_target):
		Game.current_level_id = next_target
		Game.enter_level(packed)
	else:
		Game.go_to_menu()


## Olvida cualquier cinemática pendiente (Game lo llama al cambiar de escena).
func reset() -> void:
	_is_transitioning = false
	current_cutscene_id = ""
	_pending_cutscene_id = ""
	_preloaded_level = null


func _fade_and_switch(delay_key: String, on_done: Callable) -> void:
	_is_transitioning = true
	var cfg: ScreenFlowConfig = ScreenUiHelper.load_config()
	_flow_overlay.fade_to_black(
		float(cfg.get(delay_key)), cfg.curtain_fade_seconds, cfg.black_hold_seconds, on_done
	)


func _switch_to_scene(scene_path: String) -> void:
	_flow_overlay.close_overlays()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(scene_path)
