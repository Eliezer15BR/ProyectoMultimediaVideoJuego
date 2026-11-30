@tool
class_name Nivel2Decor
extends RefCounted
## Decorado base del Nivel 2 (solo visual): atardecer cálido, texturas de suelo
## y coberturas, terreno exterior, sendero, helipuerto y perímetro de la hacienda.

const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/"
const TEX_PATH: String = NATURE + "Textures/PathRocks_Diffuse.png"
const TEX_ROCK: String = NATURE + "Textures/Rocks_Diffuse.png"
const TEX_WOOD: String = NATURE + "Textures/Bark_NormalTree.png"
const PERIMETER_EDGE: float = 35.6
## [nombre, inicio, eje, largo] de los 5 tramos de cerca perimetral.
const FENCE_SPECS: Array = [
	["North", Vector3(-35.0, 0.0, -35.6), Vector3.RIGHT, 70.0],
	["West", Vector3(-35.6, 0.0, -35.0), Vector3.BACK, 70.0],
	["East", Vector3(35.6, 0.0, -35.0), Vector3.BACK, 70.0],
	["SouthLeft", Vector3(-35.0, 0.0, 35.6), Vector3.RIGHT, 29.0],
	["SouthRight", Vector3(6.0, 0.0, 35.6), Vector3.RIGHT, 29.0],
]


static func material(
	color: Color, tex_path: String = "", uv_scale: float = 0.35
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	if tex_path != "" and ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	return mat


## Iluminación de atardecer cálido en el Chapare con cielo procedural y niebla suave.
static func add_environment(root: Node3D) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-24.0, 38.0, 0.0)
	sun.light_color = Color(1.0, 0.78, 0.52)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	sun.directional_shadow_pancake_size = 65.0
	sun.directional_shadow_blend_splits = true
	root.add_child(sun)
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.32, 0.58)
	sky_mat.sky_horizon_color = Color(0.95, 0.56, 0.32)
	sky_mat.ground_bottom_color = Color(0.16, 0.14, 0.12)
	sky_mat.ground_horizon_color = Color(0.72, 0.44, 0.28)
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.88, 0.56, 0.36)
	env.fog_density = 0.0055
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	root.add_child(world_env)


## Texturiza el suelo y las 12 coberturas, y oculta el plano liso de la zona.
static func skin_level(root: Node3D, level: Dictionary) -> void:
	var ground: MeshInstance3D = root.get_node("Ground/Visual")
	ground.material_override = material(Color(0.32, 0.42, 0.22), TEX_ROCK, 0.18)
	for zone: Dictionary in level.get("zonas", []):
		root.get_node(String(zone["id"]) + "/Visual").visible = false
	for cover: Dictionary in level.get("coberturas", []):
		var kind: String = cover.get("tipo", "caja")
		var mat: StandardMaterial3D = _cover_material(kind)
		root.get_node(String(cover["id"]) + "/Visual").material_override = mat


## Devuelve todos los Marker3D de root cuyo metadato "tipo" coincida con tipo.
static func find_markers(root: Node3D, tipo: String) -> Array[Marker3D]:
	var found: Array[Marker3D] = []
	for child: Node in root.get_children():
		var marker: Marker3D = child as Marker3D
		if marker != null and str(marker.get_meta("tipo", "")) == tipo:
			found.append(marker)
	return found


