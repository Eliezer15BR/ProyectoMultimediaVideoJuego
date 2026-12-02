class_name LevelTransition
extends Control
## Pantalla de carga entre niveles. Los nodos están en level_transition.tscn;
## este script pone la imagen y los textos del nivel que se va a cargar,
## lo carga en segundo plano y llena la barra. Dura al menos
## transition_min_seconds (data/ui/screens_flow.tres) aunque cargue antes.

const LEVEL_INFO: Dictionary = {
	"nivel1":
	{
		"image": preload("res://assets/ui_assets/images/pantalla_carga_1.jpg"),
		"title": "NIVEL 1 · SELVA DEL CHAPARE",
		"subtitle": "Sobrevive al descenso, derrota a Leojobs y avanza al campamento.",
		"tip": "CONSEJO: Corre con Shift, cambia de arma con Q y recoge suministros con E.",
	},
	"nivel2":
	{
		"image": preload("res://assets/ui_assets/images/pantalla_carga_2.jpg"),
		"title": "NIVEL 2 · CAMPAMENTO DE CHUCHUS",
		"subtitle": "Enfrenta al General ChuChus en sus tres fases para capturarlo.",
		"tip": "CONSEJO: Esquiva los objetos lanzados y controla los refuerzos en fase 2 y 3.",
	},
}

var _config: ScreenFlowConfig = ScreenUiHelper.load_config()
var _target_scene_path: String = ""
var _elapsed: float = 0.0
var _is_switching: bool = false

@onready var _progress_bar: ProgressBar = %ProgressBar
@onready var _status_label: Label = %StatusLabel


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var level_id: String = Game.current_level_id
	var info: Dictionary = LEVEL_INFO.get(level_id, LEVEL_INFO["nivel1"]) as Dictionary
	%BgImage.texture = info["image"]
	%TitleLabel.text = info["title"]
	%SubtitleLabel.text = info["subtitle"]
	%TipLabel.text = info["tip"]
	_progress_bar.value = 0.0
	_target_scene_path = Game.get_level_scene_path(level_id)
	if not _target_scene_path.is_empty():
		ResourceLoader.load_threaded_request(_target_scene_path)
	ScreenUiHelper.fade_in(self, _config.screen_fade_seconds)


func _process(delta: float) -> void:
	if _is_switching or _target_scene_path.is_empty():
		return
	_elapsed += delta
	var progress_arr: Array = []
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(
		_target_scene_path, progress_arr
	)
	var load_ratio: float = _extract_load_ratio(status, progress_arr)
	var min_seconds: float = maxf(_config.transition_min_seconds, 0.1)
	var time_ratio: float = clampf(_elapsed / min_seconds, 0.0, 1.0)
	var shown_ratio: float = minf(time_ratio, load_ratio)
	_progress_bar.value = shown_ratio * 100.0
	_status_label.text = "CARGANDO OPERACIÓN... %d%%" % int(round(shown_ratio * 100.0))
	if time_ratio >= 1.0 and status == ResourceLoader.THREAD_LOAD_LOADED:
		_finish_loading(true)
	elif time_ratio >= 1.0 and status == ResourceLoader.THREAD_LOAD_FAILED:
		_finish_loading(false)


func _extract_load_ratio(status: ResourceLoader.ThreadLoadStatus, progress_arr: Array) -> float:
	if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_FAILED:
		return 1.0
	return clampf(float(progress_arr[0]), 0.0, 0.99) if progress_arr.size() > 0 else 0.0


func _finish_loading(use_packed: bool) -> void:
	_is_switching = true
	if use_packed:
		var packed: PackedScene = (
			ResourceLoader.load_threaded_get(_target_scene_path) as PackedScene
		)
		if packed != null:
			get_tree().change_scene_to_packed(packed)
			return
	get_tree().change_scene_to_file(_target_scene_path)
