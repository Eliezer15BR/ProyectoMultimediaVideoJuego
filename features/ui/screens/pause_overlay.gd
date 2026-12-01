class_name PauseOverlay
extends Control
## Menú de pausa: reanudar, configuraciones, reiniciar nivel o volver al menú.
## Los nodos están en pause_overlay.tscn; este script solo conecta los botones.
## FlowOverlay decide qué hacer con cada señal.

signal resume_requested
signal restart_level_requested
signal menu_requested

var _config: ScreenFlowConfig = ScreenUiHelper.load_config()

@onready var _settings_modal: SettingsModal = %SettingsModal


func _ready() -> void:
	%BtnReanudar.pressed.connect(resume_requested.emit)
	%BtnConfiguraciones.pressed.connect(_settings_modal.open_modal)
	%BtnReiniciarNivel.pressed.connect(restart_level_requested.emit)
	%BtnMenuPrincipal.pressed.connect(menu_requested.emit)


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
