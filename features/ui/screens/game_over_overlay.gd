class_name GameOverOverlay
extends Control
## Pantalla de Game Over con fondo dedicado y opciones de reinicio o menú.

signal restart_level_requested
signal restart_game_requested
signal menu_requested

const BG_PATH: String = "res://assets/ui_assets/images/img_game_over.jpg"
const BAR_ANCHORS: Vector4 = Vector4(0.0, 0.68, 1.0, 0.96)
const BUTTON_SIZE: Vector2 = Vector2(210.0, 46.0)
const VOICE_SOUND: SoundSet = preload("res://data/audio/voice_game_over.tres")

var _config: ScreenFlowConfig
var _has_bg_image: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_config = ScreenUiHelper.load_config()
	_has_bg_image = ScreenUiHelper.add_screen_background(
		self, BG_PATH, ScreenUiHelper.BG_FALLBACK_DANGER
	)
	_build_actions_panel()


## Muestra la pantalla de Game Over con fade suave.
func open_screen() -> void:
	ScreenUiHelper.fade_in(self, _config.screen_fade_seconds)
	Sfx.play_2d(VOICE_SOUND, self)


## Oculta la pantalla de Game Over.
func close_screen() -> void:
	visible = false


func _build_actions_panel() -> void:
	var bottom_bar: CenterContainer = CenterContainer.new()
	UiThemeHelper.set_box_rect(bottom_bar, BAR_ANCHORS, Vector4.ZERO)
	add_child(bottom_bar)
	var panel: PanelContainer = ScreenUiHelper.make_card_panel(
		ScreenUiHelper.BG_CARD_DANGER, UiThemeHelper.WARNING_RED
	)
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
	btn.custom_minimum_size = BUTTON_SIZE
	btn.pressed.connect(cb)
	parent.add_child(btn)
