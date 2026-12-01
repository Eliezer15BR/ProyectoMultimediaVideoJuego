class_name GameOverOverlay
extends Control
## Pantalla de Game Over con fondo dedicado y opciones de reinicio o menú.

signal restart_level_requested
signal restart_game_requested
signal menu_requested

const BG_PATH: String = "res://assets/ui_assets/images/img_game_over.jpg"
const FADE_DURATION: float = 0.35

var _has_bg_image: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_background()
	_build_actions_panel()


## Muestra la pantalla de Game Over con fade suave.
func open_screen() -> void:
	visible = true
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "modulate:a", 1.0, FADE_DURATION)


## Oculta la pantalla de Game Over.
func close_screen() -> void:
	visible = false


func _build_background() -> void:
	var fallback: ColorRect = ColorRect.new()
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fallback.color = Color(0.05, 0.03, 0.04, 0.96)
	add_child(fallback)
	if not ResourceLoader.exists(BG_PATH):
		return
	var tex: Texture2D = load(BG_PATH) as Texture2D
	if tex == null:
		return
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	_has_bg_image = true


func _build_actions_panel() -> void:
	var bottom_bar: CenterContainer = CenterContainer.new()
	UiThemeHelper.set_box_rect(bottom_bar, Vector4(0.0, 0.68, 1.0, 0.96), Vector4.ZERO)
	add_child(bottom_bar)
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = UiThemeHelper.make_panel_style(
		Color(0.05, 0.05, 0.07, 0.84), UiThemeHelper.WARNING_RED, 6, 2
	)
	panel.add_theme_stylebox_override("panel", style)
	bottom_bar.add_child(panel)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	if not _has_bg_image:
		var title: Label = UiThemeHelper.make_label(
			"HAS MUERTO", 38, UiThemeHelper.WARNING_RED, UiThemeHelper.FONT_BLACK_OPS
		)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(title)
	var note: Label = UiThemeHelper.make_label(
		"La operación ha fallado. Elige cómo continuar.", 15, UiThemeHelper.CREAM_TEXT
	)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(note)
	_build_buttons_row(col)


func _build_buttons_row(parent: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	_add_btn(row, "REINICIAR NIVEL", true, restart_level_requested.emit)
	_add_btn(row, "REINICIAR JUEGO", false, restart_game_requested.emit)
	_add_btn(row, "MENÚ PRINCIPAL", false, menu_requested.emit)


func _add_btn(parent: HBoxContainer, text: String, primary: bool, cb: Callable) -> void:
	var btn: Button = UiThemeHelper.make_tactical_button(text, primary)
	btn.custom_minimum_size = Vector2(210.0, 46.0)
	btn.pressed.connect(cb)
	parent.add_child(btn)
