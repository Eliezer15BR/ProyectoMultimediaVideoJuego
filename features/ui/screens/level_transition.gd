class_name LevelTransition
extends Control
## Pantalla de carga entre niveles: muestra imagen, objetivo y barra configurable.

const CARD_ANCHORS: Vector4 = Vector4(0.0, 1.0, 0.56, 1.0)
const CARD_OFFSETS: Vector4 = Vector4(28.0, -172.0, 0.0, -24.0)
const BAR_HEIGHT: float = 14.0
const LEVEL_INFO: Dictionary = {
	"nivel1":
	{
		"image": "res://assets/ui_assets/images/pantalla_carga_1.jpg",
		"title": "NIVEL 1 · SELVA DEL CHAPARE",
		"subtitle": "Sobrevive al descenso, derrota a Leojobs y avanza al campamento.",
		"tip": "CONSEJO: Corre con Shift, cambia de arma con Q y recoge suministros con E.",
	},
	"nivel2":
	{
		"image": "res://assets/ui_assets/images/pantalla_carga_2.jpg",
		"title": "NIVEL 2 · CAMPAMENTO DE CHUCHUS",
		"subtitle": "Enfrenta al General ChuChus en sus tres fases para capturarlo.",
		"tip": "CONSEJO: Esquiva los objetos lanzados y controla los refuerzos en fase 2 y 3.",
	},
}

var _config: ScreenFlowConfig
var _target_scene_path: String = ""
var _elapsed: float = 0.0
var _is_switching: bool = false
var _progress_bar: ProgressBar
var _status_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_config = ScreenUiHelper.load_config()
	var level_id: String = Game.current_level_id
	_target_scene_path = Game.get_level_scene_path(level_id)
	var info: Dictionary = LEVEL_INFO.get(level_id, LEVEL_INFO["nivel1"]) as Dictionary
	ScreenUiHelper.add_screen_background(
		self, info["image"] as String, ScreenUiHelper.BG_FALLBACK_DARK
	)
	_build_loading_card(info)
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


func _build_loading_card(info: Dictionary) -> void:
	var panel: PanelContainer = ScreenUiHelper.make_card_panel(
		ScreenUiHelper.BG_CARD_DARK, UiThemeHelper.AMBER_TOP
	)
	UiThemeHelper.set_box_rect(panel, CARD_ANCHORS, CARD_OFFSETS)
	add_child(panel)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	col.add_child(
		UiThemeHelper.make_label(
			info["title"] as String, 22, UiThemeHelper.AMBER_TOP, UiThemeHelper.FONT_BLACK_OPS
		)
	)
	var sub: Label = UiThemeHelper.make_label(
		info["subtitle"] as String, 14, UiThemeHelper.CREAM_TEXT
	)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(sub)
	var tip: Label = UiThemeHelper.make_label(
		info["tip"] as String, 12, UiThemeHelper.MUTED_TEXT, UiThemeHelper.FONT_CHAKRA_LIGHT
	)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(tip)
	_build_progress_block(col)


func _build_progress_block(parent: VBoxContainer) -> void:
	_status_label = UiThemeHelper.make_label(
		"CARGANDO OPERACIÓN... 0%", 13, UiThemeHelper.AMBER_TOP
	)
	parent.add_child(_status_label)
	var bar_holder: Control = Control.new()
	bar_holder.custom_minimum_size = Vector2(0.0, BAR_HEIGHT)
	parent.add_child(bar_holder)
	_progress_bar = UiThemeHelper.make_bar(UiThemeHelper.BG_TRACK, UiThemeHelper.AMBER_TOP, 0.0)
	bar_holder.add_child(_progress_bar)
