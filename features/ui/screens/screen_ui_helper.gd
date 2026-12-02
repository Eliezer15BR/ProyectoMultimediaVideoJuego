class_name ScreenUiHelper
extends RefCounted
## Utilidades compartidas por las pantallas de flujo (modales, pausa, Game Over,
## victoria y carga): leer su configuración y aparecer con un fade.

const CONFIG_PATH: String = "res://data/ui/screens_flow.tres"


## Carga la configuración editable desde data/ui/screens_flow.tres.
static func load_config() -> ScreenFlowConfig:
	var cfg: ScreenFlowConfig = load(CONFIG_PATH) as ScreenFlowConfig
	return cfg if cfg != null else ScreenFlowConfig.new()


## Muestra un control con un fade de opacidad (funciona aunque el juego esté en pausa).
static func fade_in(ctrl: Control, duration: float) -> void:
	ctrl.visible = true
	ctrl.modulate.a = 0.0
	var tw: Tween = ctrl.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(ctrl, "modulate:a", 1.0, duration)
