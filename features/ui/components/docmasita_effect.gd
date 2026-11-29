class_name DocmasitaEffect
extends Control
## Efecto especial de la Docmasita: animación 3D estilo Tótem y vignette de inmunidad.

signal effect_started(duration: float)
signal effect_finished

const SHADER_PATH: String = "res://features/ui/shaders/docmasita_vignette.gdshader"
const DEFAULT_DURATION: float = 10.0
const WARNING_TIME: float = 2.5

var _vignette: ColorRect
var _vignette_mat: ShaderMaterial
var _flash_rect: ColorRect
var _stage: DocmasitaStage
var _vignette_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_vignette()
	_build_flash_overlay()
	_stage = DocmasitaStage.new()
	add_child(_stage)


## Activa la animación 3D de entrada/giro y el borde de inmunidad por `duration` segundos.
func trigger_docmasita(duration: float = DEFAULT_DURATION) -> void:
	var safe_duration: float = maxf(duration, 1.0)
	stop_effect()
	_stage.play_totem(_flash_rect)
	_play_vignette_cycle(safe_duration)
	effect_started.emit(safe_duration)


## Detiene de inmediato cualquier animación o efecto activo de la Docmasita.
func stop_effect() -> void:
	if _vignette_tween and _vignette_tween.is_valid():
		_vignette_tween.kill()
	_stage.stop()
	_vignette.visible = false
	_vignette_mat.set_shader_parameter("intensity", 0.0)
	_flash_rect.color.a = 0.0


func _build_vignette() -> void:
	_vignette = ColorRect.new()
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.visible = false
	_vignette_mat = ShaderMaterial.new()
	_vignette_mat.shader = load(SHADER_PATH) as Shader
	_vignette_mat.set_shader_parameter("intensity", 0.0)
	_vignette.material = _vignette_mat
	add_child(_vignette)


func _build_flash_overlay() -> void:
	_flash_rect = ColorRect.new()
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(0.55, 0.78, 1.0, 0.0)
	add_child(_flash_rect)


func _play_vignette_cycle(duration: float) -> void:
	_vignette.visible = true
	var calm_time: float = maxf(duration - WARNING_TIME, 0.2)
	var warn_time: float = minf(duration, WARNING_TIME)
	_vignette_mat.set_shader_parameter("pulse_speed", 2.2)
	_vignette_tween = create_tween()
	_vignette_tween.tween_method(_set_vignette_intensity, 0.0, 0.92, 0.25)
	_vignette_tween.tween_interval(calm_time)
	_vignette_tween.tween_callback(_enable_warning_blink)
	_vignette_tween.tween_interval(warn_time)
	_vignette_tween.tween_method(_set_vignette_intensity, 0.92, 0.0, 0.25)
	_vignette_tween.tween_callback(_finish_vignette)


func _set_vignette_intensity(val: float) -> void:
	_vignette_mat.set_shader_parameter("intensity", val)


func _enable_warning_blink() -> void:
	_vignette_mat.set_shader_parameter("pulse_speed", 9.5)


func _finish_vignette() -> void:
	_vignette.visible = false
	effect_finished.emit()
