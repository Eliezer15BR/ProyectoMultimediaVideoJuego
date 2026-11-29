extends Node3D
## PRUEBA TEMPORAL (rama eliseo/optimize-models): revisa los personajes de
## assets/models/. Los pone en fila junto a una cápsula de 1,8 m, con su
## nombre, el alto esperado y el alto medido. El jugador camina entre ellos.
## E (interact) agrega 15 copias para medir rendimiento, Q (switch_weapon)
## las quita. R (reload) pasa a la siguiente animación del contrato en todos.
## Esc suelta el mouse.

const SPACING: float = 3.0
const COPIES: int = 15
const LIBRARIES: String = "res://assets/animations/libraries/%s.tres"
const ANIMS: Array[String] = [
	"idle", "walk", "run", "shoot", "melee", "hit", "die", "throw", "phase_change"
]

## Ruta del modelo -> alto esperado según docs/assets_contrato.md.
const MODELS: Dictionary = {
	"res://assets/models/eliseo.glb": 1.8,
	"res://assets/models/leojobs.glb": 2.2,
	"res://assets/models/chuchus.glb": 2.4,
	"res://assets/models/monkey.glb": 1.0,
	"res://assets/models/doctormasita.glb": 1.0,
}

var _copies: Array[Node3D] = []
var _label: Label
var _anim_index: int = 0


func _ready() -> void:
	_build_world()
	var x: float = -SPACING * MODELS.size() / 2.0
	_add_reference_capsule(Vector3(x - SPACING, 0, 0))
	for path in MODELS:
		var model: Node3D = _spawn(path, Vector3(x, 0, 0))
		_add_name_label(model, path, MODELS[path])
		x += SPACING


func _process(_delta: float) -> void:
	_label.text = (
		"Animación: %s   FPS: %d   Triángulos en pantalla: %d   Draw calls: %d   Copias extra: %d"
		% [
			ANIMS[_anim_index],
			Engine.get_frames_per_second(),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			_copies.size(),
		]
	)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_add_copies()
	elif event.is_action_pressed("switch_weapon"):
		for copy in _copies:
			copy.queue_free()
		_copies.clear()
	elif event.is_action_pressed("reload"):
		_anim_index = (_anim_index + 1) % ANIMS.size()
		for player in find_children("*", "AnimationPlayer", true, false):
			_play_current(player)
	elif event.is_action_pressed("pause"):
		var captured: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if captured else Input.MOUSE_MODE_CAPTURED


func _spawn(path: String, pos: Vector3) -> Node3D:
	var model: Node3D = load(path).instantiate()
	model.position = pos
	add_child(model)
	_add_animations(model, path.get_file().get_basename())
	return model


func _add_copies() -> void:
	var paths: Array = MODELS.keys()
	for i in COPIES:
		var pos: Vector3 = Vector3((i % 5 - 2) * SPACING, 0, -6.0 - (i / 5) * SPACING)
		_copies.append(_spawn(paths[i % 4], pos))


## Agrega un AnimationPlayer con la librería del personaje (si tiene).
func _add_animations(model: Node3D, character: String) -> void:
	var path: String = LIBRARIES % character
	if not ResourceLoader.exists(path):
		return
	var anim_player: AnimationPlayer = AnimationPlayer.new()
	model.add_child(anim_player)
	anim_player.add_animation_library("", load(path))
	_play_current(anim_player)


## Si al personaje le falta la animación elegida, se queda en idle.
func _play_current(anim_player: AnimationPlayer) -> void:
	var anim_name: String = ANIMS[_anim_index]
	anim_player.play(anim_name if anim_player.has_animation(anim_name) else "idle")


## Alto medido: con esqueleto, de los huesos más bajos a los más altos;
## sin esqueleto (estatua), con la caja de los meshes.
func _measure(model: Node3D) -> Vector2:
	var skeletons: Array[Node] = model.find_children("*", "Skeleton3D", true, false)
	var low: float = INF
	var high: float = -INF
	if not skeletons.is_empty():
		var sk: Skeleton3D = skeletons[0]
		for bone in sk.get_bone_count():
			var y: float = (sk.global_transform * sk.get_bone_global_pose(bone)).origin.y
			low = minf(low, y)
			high = maxf(high, y)
		return Vector2(low, high)
	for node in model.find_children("*", "VisualInstance3D", true, false):
		var vi: VisualInstance3D = node
		var box: AABB = vi.global_transform * vi.get_aabb()
		low = minf(low, box.position.y)
		high = maxf(high, box.end.y)
	return Vector2(low, high)


func _add_name_label(model: Node3D, path: String, expected: float) -> void:
	var range_y: Vector2 = _measure(model)
	var text: String = (
		"%s\nesperado %.1f m\nmedido %.2f m (pies en y=%.2f)"
		% [path.get_file().get_basename(), expected, range_y.y - range_y.x, range_y.x]
	)
	print(text.replace("\n", " | "))
	var label: Label3D = Label3D.new()
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 48
	label.outline_size = 8
	label.position = model.position + Vector3(0, expected + 0.6, 0)
	add_child(label)


func _add_reference_capsule(pos: Vector3) -> void:
	var mesh: MeshInstance3D = MeshInstance3D.new()
	mesh.mesh = CapsuleMesh.new()
	(mesh.mesh as CapsuleMesh).height = 1.8
	(mesh.mesh as CapsuleMesh).radius = 0.3
	mesh.position = pos + Vector3(0, 0.9, 0)
	add_child(mesh)
	var label: Label3D = Label3D.new()
	label.text = "referencia\n1,8 m"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 48
	label.outline_size = 8
	label.position = pos + Vector3(0, 2.4, 0)
	add_child(label)


func _build_world() -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env: WorldEnvironment = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.7, 0.85)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	add_child(env)
	var ground: StaticBody3D = StaticBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(60, 1, 60)
	shape.position.y = -0.5
	ground.add_child(shape)
	var plane: MeshInstance3D = MeshInstance3D.new()
	plane.mesh = PlaneMesh.new()
	(plane.mesh as PlaneMesh).size = Vector2(60, 60)
	ground.add_child(plane)
	add_child(ground)
	var player: Node3D = load("res://features/player/player.tscn").instantiate()
	player.position = Vector3(0, 0, 6)
	add_child(player)
	var layer: CanvasLayer = CanvasLayer.new()
	_label = Label.new()
	_label.position = Vector2(16, 16)
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	layer.add_child(_label)
	add_child(layer)
