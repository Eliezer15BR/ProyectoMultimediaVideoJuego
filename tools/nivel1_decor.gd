class_name Nivel1Decor
extends RefCounted
## Decorado del Nivel 1 (solo visual): luz, cielo, texturas, camino de tierra,
## árboles, campamento, cabañas y la puerta de la hacienda.
## Lo usa tools/build_nivel1.gd. La lógica del juego nunca depende de esto.

const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/"
const CAMP_GLB: String = "res://assets/inventario_assets/nature/survival_camp_pack/Glb/"
const TEX_PATH: String = NATURE + "Textures/PathRocks_Diffuse.png"
const TEX_ROCK: String = NATURE + "Textures/Rocks_Diffuse.png"
const TEX_WOOD: String = NATURE + "Textures/Bark_NormalTree.png"
const TREE_FILES: Array[String] = [
	"CommonTree_1.gltf",
	"CommonTree_2.gltf",
	"CommonTree_3.gltf",
	"CommonTree_4.gltf",
	"CommonTree_5.gltf"
]
## [nombre, archivo, posición, escala, rotación Y] de los objetos del campamento (Z2).
const CAMP_PROPS: Array = [
	["Tent_1", "Tent wood halve.glb", Vector3(-25, 0, -135), 2.2, 35.0],
	["Tent_2", "Tent wood halve.glb", Vector3(28, 0, -165), 2.2, -140.0],
	["Bondfire_1", "Bondfire + flame.glb", Vector3(-18, 0, -142), 1.5, 0.0],
	["Bondfire_2", "Bondfire + flame.glb", Vector3(22, 0, -170), 1.5, 25.0],
	["Log_1", "Tree log 1.glb", Vector3(-20, 0, -145), 1.5, 70.0],
]
## Cabañas del pueblo (Z3).
const HOUSES: Array[Vector3] = [
	Vector3(-28, 0, -218), Vector3(28, 0, -230), Vector3(-28, 0, -262), Vector3(28, 0, -274)
]


static func material(color: Color, tex_path: String = "") -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	if tex_path != "" and ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(0.35, 0.35, 0.35)
	return mat


## Material para cada tipo de cobertura del JSON (roca, madera o caja).
static func cover_material(type: String) -> StandardMaterial3D:
	if type == "roca":
		return material(Color(0.60, 0.58, 0.55), TEX_ROCK)
	if type == "madera":
		return material(Color(0.58, 0.40, 0.24), TEX_WOOD)
	return material(Color(0.70, 0.50, 0.30), TEX_WOOD)


static func add_environment(root: Node3D) -> void:
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.name = "DirectionalLight3D"
	light.rotation_degrees = Vector3(-42, 35, 0)
	light.light_color = Color(1.0, 0.90, 0.68)
	light.light_energy = 1.65
	light.shadow_enabled = true
	light.directional_shadow_max_distance = 160.0
	light.directional_shadow_blend_splits = true
	root.add_child(light)
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = _make_environment()
	root.add_child(world_env)


## Cielo de selva, luz ambiente, niebla verdosa y un poco más de color.
static func _make_environment() -> Environment:
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.14, 0.40, 0.58)
	sky_mat.sky_horizon_color = Color(0.42, 0.62, 0.46)
	sky_mat.ground_bottom_color = Color(0.08, 0.16, 0.08)
	sky_mat.ground_horizon_color = Color(0.28, 0.45, 0.25)
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color(0.30, 0.48, 0.34)
	env.fog_density = 0.0042
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.22
	return env


