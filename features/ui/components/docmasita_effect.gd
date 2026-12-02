class_name DocmasitaEffect
extends Control
## Efecto de pantalla al activar la Docmasita: la estatua 3D entra girando
## (Stage), un destello azul y un borde (vignette) que parpadea más rápido
## cuando quedan WARNING_TIME segundos de inmunidad.
## Los nodos están en docmasita_effect.tscn; este script solo los anima.

const DEFAULT_DURATION: float = 10.0
const WARNING_TIME: float = 2.5

var _vignette_tween: Tween

@onready var _vignette: ColorRect = %Vignette
@onready var _vignette_mat: ShaderMaterial = _vignette.material as ShaderMaterial
@onready var _flash_rect: ColorRect = %FlashRect
@onready var _stage: DocmasitaStage = %Stage


## Activa la animación 3D de entrada/giro y el borde de inmunidad por `duration` segundos.
func trigger_docmasita(duration: float = DEFAULT_DURATION) -> void:
	var safe_duration: float = maxf(duration, 1.0)
	stop_effect()
	_stage.play_totem(_flash_rect)
	_play_vignette_cycle(safe_duration)


## Detiene de inmediato cualquier animación o efecto activo de la Docmasita.
func stop_effect() -> void:
	if _vignette_tween and _vignette_tween.is_valid():
		_vignette_tween.kill()
	_stage.stop()
	_vignette.visible = false
	_vignette_mat.set_shader_parameter("intensity", 0.0)
	_flash_rect.color.a = 0.0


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