## Agrega suelo exterior (evita ver el vacío), sendero de tierra y helipuerto.
static func add_ground_details(root: Node3D) -> void:
	var details: Node3D = _group(root, "GroundDetails")
	var outer: StandardMaterial3D = material(Color(0.20, 0.30, 0.16), TEX_ROCK, 0.10)
	var dirt: StandardMaterial3D = material(Color(0.56, 0.40, 0.26), TEX_PATH, 0.30)
	var pad: StandardMaterial3D = material(Color(0.32, 0.32, 0.34), TEX_ROCK, 0.40)
	var mark: StandardMaterial3D = material(Color(0.92, 0.72, 0.18))
	_box(details, "OuterGround", Vector3(0.0, -0.11, 0.0), Vector3(360.0, 0.1, 360.0), outer)
	_box(details, "EntrancePath", Vector3(0.0, 0.01, 14.0), Vector3(8.5, 0.03, 40.0), dirt)
	_cylinder(details, "CenterPlaza", Vector3(0.0, 0.012, -2.0), 11.5, 0.03, dirt)
	for heli: Marker3D in find_markers(root, "helicoptero"):
		var pos: Vector3 = heli.position + Vector3(0.0, 0.02, 0.0)
		_cylinder(details, "Helipad", pos, 5.8, 0.04, pad)
		_box(details, "HeliH_L", pos + Vector3(-1.5, 0.03, 0.0), Vector3(0.45, 0.02, 3.6), mark)
		_box(details, "HeliH_R", pos + Vector3(1.5, 0.03, 0.0), Vector3(0.45, 0.02, 3.6), mark)
		_box(details, "HeliH_Mid", pos + Vector3(0.0, 0.03, 0.0), Vector3(3.0, 0.02, 0.45), mark)


## Cerca baja de hacienda en los 4 bordes y portón sur detrás de PlayerStart.
static func add_perimeter(root: Node3D) -> void:
	var perim: Node3D = _group(root, "HaciendaPerimeter")
	var stone: StandardMaterial3D = material(Color(0.60, 0.56, 0.50), TEX_ROCK)
	var wood: StandardMaterial3D = material(Color(0.46, 0.28, 0.15), TEX_WOOD)
	for spec: Array in FENCE_SPECS:
		_add_fence_line(perim, spec[0], spec[1], spec[2], spec[3], stone, wood)
	var z: float = PERIMETER_EDGE + 0.3
	_box(perim, "GatePillarL", Vector3(-6.0, 3.0, z), Vector3(1.8, 6.0, 1.8), stone)
	_box(perim, "GatePillarR", Vector3(6.0, 3.0, z), Vector3(1.8, 6.0, 1.8), stone)
	_box(perim, "GateBeam", Vector3(0.0, 6.4, z), Vector3(14.5, 1.4, 2.0), wood)
	_box(perim, "GateDoor", Vector3(0.0, 2.75, z + 0.2), Vector3(10.2, 5.5, 0.5), wood)


static func _cover_material(kind: String) -> StandardMaterial3D:
	if kind == "roca":
		return material(Color(0.58, 0.54, 0.50), TEX_ROCK)
	if kind == "madera":
		return material(Color(0.54, 0.36, 0.22), TEX_WOOD)
	return material(Color(0.68, 0.48, 0.28), TEX_WOOD)


static func _add_fence_line(
	parent: Node3D,
	prefix: String,
	start: Vector3,
	axis: Vector3,
	length: float,
	stone: StandardMaterial3D,
	wood: StandardMaterial3D
) -> void:
	for i: int in int(length / 10.0) + 1:
		var p: Vector3 = start + axis * minf(i * 10.0, length)
		_box(
			parent,
			"%sPillar_%d" % [prefix, i],
			p + Vector3(0.0, 1.3, 0.0),
			Vector3(0.8, 2.6, 0.8),
			stone
		)
	var mid: Vector3 = start + axis * (length * 0.5)
	var sz: Vector3 = (
		Vector3(length, 0.28, 0.25) if axis == Vector3.RIGHT else Vector3(0.25, 0.28, length)
	)
	_box(parent, "%sRailLow" % prefix, mid + Vector3(0.0, 0.9, 0.0), sz, wood)
	_box(parent, "%sRailHigh" % prefix, mid + Vector3(0.0, 1.85, 0.0), sz, wood)


static func _group(root: Node3D, group_name: String) -> Node3D:
	var node: Node3D = Node3D.new()
	node.name = group_name
	root.add_child(node)
	return node


static func _box(
	parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: StandardMaterial3D
) -> void:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var inst: MeshInstance3D = MeshInstance3D.new()
	inst.name = node_name
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	parent.add_child(inst)


static func _cylinder(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	radius: float,
	height: float,
	mat: StandardMaterial3D
) -> void:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var inst: MeshInstance3D = MeshInstance3D.new()
	inst.name = node_name
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	parent.add_child(inst)
