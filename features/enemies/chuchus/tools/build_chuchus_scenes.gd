@tool
extends EditorScript
## Genera las escenas .tscn de General ChuChus sin editar .tscn a mano.
## Uso en Godot 4.7.2: abrir este script y pulsar Ctrl+Shift+X (Archivo -> Ejecutar).

const TestBuilder: Script = preload("res://features/enemies/chuchus/tools/chuchus_test_builder.gd")
const DIR: String = "res://features/enemies/chuchus/"
const PATH_CHUCHUS: String = DIR + "chuchus.tscn"
const PATH_THROWN: String = DIR + "thrown_object.tscn"
const PATH_TEST: String = DIR + "test/chuchus_test.tscn"
const PATH_STATS: String = "res://data/bosses/chuchus.tres"
const PATH_MODEL: String = "res://assets/models/chuchus.glb"
const PATH_ANIM_LIB: String = "res://assets/animations/libraries/chuchus.tres"
const PATH_HEALTH: String = "res://core/health_component.gd"


func _run() -> void:
	_build_thrown_object_scene()
	_build_chuchus_scene()
	TestBuilder.build(PATH_CHUCHUS, PATH_TEST)
	EditorInterface.get_resource_filesystem().scan()
	print("[Chuchus Builder] Escenas generadas correctamente.")


func _build_thrown_object_scene() -> void:
	var root: Area3D = Area3D.new()
	root.name = "ThrownObject"
	root.collision_layer = 8
	root.collision_mask = 3
	root.set_script(load(DIR + "thrown_object.gd"))
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = 0.25
	col.shape = shape
	root.add_child(col)
	col.owner = root
	var vis: MeshInstance3D = MeshInstance3D.new()
	vis.name = "Visual"
	vis.mesh = SphereMesh.new()
	root.add_child(vis)
	vis.owner = root
	TestBuilder.save_scene(root, PATH_THROWN)


func _build_chuchus_scene() -> void:
	var root: CharacterBody3D = CharacterBody3D.new()
	root.name = "Chuchus"
	root.collision_layer = 4
	root.collision_mask = 3
	root.set_script(load(DIR + "chuchus.gd"))
	root.set("stats", load(PATH_STATS))
	_add_capsule_collision(root, 0.6, 2.4)
	_add_visual(root)
	_add_health_component(root, 1000)
	_add_thrower(root)
	_add_phases(root)
	_add_throw_origin(root)
	TestBuilder.save_scene(root, PATH_CHUCHUS)


func _add_capsule_collision(root: Node, radius: float, height: float) -> void:
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: CapsuleShape3D = CapsuleShape3D.new()
	shape.radius = radius
	shape.height = height
	col.shape = shape
	col.position = Vector3(0.0, height / 2.0, 0.0)
	root.add_child(col)
	col.owner = root


func _add_visual(root: Node) -> void:
	var model: PackedScene = load(PATH_MODEL) as PackedScene
	var vis: Node3D = model.instantiate() as Node3D
	vis.name = "Visual"
	vis.rotation_degrees.y = 180.0
	root.add_child(vis)
	vis.owner = root
	var anim: AnimationPlayer = vis.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim == null:
		anim = AnimationPlayer.new()
		anim.name = "AnimationPlayer"
		vis.add_child(anim)
		anim.owner = root
	var lib: AnimationLibrary = load(PATH_ANIM_LIB) as AnimationLibrary
	if anim.has_animation_library(""):
		anim.remove_animation_library("")
	anim.add_animation_library("", lib)
	anim.autoplay = "idle"


func _add_health_component(root: Node, max_hp: int) -> void:
	var hc: Node = Node.new()
	hc.name = "HealthComponent"
	hc.set_script(load(PATH_HEALTH))
	hc.set("max_health", max_hp)
	hc.set("max_armor", 0)
	root.add_child(hc)
	hc.owner = root


func _add_thrower(root: Node) -> void:
	var thrower: Node = Node.new()
	thrower.name = "ChuchusThrower"
	thrower.set_script(load(DIR + "chuchus_thrower.gd"))
	root.add_child(thrower)
	thrower.owner = root


func _add_phases(root: Node) -> void:
	var phases: Node = Node.new()
	phases.name = "ChuchusPhases"
	phases.set_script(load(DIR + "chuchus_phases.gd"))
	root.add_child(phases)
	phases.owner = root


func _add_throw_origin(root: Node) -> void:
	var origin: Marker3D = Marker3D.new()
	origin.name = "ThrowOrigin"
	origin.position = Vector3(0.5, 1.8, -0.6)
	root.add_child(origin)
	origin.owner = root
