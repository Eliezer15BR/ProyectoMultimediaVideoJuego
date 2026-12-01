class_name MainMenu
extends Control
## Menú principal de "La captura del ChuChus" con título en mitad izquierda y modal.

signal play_requested
signal settings_changed(settings: Dictionary)

const BG_PATH: String = "res://assets/ui_assets/images/img_menu.png"
const TITLE_SHADER: String = "res://features/ui/shaders/title_gradient.gdshader"
const MUSIC: SoundSet = preload("res://data/audio/music_menu.tres")

## Si es true y el menú es la escena principal, Jugar inicia el flujo con Game.
@export var auto_start_game: bool = true

var _settings_modal: SettingsModal
var _help_modal: HelpModal
var _credits_modal: CreditsModal
var _is_starting: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if get_tree().current_scene == self:
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Sfx.play_loop(MUSIC, self)
	_setup_modals()
	_build_background()
	_build_left_column()
	add_child(_settings_modal)
	add_child(_help_modal)
	add_child(_credits_modal)
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.35)


func _setup_modals() -> void:
	_settings_modal = SettingsModal.new()
	_settings_modal.settings_applied.connect(_on_settings_applied)
	_help_modal = HelpModal.new()
	_credits_modal = CreditsModal.new()


## Devuelve la configuración actual almacenada en el modal.
func get_current_settings() -> Dictionary:
	return _settings_modal.get_settings()


func _build_background() -> void:
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = load(BG_PATH) as Texture2D
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	var scrim: ColorRect = ColorRect.new()
	UiThemeHelper.set_box_rect(scrim, Vector4(0.0, 0.0, 0.54, 1.0), Vector4.ZERO)
	scrim.color = Color(0.03, 0.04, 0.06, 0.56)
	add_child(scrim)


func _build_left_column() -> void:
	var left_area: CenterContainer = CenterContainer.new()
	UiThemeHelper.set_box_rect(left_area, Vector4(0.0, 0.0, 0.5, 1.0), Vector4.ZERO)
	add_child(left_area)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 24)
	left_area.add_child(col)
	_build_title_block(col)
	_build_buttons_block(col)


func _build_title_block(parent: VBoxContainer) -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", -6)
	parent.add_child(box)
	var line1: Label = UiThemeHelper.make_label(
		"THE CAPTURE OF", 34, UiThemeHelper.CREAM_TEXT, UiThemeHelper.FONT_BLACK_OPS
	)
	line1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_apply_shadow(line1, Vector2i(2, 3))
	box.add_child(line1)

	var line2: Label = UiThemeHelper.make_label(
		"CHUCHUS", 84, Color.WHITE, UiThemeHelper.FONT_BLACK_OPS
	)
	line2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line2.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.95))
	line2.add_theme_constant_override("outline_size", 10)
	_apply_shadow(line2, Vector2i(3, 5))
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load(TITLE_SHADER) as Shader
	line2.material = mat
	box.add_child(line2)


func _apply_shadow(lbl: Label, offset: Vector2i) -> void:
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	lbl.add_theme_constant_override("shadow_offset_x", offset.x)
	lbl.add_theme_constant_override("shadow_offset_y", offset.y)


func _build_buttons_block(parent: VBoxContainer) -> void:
	var btn_center: CenterContainer = CenterContainer.new()
	parent.add_child(btn_center)
	var btn_box: VBoxContainer = VBoxContainer.new()
	btn_box.add_theme_constant_override("separation", 10)
	btn_center.add_child(btn_box)
	_add_menu_btn(btn_box, "JUGAR", true, _on_play_pressed)
	_add_menu_btn(btn_box, "AYUDA", false, _help_modal.open_modal)
	_add_menu_btn(btn_box, "CONFIGURACIONES", false, _settings_modal.open_modal)
	_add_menu_btn(btn_box, "CRÉDITOS", false, _credits_modal.open_modal)
	_add_menu_btn(btn_box, "SALIR", false, _on_quit_pressed)


func _add_menu_btn(parent: VBoxContainer, text: String, primary: bool, cb: Callable) -> void:
	var btn: Button = UiThemeHelper.make_tactical_button(text, primary)
	btn.custom_minimum_size = Vector2(280.0, 50.0 if primary else 44.0)
	btn.pressed.connect(cb)
	_attach_hover_anim(btn)
	parent.add_child(btn)


func _attach_hover_anim(btn: Button) -> void:
	btn.pivot_offset = btn.custom_minimum_size * 0.5
	btn.mouse_entered.connect(_tween_btn_scale.bind(btn, Vector2(1.04, 1.04)))
	btn.mouse_exited.connect(_tween_btn_scale.bind(btn, Vector2.ONE))
	btn.focus_entered.connect(_tween_btn_scale.bind(btn, Vector2(1.04, 1.04)))
	btn.focus_exited.connect(_tween_btn_scale.bind(btn, Vector2.ONE))


func _tween_btn_scale(btn: Button, target: Vector2) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(btn, "scale", target, 0.12).set_trans(Tween.TRANS_QUAD)


func _on_play_pressed() -> void:
	if _is_starting:
		return
	play_requested.emit()
	if not auto_start_game or get_tree().current_scene != self:
		return
	_is_starting = true
	Game.start_game()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_settings_applied(settings: Dictionary) -> void:
	settings_changed.emit(settings)
