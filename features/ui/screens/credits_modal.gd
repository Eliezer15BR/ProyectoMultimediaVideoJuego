class_name CreditsModal
extends Control
## Ventana de créditos del equipo. Todo el contenido (nombres y tareas) está
## en credits_modal.tscn (se edita en el editor); este script solo la abre y la cierra.

signal closed

var _config: ScreenFlowConfig = ScreenUiHelper.load_config()


func _ready() -> void:
	%BtnCerrar.pressed.connect(close_modal)


## Muestra los créditos con una transición suave.
func open_modal() -> void:
	ScreenUiHelper.fade_in(self, _config.modal_fade_seconds)


## Oculta el modal y emite closed.
func close_modal() -> void:
	visible = false
	closed.emit()
