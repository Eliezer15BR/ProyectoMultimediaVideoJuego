class_name DocmasitaStage
extends SubViewportContainer
## Escenario 3D transparente para animar doctormasita.glb estilo Tótem de la Inmortalidad.

const MODEL_PATH: String = "res://assets/models/doctormasita.glb"

var _viewport: SubViewport
var _cam: Camera3D
var _pivot: Node3D
var _spin_node: Node3D
var _flash_light: OmniLight3D
var _tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_viewport()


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


func _build_viewport() -> void:
	_viewport = SubViewport.new()
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	_cam = Camera3D.new()
	_cam.position = Vector3(0.0, 0.0, 2.4)
	_cam.fov = 45.0
	_viewport.add_child(_cam)
	_cam.make_current()
	_add_lights()
	_pivot = Node3D.new()
	_viewport.add_child(_pivot)
	_spin_node = Node3D.new()
	_pivot.add_child(_spin_node)
	_load_model()


func _add_lights() -> void:
	var env: Environment = Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.92, 0.94, 1.0)
	env.ambient_light_energy = 0.55
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.environment = env
	_viewport.add_child(world_env)
	var key_light: DirectionalLight3D = DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-18.0, 20.0, 0.0)
	key_light.light_energy = 1.1
	_viewport.add_child(key_light)
	_flash_light = OmniLight3D.new()
	_flash_light.position = Vector3(0.0, 0.3, 2.0)
	_flash_light.light_color = Color(0.70, 0.88, 1.0)
	_viewport.add_child(_flash_light)


func _load_model() -> void:
	var packed: PackedScene = load(MODEL_PATH) as PackedScene
	if packed == null:
		return
	var instance: Node3D = packed.instantiate() as Node3D
	_spin_node.add_child(instance)
	var bounds: AABB = _compute_bounds(instance)
	var max_dim: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var ref_dim: float = bounds.size.y if bounds.size.y > 0.0001 else max_dim
	if ref_dim <= 0.0001:
		return
	var scale_f: float = 1.0 / ref_dim
	instance.scale = Vector3.ONE * scale_f
	instance.position = -bounds.get_center() * scale_f


func _compute_bounds(root: Node3D) -> AABB:
	var total: AABB = AABB()
	var has_mesh: bool = false
	for child: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = child as MeshInstance3D
		if mi.mesh != null:
			var box: AABB = _relative_xform(mi, root) * mi.mesh.get_aabb()
			total = box if not has_mesh else total.merge(box)
			has_mesh = true
	return total


func _relative_xform(node: Node3D, root: Node3D) -> Transform3D:
	var xform: Transform3D = Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			xform = (cur as Node3D).transform * xform
		cur = cur.get_parent()
	return xform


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
