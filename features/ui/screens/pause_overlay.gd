class_name PauseOverlay
extends Control
## Menú de pausa durante la partida: reanudar, ajustes, reiniciar o ir al menú.

signal resume_requested
signal restart_level_requested
signal menu_requested

const PANEL_MIN_SIZE: Vector2 = Vector2(360.0, 330.0)
const BUTTON_SIZE: Vector2 = Vector2(280.0, 46.0)

var _config: ScreenFlowConfig
var _settings_modal: SettingsModal


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_config = ScreenUiHelper.load_config()
	_settings_modal = SettingsModal.new()
	var panel: PanelContainer = ScreenUiHelper.build_centered_modal(self, PANEL_MIN_SIZE)
	_populate_panel(panel)
	add_child(_settings_modal)


## Muestra el menú de pausa con un fade rápido.
func open_screen() -> void:
	_settings_modal.visible = false
	ScreenUiHelper.fade_in(self, _config.modal_fade_seconds)


## Oculta el menú de pausa y el modal de ajustes si estaba abierto.
func close_screen() -> void:
	_settings_modal.visible = false
	visible = false


## Indica si el modal de configuraciones está visible encima de la pausa.
func is_settings_open() -> bool:
	return _settings_modal.visible


## Cierra el modal de configuraciones sin salir de la pausa.
func close_settings() -> void:
	_settings_modal.close_modal()


func _populate_panel(panel: PanelContainer) -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	var title: Label = UiThemeHelper.make_label(
		"PAUSA", 30, UiThemeHelper.AMBER_TOP, UiThemeHelper.FONT_BLACK_OPS
	)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	_add_btn(vbox, "REANUDAR", true, resume_requested.emit)
	_add_btn(vbox, "CONFIGURACIONES", false, _settings_modal.open_modal)
	_add_btn(vbox, "REINICIAR NIVEL", false, restart_level_requested.emit)
	_add_btn(vbox, "MENÚ PRINCIPAL", false, menu_requested.emit)


func _add_btn(parent: VBoxContainer, text: String, primary: bool, cb: Callable) -> void:
	var btn: Button = UiThemeHelper.make_tactical_button(text, primary)
	btn.custom_minimum_size = BUTTON_SIZE
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(cb)
	parent.add_child(btn)