## Camino de tierra: un segmento plano entre cada par de puntos del JSON.
static func add_road(root: Node3D, points: Array, width: float) -> void:
	var road: Node3D = _group(root, "DirtRoad")
	var mat: StandardMaterial3D = material(Color(0.55, 0.42, 0.28), TEX_PATH)
	for i: int in points.size() - 1:
		var a: Vector3 = Vector3(points[i][0], 0, points[i][2])
		var b: Vector3 = Vector3(points[i + 1][0], 0, points[i + 1][2])
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = Vector3(width, 0.03, a.distance_to(b) + 1.5)
		mesh.material = mat
		var seg: MeshInstance3D = MeshInstance3D.new()
		seg.name = "RoadSeg_%d" % i
		seg.mesh = mesh
		# Cada tramo a una altura distinta (4 cm + 1 cm por tramo): donde dos
		# tramos se enciman, o el tramo y el suelo, ya no parpadean (z-fighting).
		seg.position = (a + b) * 0.5 + Vector3(0, 0.04 + 0.01 * i, 0)
		seg.rotation.y = atan2(b.x - a.x, b.z - a.z)
		road.add_child(seg)


static func add_scenery(root: Node3D) -> void:
	var scenery: Node3D = _group(root, "Scenery")
	for i: int in 28:
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var pos: Vector3 = Vector3(side * (29 + (i * 7) % 12), 0, -10.0 - i * 12.0)
		var tree: String = NATURE + "glTF/" + TREE_FILES[i % TREE_FILES.size()]
		_prop(scenery, "Tree_%d" % i, tree, pos, 1.8, (i * 47) % 360)
		if i % 3 == 0:
			var bush_pos: Vector3 = Vector3(-pos.x * 0.85, 0, pos.z - 4)
			_prop(
				scenery,
				"Bush_%d" % i,
				NATURE + "glTF/Bush_Common.gltf",
				bush_pos,
				1.5,
				(i * 29) % 360
			)
	for p: Array in CAMP_PROPS:
		_prop(scenery, p[0], CAMP_GLB + p[1], p[2], p[3], p[4])
	var wood: StandardMaterial3D = material(Color(0.55, 0.38, 0.22), TEX_WOOD)
	var roof: StandardMaterial3D = material(Color(0.35, 0.20, 0.14), TEX_ROCK)
	for i: int in HOUSES.size():
		_box(scenery, "House_%d" % i, HOUSES[i] + Vector3(0, 2, 0), Vector3(7, 4, 8), wood)
		_box(scenery, "HouseRoof_%d" % i, HOUSES[i] + Vector3(0, 4.3, 0), Vector3(8, 0.6, 9), roof)


static func add_gate(root: Node3D) -> void:
	var gate: Node3D = _group(root, "HaciendaGate")
	var stone: StandardMaterial3D = material(Color(0.65, 0.62, 0.58), TEX_ROCK)
	var wood: StandardMaterial3D = material(Color(0.45, 0.28, 0.14), TEX_WOOD)
	_box(gate, "PillarLeft", Vector3(-6, 3, -353), Vector3(2, 6, 2), stone)
	_box(gate, "PillarRight", Vector3(6, 3, -353), Vector3(2, 6, 2), stone)
	_box(gate, "GateBeam", Vector3(0, 6.5, -353), Vector3(15, 1.5, 2.2), wood)
	_box(gate, "GateDoor", Vector3(0, 2.75, -353.2), Vector3(10, 5.5, 0.6), wood)


static func _group(root: Node3D, group_name: String) -> Node3D:
	var group: Node3D = Node3D.new()
	group.name = group_name
	root.add_child(group)
	return group


## Caja sólida (capa world) con su Visual: cabañas y puerta.
static func _box(
	parent: Node3D, box_name: String, pos: Vector3, size: Vector3, mat: StandardMaterial3D
) -> void:
	var body: StaticBody3D = LevelPieces.static_box(size)
	body.name = box_name
	body.position = pos
	var visual: MeshInstance3D = MeshInstance3D.new()
	visual.name = "Visual"
	visual.mesh = BoxMesh.new()
	(visual.mesh as BoxMesh).size = size
	visual.material_override = mat
	body.add_child(visual)
	parent.add_child(body)


static func _prop(
	parent: Node3D, prop_name: String, path: String, pos: Vector3, size: float, rot_y: float
) -> void:
	if not ResourceLoader.exists(path):
		return
	var prop: Node3D = (load(path) as PackedScene).instantiate()
	prop.name = prop_name
	prop.position = pos
	prop.scale = Vector3.ONE * size
	prop.rotation_degrees.y = rot_y
	parent.add_child(prop)
