class_name HelpModal
extends Control
## Ventana de ayuda: controles (docs/controles.md) y objetivos de los 2 niveles.
## Todo el contenido está en help_modal.tscn (se edita en el editor);
## este script solo la abre y la cierra.

signal closed

var _config: ScreenFlowConfig = ScreenUiHelper.load_config()


func _ready() -> void:
	%BtnCerrar.pressed.connect(close_modal)


## Abre el modal con un fade suave.
func open_modal() -> void:
	ScreenUiHelper.fade_in(self, _config.modal_fade_seconds)


## Oculta el modal y avisa al contenedor.
func close_modal() -> void:
	visible = false
	closed.emit()
