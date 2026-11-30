@tool
class_name ChuchusTestBuilder
extends RefCounted
## Auxiliar de build_chuchus_scenes.gd para construir la escena de prueba y guardar .tscn.

const PATH_TEST_SCRIPT: String = "res://features/enemies/chuchus/test/chuchus_test.gd"
const PATH_PLAYER: String = "res://features/player/player.tscn"
const PATH_HUD: String = "res://features/ui/hud/hud.tscn"
const PATH_DROPS: String = "res://features/pickups/drop_spawner.tscn"
const COVER_POSITIONS: Array[Vector3] = [
	Vector3(-6.0, 0.0, 6.0),
	Vector3(6.0, 0.0, 6.0),
	Vector3(-5.0, 0.0, -4.0),
	Vector3(5.0, 0.0, -4.0),
]
const RESERVE_MARKERS: Array[Dictionary] = [
	{"id": "N2_PLANTA_1", "pos": Vector3(-18.0, 0.0, -31.0)},
	{"id": "N2_PLANTA_2", "pos": Vector3(18.0, 0.0, -31.0)},
]
const REINFORCEMENT_MARKERS: Array[Dictionary] = [
	{"id": "N2_R01", "tipo": "guardia", "pos": Vector3(-28.0, 0.0, -26.0)},
	{"id": "N2_R02", "tipo": "guardia", "pos": Vector3(28.0, 0.0, -26.0)},
	{"id": "N2_R03", "tipo": "guardia", "pos": Vector3(-30.0, 0.0, -4.0)},
	{"id": "N2_R04", "tipo": "guardia", "pos": Vector3(30.0, 0.0, -4.0)},
	{"id": "N2_R05", "tipo": "mono", "pos": Vector3(-30.0, 0.0, -18.0)},
	{"id": "N2_R06", "tipo": "mono", "pos": Vector3(30.0, 0.0, -18.0)},
	{"id": "N2_R07", "tipo": "mono", "pos": Vector3(-12.0, 0.0, -30.0)},
	{"id": "N2_R08", "tipo": "mono", "pos": Vector3(12.0, 0.0, -30.0)},
]


## Construye chuchus_test.tscn con arena, reservas, marcadores de refuerzo, jugador, HUD y ChuChus.
static func build(chuchus_path: String, target_path: String) -> void:
	var root: Node3D = Node3D.new()
	root.name = "ChuchusTest"
	root.set_script(load(PATH_TEST_SCRIPT))
	_add_floor(root)
	_add_lighting(root)
	_add_covers(root)
	_add_phase2_markers(root)
	_add_instance(root, PATH_DROPS, "DropSpawner", Vector3.ZERO)
	_add_instance(root, PATH_HUD, "GameHud", Vector3.ZERO)
	_add_instance(root, PATH_PLAYER, "Player", Vector3(0.0, 0.0, 16.0))
	_add_instance(root, chuchus_path, "Chuchus", Vector3(0.0, 0.0, -12.0))
	save_scene(root, target_path)


static func save_scene(root: Node, target_path: String) -> void:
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


static func _add_floor(root: Node) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "Floor"
	body.collision_layer = 1
	body.collision_mask = 0
	root.add_child(body)
	body.owner = root
	var size: Vector3 = Vector3(70.0, 1.0, 70.0)
	_add_box_parts(body, root, size, Vector3(0.0, -0.5, 0.0), Color(0.32, 0.48, 0.28))


static func _add_covers(root: Node) -> void:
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


static func _add_phase2_markers(root: Node) -> void:
	for entry: Dictionary in RESERVE_MARKERS:
		var m: Marker3D = _make_marker(root, entry["id"], entry["pos"], "cajas_planta")
		var vis: MeshInstance3D = MeshInstance3D.new()
		vis.name = "ReserveVisual"
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = Vector3(4.0, 1.6, 2.4)
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = Color(0.22, 0.55, 0.22)
		mesh.material = mat
		vis.mesh = mesh
		vis.position = Vector3(0.0, 0.8, -1.6)
		m.add_child(vis)
		vis.owner = root
	for entry: Dictionary in REINFORCEMENT_MARKERS:
		_make_marker(root, entry["id"], entry["pos"], entry["tipo"])


static func _make_marker(root: Node, id: String, pos: Vector3, tipo: String) -> Marker3D:
	var marker: Marker3D = Marker3D.new()
	marker.name = id
	marker.position = pos
	marker.set_meta("tipo", tipo)
	root.add_child(marker)
	marker.owner = root
	return marker


static func _add_box_parts(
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


static func _add_lighting(root: Node) -> void:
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


static func _add_instance(root: Node, path: String, node_name: String, pos: Vector3) -> void:
	var packed: PackedScene = (
		ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	)
	var inst: Node = packed.instantiate()
	inst.name = node_name
	if inst is Node3D:
		(inst as Node3D).position = pos
	root.add_child(inst)
	inst.owner = root
