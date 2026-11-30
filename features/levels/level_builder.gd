extends Node3D

const JSON_PATH: String = "res://data/levels/niveles.json"
const GRASS := Color(0.24, 0.47, 0.17)
const ROCK := Color(0.42, 0.45, 0.42)
const WOOD := Color(0.36, 0.22, 0.12)
const LEAF := Color(0.15, 0.38, 0.12)
const HILL := Color(0.18, 0.34, 0.14)
const BARK := Color(0.28, 0.18, 0.10)
const SKY := Color(0.45, 0.70, 0.95)

@export var level_id: String = "nivel1"

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if has_node("N1_Z1") or has_node("N2_Z1"):
		return
	_rng.seed = hash(level_id)
	_build_environment()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("JSON inválido")
		return
	var nivel: Dictionary = {}
	for n in parsed.get("niveles", []):
		if n.get("id", "") == level_id:
			nivel = n
			break
	if nivel.is_empty():
		push_error("Nivel no encontrado: " + level_id)
		return
	_build_zonas(nivel)
	_build_coberturas(nivel)
	_build_spawns(nivel)
	_build_triggers(nivel)
	_build_jungle(nivel)


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = SKY
	env.ambient_light_energy = 0.6
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)


func _build_zonas(nivel: Dictionary) -> void:
	for z in nivel.get("zonas", []):
		var id: String = z.get("id", "")
		if has_node(id):
			continue
		var tam: Array = z.get("tam", [10.0, 10.0])
		var size := Vector3(float(tam[0]), 0.4, float(tam[1]))
		var pos := Vector3(z["centro"][0], z["centro"][1], z["centro"][2]) - Vector3(0, 0.2, 0)
		_box(_body(id, pos, size), size, Vector3.ZERO, GRASS)
	var lim: Dictionary = nivel.get("limites", {})
	var xs: Array = lim.get("x", [-45.0, 45.0])
	var zs: Array = lim.get("z", [-360.0, 20.0])
	var cx: float = (float(xs[0]) + float(xs[1])) / 2.0
	var cz: float = (float(zs[0]) + float(zs[1])) / 2.0
	var w: float = abs(float(xs[1]) - float(xs[0]))
	var d: float = abs(float(zs[1]) - float(zs[0]))
	_body("WALL_X_0", Vector3(float(xs[0]), 2.0, cz), Vector3(1.0, 4.0, d))
	_body("WALL_X_1", Vector3(float(xs[1]), 2.0, cz), Vector3(1.0, 4.0, d))
	_body("WALL_Z_0", Vector3(cx, 2.0, float(zs[0])), Vector3(w, 4.0, 1.0))
	_body("WALL_Z_1", Vector3(cx, 2.0, float(zs[1])), Vector3(w, 4.0, 1.0))


func _build_coberturas(nivel: Dictionary) -> void:
	for c in nivel.get("coberturas", []):
		var id: String = c.get("id", "")
		if has_node(id):
			continue
		var tam: Array = c.get("tam", [1.0, 1.0, 1.0])
		var size := Vector3(float(tam[0]), float(tam[1]), float(tam[2]))
		var pos := Vector3(c["pos"][0], c["pos"][1], c["pos"][2]) + Vector3(0, size.y / 2.0, 0)
		var body := _body(id, pos, size)
		body.rotation_degrees.y = float(c.get("rot_y", 0))
		_box(body, size, Vector3.ZERO, ROCK if c.get("tipo") == "roca" else WOOD)


func _build_spawns(nivel: Dictionary) -> void:
	var keys := ["enemigos", "refuerzos_fase2", "botiquines", "docmasita_candidatos", "decorado"]
	for key in keys:
		for item in nivel.get(key, []):
			var id: String = item.get("id", "")
			if has_node(id):
				continue
			var marker := Marker3D.new()
			marker.name = id
			marker.position = Vector3(item["pos"][0], item["pos"][1], item["pos"][2])
			add_child(marker)


func _build_triggers(nivel: Dictionary) -> void:
	for t in nivel.get("triggers", []):
		var id: String = t.get("id", "")
		if has_node(id):
			continue
		var tam: Array = t.get("tam", [1.0, 1.0, 1.0])
		var size := Vector3(float(tam[0]), float(tam[1]), float(tam[2]))
		var area := Area3D.new()
		area.name = id
		area.collision_layer = 1 << 5
		area.collision_mask = 1 << 1
		if size.length() > 0.0:
			var shape := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = size
			shape.shape = box
			area.add_child(shape)
		area.position = Vector3(t["pos"][0], t["pos"][1], t["pos"][2]) + Vector3(0, size.y / 2.0, 0)
		add_child(area)


func _build_jungle(nivel: Dictionary) -> void:
	var lim: Dictionary = nivel.get("limites", {})
	var xs: Array = lim.get("x", [-45.0, 45.0])
	var zs: Array = lim.get("z", [-360.0, 20.0])
	var z_min: float = min(float(zs[0]), float(zs[1]))
	var z_max: float = max(float(zs[0]), float(zs[1]))
	var z: float = z_max - 12.0
	while z > z_min + 12.0:
		for side in [-1, 1]:
			var hill := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radial_segments = 8
			hill.mesh = sphere
			var hill_mat := StandardMaterial3D.new()
			hill_mat.albedo_color = HILL
			hill.material_override = hill_mat
			var s: float = _rng.randf_range(7.0, 13.0)
			hill.scale = Vector3(s, s * 0.45, s)
			var x: float = float(xs[0]) + 5.0 if side < 0 else float(xs[1]) - 5.0
			hill.position = Vector3(x, -1.0, z)
			add_child(hill)
		z -= 26.0
	z = z_max - 4.0
	while z > z_min + 4.0:
		for side in [-1, 1]:
			var x: float = float(xs[0]) + 3.0 if side < 0 else float(xs[1]) - 3.0
			x += _rng.randf_range(-1.5, 1.5)
			var tree := Node3D.new()
			tree.position = Vector3(x, 0.0, z + _rng.randf_range(-3.0, 3.0))
			tree.scale = Vector3.ONE * _rng.randf_range(0.8, 1.4)
			_box(tree, Vector3(0.35, 2.0, 0.35), Vector3(0, 1.0, 0), BARK)
			_box(tree, Vector3(2.4, 3.0, 2.4), Vector3(0, 3.2, 0), LEAF)
			add_child(tree)
		z -= _rng.randf_range(9.0, 14.0)
	if nivel.get("id", "") == "nivel1":
		_make_fort(Vector3(-31.0, 0.0, -146.0), 15.0)
		_make_fort(Vector3(31.0, 0.0, -166.0), -20.0)


func _make_fort(pos: Vector3, rot: float) -> void:
	var fort := Node3D.new()
	fort.position = pos
	fort.rotation_degrees.y = rot
	_box(fort, Vector3(6.0, 0.4, 5.0), Vector3(0.0, 2.2, 0.0), WOOD)
	for px in [-2.6, 2.6]:
		for pz in [-2.1, 2.1]:
			_box(fort, Vector3(0.35, 2.2, 0.35), Vector3(px, 1.1, pz), WOOD)
			_box(fort, Vector3(0.3, 1.4, 0.3), Vector3(px, 3.1, pz), WOOD)
	_box(fort, Vector3(6.6, 0.25, 5.6), Vector3(0.0, 3.9, 0.0), WOOD)
	add_child(fort)


func _body(node_name: String, pos: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
	return body


func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mesh.material_override = mat
	mesh.position = pos
	parent.add_child(mesh)
