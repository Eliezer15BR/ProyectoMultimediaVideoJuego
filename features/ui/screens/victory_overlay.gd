class_name VictoryOverlay
extends Control
## Pantalla de Victoria al completar el Nivel 2 y derrotar al General ChuChus.

signal play_again_requested
signal menu_requested

const BG_PATH: String = "res://assets/ui_assets/images/img_victory.jpg"
const FADE_DURATION: float = 0.4

var _has_bg_image: bool = false
var _credits_modal: CreditsModal


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_credits_modal = CreditsModal.new()
	_build_background()
	_build_victory_panel()
	add_child(_credits_modal)


## Muestra la pantalla de Victoria con fade suave.
func open_screen() -> void:
	_credits_modal.visible = false
	visible = true
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "modulate:a", 1.0, FADE_DURATION)


## Oculta la pantalla de Victoria y el modal de créditos si estaba abierto.
func close_screen() -> void:
	_credits_modal.visible = false
	visible = false


func _build_background() -> void:
	var fallback: ColorRect = ColorRect.new()
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fallback.color = Color(0.08, 0.07, 0.04, 0.96)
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


func _build_victory_panel() -> void:
	var panel: PanelContainer = PanelContainer.new()
	UiThemeHelper.set_box_rect(panel, Vector4(0.04, 0.68, 0.56, 0.95), Vector4.ZERO)
	var style: StyleBoxFlat = UiThemeHelper.make_panel_style(
		Color(0.06, 0.07, 0.10, 0.88), UiThemeHelper.AMBER_TOP, 6, 2
	)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	if not _has_bg_image:
		var title: Label = UiThemeHelper.make_label(
			"MISIÓN CUMPLIDA", 34, UiThemeHelper.AMBER_TOP, UiThemeHelper.FONT_BLACK_OPS
		)
		col.add_child(title)
	var note: Label = UiThemeHelper.make_label(
		"Has derrotado al General ChuChus y completado la captura.", 15, UiThemeHelper.CREAM_TEXT
	)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(note)
	_build_buttons_row(col)


func _build_buttons_row(parent: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	_add_btn(row, "JUGAR DE NUEVO", true, play_again_requested.emit)
	_add_btn(row, "CRÉDITOS", false, _credits_modal.open_modal)
	_add_btn(row, "MENÚ", false, menu_requested.emit)


func _add_btn(parent: HBoxContainer, text: String, primary: bool, cb: Callable) -> void:
	var btn: Button = UiThemeHelper.make_tactical_button(text, primary)
	btn.custom_minimum_size = Vector2(180.0 if primary else 135.0, 44.0)
	btn.pressed.connect(cb)
	parent.add_child(btn)
