class_name DocmasitaStage
extends SubViewportContainer
## Escenario 3D transparente donde la Docmasita aparece, gira y sale de la
## pantalla (estilo Tótem de la Inmortalidad). Los nodos (SubViewport, cámara,
## luces y el modelo) están en docmasita_effect.tscn (Stage); este script solo anima.

var _tween: Tween

@onready var _viewport: SubViewport = %Viewport
@onready var _cam: Camera3D = %Cam
@onready var _pivot: Node3D = %Pivot
@onready var _spin_node: Node3D = %SpinNode
@onready var _flash_light: OmniLight3D = %FlashLight


## Sube suave al centro (0.55s), tambalea + gira (1.0s) y sale a la izquierda con wobble.
func play_totem(flash_rect: ColorRect) -> void:
	stop()
	var vp_sz: Vector2 = get_viewport_rect().size
	_viewport.size = Vector2i(maxi(int(vp_sz.x), 640), maxi(int(vp_sz.y), 360))
	_cam.make_current()
	visible = true
	modulate.a = 1.0
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_pivot.position = Vector3(0.0, -1.85, 0.0)
	_pivot.rotation = Vector3.ZERO
	_pivot.scale = Vector3.ONE * 0.30
	_spin_node.rotation = Vector3(0.0, deg_to_rad(-10.0), 0.0)
	_flash_light.light_energy = 0.0
	_tween = create_tween()
	_queue_enter_step(flash_rect)
	_queue_hold_step(flash_rect)
	_queue_spin_exit_step()
	_tween.tween_callback(stop)


func stop() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	visible = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _apply_wobble(t: float) -> void:
	var enter_amp: float = lerpf(0.15, 1.0, smoothstep(0.0, 0.55, t))
	var exit_amp: float = 1.0 - clampf((t - 1.55) / 0.60, 0.0, 1.0)
	_pivot.rotation.z = sin(t * 9.5) * deg_to_rad(7.5) * enter_amp * exit_amp


func _queue_enter_step(flash_rect: ColorRect) -> void:
	_tw(_pivot, "position", Vector3.ZERO, 0.55, Tween.TRANS_CUBIC, Tween.EASE_OUT, false)
	_tw(_pivot, "scale", Vector3.ONE, 0.55, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	_tw(_spin_node, "rotation:y", deg_to_rad(10.0), 0.55, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	_tween.parallel().tween_method(_apply_wobble, 0.0, 0.55, 0.55)
	_tween.parallel().tween_property(_flash_light, "light_energy", 1.1, 0.25)
	_tween.parallel().tween_property(flash_rect, "color:a", 0.15, 0.22)


func _queue_hold_step(flash_rect: ColorRect) -> void:
	_tw(
		_spin_node,
		"rotation:y",
		deg_to_rad(40.0),
		1.0,
		Tween.TRANS_LINEAR,
		Tween.EASE_IN_OUT,
		false
	)
	_tw(_pivot, "scale", Vector3.ONE * 0.86, 1.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	_tween.parallel().tween_method(_apply_wobble, 0.55, 1.55, 1.00)
	_tween.parallel().tween_property(_flash_light, "light_energy", 0.25, 0.60)
	_tween.parallel().tween_property(flash_rect, "color:a", 0.0, 0.40)


func _queue_spin_exit_step() -> void:
	_tw(_pivot, "position", Vector3(-2.4, 0.0, 0.0), 0.80, Tween.TRANS_QUAD, Tween.EASE_IN, false)
	_tw(_spin_node, "rotation:y", deg_to_rad(310.0), 0.80, Tween.TRANS_QUAD, Tween.EASE_IN)
	_tween.parallel().tween_method(_apply_wobble, 1.55, 2.15, 0.60)
	_tw(_pivot, "scale", Vector3.ONE * 0.20, 0.80, Tween.TRANS_QUAD, Tween.EASE_IN)
	_tween.parallel().tween_property(self, "modulate:a", 0.0, 0.45).set_delay(0.35)


func _tw(
	tgt: Node,
	prop: String,
	val: Variant,
	dur: float,
	tr: Tween.TransitionType,
	es: Tween.EaseType,
	par: bool = true
) -> void:
	var base: Tween = _tween.parallel() if par else _tween
	base.tween_property(tgt, prop, val, dur).set_trans(tr).set_ease(es)
