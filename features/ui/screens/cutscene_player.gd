class_name CutscenePlayer
extends Control
## Reproductor de cinemáticas con proporción 16:9, fade-in/out y botón de omitir.

const DEFAULT_ASPECT: float = 16.0 / 9.0
const SKIP_GRACE_SECONDS: float = 0.35
const END_HOLD_SECONDS: float = 0.25
const SKIP_BTN_SIZE: Vector2 = Vector2(220.0, 38.0)
const SKIP_BTN_OFFSETS: Vector4 = Vector4(-248.0, -62.0, -28.0, -24.0)

var _config: ScreenFlowConfig
var _aspect: AspectRatioContainer
var _video: VideoStreamPlayer
var _skip_button: Button
var _can_skip: bool = false
var _is_finishing: bool = false
var _aspect_synced: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_config = ScreenUiHelper.load_config()
	_build_ui()
	Game.cutscenes.on_screen_ready.call_deferred()
	_start_video()


func _process(_delta: float) -> void:
	if _aspect_synced or not _video.is_playing():
		return
	var tex: Texture2D = _video.get_video_texture()
	if tex != null and tex.get_height() > 0:
		_aspect.ratio = float(tex.get_width()) / float(tex.get_height())
		_aspect_synced = true


func _unhandled_input(event: InputEvent) -> void:
	if _is_finishing or not _can_skip:
		return
	var skip_pressed: bool = (
		event.is_action_pressed("jump")
		or event.is_action_pressed("pause")
		or event.is_action_pressed("ui_accept")
	)
	if skip_pressed:
		get_viewport().set_input_as_handled()
		_finish_cutscene()


func _build_ui() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color.BLACK
	add_child(bg)

	_aspect = AspectRatioContainer.new()
	_aspect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_aspect.ratio = DEFAULT_ASPECT
	_aspect.stretch_mode = AspectRatioContainer.STRETCH_FIT
	add_child(_aspect)

	_video = VideoStreamPlayer.new()
	_video.expand = true
	_video.autoplay = false
	_video.modulate.a = 0.0
	_video.finished.connect(_finish_cutscene)
	_aspect.add_child(_video)

	_skip_button = _make_skip_button()
	UiThemeHelper.set_box_rect(_skip_button, Vector4(1.0, 1.0, 1.0, 1.0), SKIP_BTN_OFFSETS)
	_skip_button.visible = false
	_skip_button.modulate.a = 0.0
	_skip_button.pressed.connect(_finish_cutscene)
	add_child(_skip_button)


## Botón OMITIR: TacticalButton (sonido de clic) con estilo oscuro y texto ámbar.
func _make_skip_button() -> TacticalButton:
	var btn: TacticalButton = TacticalButton.new()
	btn.text = "OMITIR [ESPACIO]"
	btn.custom_minimum_size = SKIP_BTN_SIZE
	btn.add_theme_font_override("font", UiThemeHelper.FONT_CHAKRA_BOLD)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", UiThemeHelper.CREAM_TEXT)
	btn.add_theme_color_override("font_hover_color", UiThemeHelper.AMBER_TOP)
	btn.add_theme_stylebox_override("normal", UiThemeHelper.make_panel_style())
	var hover: StyleBoxFlat = UiThemeHelper.make_panel_style(
		UiThemeHelper.BG_PANEL, UiThemeHelper.AMBER_TOP
	)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	return btn


func _start_video() -> void:
	var path: String = Game.cutscenes.get_video_path()
	if path.is_empty() or not ResourceLoader.exists(path):
		push_warning("CutscenePlayer: no se encontró el video '%s'." % path)
		Game.cutscenes.finish.call_deferred()
		return
	var stream: VideoStream = load(path) as VideoStream
	if stream == null:
		push_warning("CutscenePlayer: no se pudo cargar '%s'." % path)
		Game.cutscenes.finish.call_deferred()
		return
	_video.stream = stream
	_video.play()
	var tw: Tween = create_tween()
	tw.tween_property(_video, "modulate:a", 1.0, _config.cutscene_fade_in_seconds)
	_schedule_skip_ui()


func _schedule_skip_ui() -> void:
	get_tree().create_timer(SKIP_GRACE_SECONDS).timeout.connect(func() -> void: _can_skip = true)
	get_tree().create_timer(_config.skip_prompt_delay_seconds).timeout.connect(_show_skip_button)


func _show_skip_button() -> void:
	if _is_finishing:
		return
	_skip_button.visible = true
	var tw: Tween = create_tween()
	tw.tween_property(_skip_button, "modulate:a", 0.88, _config.modal_fade_seconds)


func _finish_cutscene() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	_can_skip = false
	_skip_button.disabled = true
	var tw: Tween = create_tween().set_parallel(true)
	tw.tween_property(_video, "modulate:a", 0.0, _config.cutscene_fade_out_seconds)
	tw.tween_property(_video, "volume_db", -40.0, _config.cutscene_fade_out_seconds)
	tw.tween_property(_skip_button, "modulate:a", 0.0, _config.cutscene_fade_out_seconds)
	tw.chain().tween_callback(_video.stop)
	tw.chain().tween_interval(END_HOLD_SECONDS)
	tw.chain().tween_callback(Game.cutscenes.finish)
