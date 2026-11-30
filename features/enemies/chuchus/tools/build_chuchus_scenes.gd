@tool
extends EditorScript
## Genera las escenas .tscn de General ChuChus sin editar .tscn a mano.
## Uso en Godot 4.7.2: abrir este script y pulsar Ctrl+Shift+X (Archivo -> Ejecutar).

const DIR: String = "res://features/enemies/chuchus/"
const PATH_CHUCHUS: String = DIR + "chuchus.tscn"
const PATH_TEST: String = DIR + "test/chuchus_test.tscn"
const PATH_STATS: String = "res://data/bosses/chuchus.tres"
const PATH_MODEL: String = "res://assets/models/chuchus.glb"
const PATH_ANIM_LIB: String = "res://assets/animations/libraries/chuchus.tres"
const PATH_HEALTH: String = "res://core/health_component.gd"
const PATH_PLAYER: String = "res://features/player/player.tscn"
const PATH_HUD: String = "res://features/ui/hud/hud.tscn"
const COVER_POSITIONS: Array[Vector3] = [
	Vector3(-6.0, 0.0, 6.0),
	Vector3(6.0, 0.0, 6.0),
	Vector3(-5.0, 0.0, -4.0),
	Vector3(5.0, 0.0, -4.0),
]


func _run() -> void:
	_build_chuchus_scene()
	_build_test_scene()
	EditorInterface.get_resource_filesystem().scan()
	print("[Chuchus Builder] Escenas generadas correctamente.")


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
	_add_throw_origin(root)
	_save_scene(root, PATH_CHUCHUS)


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


func _add_throw_origin(root: Node) -> void:
	var origin: Marker3D = Marker3D.new()
	origin.name = "ThrowOrigin"
	origin.position = Vector3(0.5, 1.8, -0.6)
	root.add_child(origin)
	origin.owner = root


func _build_test_scene() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ChuchusTest"
	root.set_script(load(DIR + "test/chuchus_test.gd"))
	_add_floor(root)
	_add_lighting(root)
	_add_covers(root)
	_add_instance(root, PATH_HUD, "GameHud", Vector3.ZERO)
	_add_instance(root, PATH_PLAYER, "Player", Vector3(0.0, 0.0, 16.0))
	_add_instance(root, PATH_CHUCHUS, "Chuchus", Vector3(0.0, 0.0, -12.0))
	_save_scene(root, PATH_TEST)


func _add_floor(root: Node) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "Floor"
	body.collision_layer = 1
	body.collision_mask = 0
	root.add_child(body)
	body.owner = root
	var size: Vector3 = Vector3(70.0, 1.0, 70.0)
	_add_box_parts(body, root, size, Vector3(0.0, -0.5, 0.0), Color(0.32, 0.48, 0.28))


func _add_covers(root: Node) -> void:
	var size: Vector3 = Vector3(2.0, 1.3, 1.5)
	for i: int in COVER_POSITIONS.size():
		var cover: StaticBody3D = StaticBody3D.new()
		cover.name = "Cover%d" % (i + 1)
		cover.position = COVER_POSITIONS[i]
		cover.collision_layer = 1
		cover.collision_mask = 0
		root.add_child(cover)
		cover.owner = root
		_add_box_parts(cover, root, size, Vector3(0.0, size.y / 2.0, 0.0), Color(0.48, 0.48, 0.48))


func _add_box_parts(
	parent: Node, owner_root: Node, size: Vector3, offset: Vector3, color: Color
) -> void:
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = offset
	parent.add_child(col)
	col.owner = owner_root
	var vis: MeshInstance3D = MeshInstance3D.new()
	vis.name = "Visual"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material = mat
	vis.mesh = mesh
	vis.position = offset
	parent.add_child(vis)
	vis.owner = owner_root


func _add_lighting(root: Node) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-45.0, 30.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	sun.owner = root
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.70, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.6)
	world_env.environment = env
	root.add_child(world_env)
	world_env.owner = root


func _add_instance(root: Node, path: String, node_name: String, pos: Vector3) -> void:
	var packed: PackedScene = (
		ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	)
	var inst: Node = packed.instantiate()
	inst.name = node_name
	if inst is Node3D:
		(inst as Node3D).position = pos
	root.add_child(inst)
	inst.owner = root


func _save_scene(root: Node, target_path: String) -> void:
	var packed: PackedScene = PackedScene.new()
	if packed.pack(root) != OK:
		push_error("[Chuchus Builder] Error empaquetando %s" % target_path)
		root.queue_free()
		return
	if ResourceSaver.save(packed, target_path) != OK:
		push_error("[Chuchus Builder] Error guardando %s" % target_path)
	else:
		print("[Chuchus Builder] Guardada: %s" % target_path)
	root.queue_free()
