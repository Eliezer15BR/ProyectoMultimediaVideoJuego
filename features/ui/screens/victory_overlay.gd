class_name VictoryOverlay
extends Control
## Pantalla de Victoria al completar el Nivel 2 y derrotar al General ChuChus.

signal play_again_requested
signal menu_requested

const BG_PATH: String = "res://assets/ui_assets/images/img_victory.jpg"
const PANEL_ANCHORS: Vector4 = Vector4(0.04, 0.68, 0.56, 0.95)
const PRIMARY_BTN_SIZE: Vector2 = Vector2(180.0, 44.0)
const SECONDARY_BTN_SIZE: Vector2 = Vector2(135.0, 44.0)
const VOICE_SOUND: SoundSet = preload("res://data/audio/voice_you_win.tres")
const MUSIC: SoundSet = preload("res://data/audio/music_victory.tres")

var _config: ScreenFlowConfig
var _has_bg_image: bool = false
var _credits_modal: CreditsModal
var _music_player: AudioStreamPlayer = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_config = ScreenUiHelper.load_config()
	_credits_modal = CreditsModal.new()
	_has_bg_image = ScreenUiHelper.add_screen_background(
		self, BG_PATH, ScreenUiHelper.BG_FALLBACK_VICTORY
	)
	_build_victory_panel()
	add_child(_credits_modal)


## Muestra la pantalla de Victoria con fade suave.
func open_screen() -> void:
	_credits_modal.visible = false
	ScreenUiHelper.fade_in(self, _config.screen_fade_seconds)
	Sfx.play_2d(VOICE_SOUND, self)
	if _music_player == null:
		_music_player = Sfx.play_loop(MUSIC, self)


## Oculta la pantalla de Victoria y el modal de créditos si estaba abierto.
func close_screen() -> void:
	_credits_modal.visible = false
	visible = false
	if _music_player != null:
		_music_player.queue_free()
		_music_player = null


func _build_victory_panel() -> void:
	var panel: PanelContainer = ScreenUiHelper.make_card_panel(
		ScreenUiHelper.BG_CARD_DARK, UiThemeHelper.AMBER_TOP
	)
	UiThemeHelper.set_box_rect(panel, PANEL_ANCHORS, Vector4.ZERO)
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
	btn.custom_minimum_size = PRIMARY_BTN_SIZE if primary else SECONDARY_BTN_SIZE
	btn.pressed.connect(cb)
	parent.add_child(btn)
