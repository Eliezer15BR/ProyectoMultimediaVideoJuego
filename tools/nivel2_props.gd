@tool
class_name Nivel2Props
extends RefCounted
## Props 3D del Nivel 2: helicóptero en N2_HELI, reservas de planta en N2_PLANTA_1/2,
## selva perimetral del Chapare, casa de la hacienda, campamento y vehículos.

const DECOR: GDScript = preload("res://tools/nivel2_decor.gd")
const HORIZON: GDScript = preload("res://tools/nivel2_horizon.gd")
const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/glTF/"
const CAMP: String = "res://assets/inventario_assets/nature/survival_camp_pack/Glb/"
const CARS: String = "res://assets/inventario_assets/vehicles/Cars/Awbmecreations/Models/"
const HELI: String = (
	"res://assets/inventario_assets/vehicles/Training_Helicopter_Free/"
	+ "heli_trainer/glb/heli_trainer_lod0.glb"
)
const TREES: Array[String] = [
	"CommonTree_1.gltf",
	"CommonTree_2.gltf",
	"CommonTree_3.gltf",
	"CommonTree_4.gltf",
	"CommonTree_5.gltf",
]
## Desplazamiento detrás del marcador N2_PLANTA_* para que ChuChus se detenga justo enfrente.
const RESERVE_OFFSET: Vector3 = Vector3(0.0, 0.0, -1.2)
## [nombre, ruta_completa, pos, escala, rot_y] de props exteriores de la hacienda.
const OUTER_PROPS: Array = [
	["PickupTruck", CARS + "Pick Up_11.glb", Vector3(-41.0, 0.0, 14.0), 1.3, 25.0],
	["MilitaryTruck", CARS + "Military Vehicle_3.glb", Vector3(41.5, 0.0, -10.0), 1.3, -155.0],
	["CampTent1", CAMP + "Tent wood halve.glb", Vector3(-42.0, 0.0, -24.0), 2.2, 70.0],
	["CampTent2", CAMP + "Tent wood halve.glb", Vector3(42.0, 0.0, 18.0), 2.2, -110.0],
	["CampFire1", CAMP + "Bondfire + flame.glb", Vector3(-39.5, 0.0, -18.0), 1.4, 0.0],
	["CampFire2", CAMP + "Bondfire + flame.glb", Vector3(39.5, 0.0, 12.0), 1.4, 40.0],
	["LogWest", CAMP + "Tree log 1.glb", Vector3(-40.0, 0.0, -15.0), 1.5, 85.0],
	["StumpEast", CAMP + "Tree stump.glb", Vector3(39.0, 0.0, 8.0), 1.4, 15.0],
]


static func add_all(root: Node3D) -> void:
	var group: Node3D = _group(root, "HaciendaProps")
	_add_helicopter(root, group)
	_add_plant_reserves(root, group)
	_add_hacienda_house(group)
	_add_outer_props(group)
	_add_jungle_ring(group)
	HORIZON.add_all(root)


## Coloca el helicóptero real en cada marcador "helicoptero" del JSON (N2_HELI).
static func _add_helicopter(root: Node3D, parent: Node3D) -> void:
	for marker: Marker3D in DECOR.find_markers(root, "helicoptero"):
		var pos: Vector3 = marker.position
		_prop(parent, "HelicopterModel", HELI, pos + Vector3(0.0, 0.05, 0.0), 1.0, -22.0)
		var body: StaticBody3D = LevelPieces.static_box(Vector3(5.2, 3.0, 7.2))
		body.name = "HelicopterCollider"
		body.position = pos + Vector3(0.0, 1.5, 0.0)
		body.rotation_degrees.y = -22.0
		parent.add_child(body)


## Pilas de cajas de madera y follaje verde en cada marcador "cajas_planta" del JSON.
static func _add_plant_reserves(root: Node3D, parent: Node3D) -> void:
	var crate_mat: StandardMaterial3D = DECOR.material(Color(0.56, 0.38, 0.22), DECOR.TEX_WOOD)
	var bale_mat: StandardMaterial3D = DECOR.material(Color(0.20, 0.48, 0.18), DECOR.TEX_ROCK)
	for marker: Marker3D in DECOR.find_markers(root, "cajas_planta"):
		var base: Vector3 = marker.position + RESERVE_OFFSET
		var stack: Node3D = _group(parent, "PlantReserve_" + marker.name)
		var col: StaticBody3D = LevelPieces.static_box(Vector3(4.6, 1.8, 2.2))
		col.name = "Collider"
		col.position = base + Vector3(0.0, 0.9, 0.0)
		stack.add_child(col)
		_box(stack, "CrateL", base + Vector3(-1.3, 0.6, 0.0), Vector3(1.6, 1.2, 1.6), crate_mat)
		_box(stack, "CrateR", base + Vector3(1.2, 0.6, 0.1), Vector3(1.7, 1.2, 1.5), crate_mat)
		_box(stack, "BaleTop", base + Vector3(0.0, 1.55, -0.1), Vector3(2.2, 0.75, 1.3), bale_mat)
		_prop(
			stack, "BushL", NATURE + "Bush_Common.gltf", base + Vector3(-2.1, 0.0, 0.4), 1.1, 20.0
		)
		_prop(stack, "FernR", NATURE + "Fern_1.gltf", base + Vector3(2.0, 0.0, 0.5), 1.3, -30.0)
		_prop(stack, "LeafTop", CAMP + "Leaf.glb", base + Vector3(0.0, 1.9, -0.1), 1.5, 45.0)


## Fachada decorativa de la hacienda al fondo norte (fuera de la arena jugable).
static func _add_hacienda_house(parent: Node3D) -> void:
	var house: Node3D = _group(parent, "HaciendaHouse")
	var wall: StandardMaterial3D = DECOR.material(Color(0.82, 0.72, 0.58), DECOR.TEX_ROCK, 0.25)
	var roof: StandardMaterial3D = DECOR.material(Color(0.46, 0.22, 0.14), DECOR.TEX_WOOD, 0.35)
	var trim: StandardMaterial3D = DECOR.material(Color(0.38, 0.24, 0.14), DECOR.TEX_WOOD)
	var pos: Vector3 = Vector3(20.0, 0.0, -47.0)
	_box(house, "MainBody", pos + Vector3(0.0, 3.2, 0.0), Vector3(20.0, 6.4, 11.0), wall)
	_box(house, "MainRoof", pos + Vector3(0.0, 6.8, 0.0), Vector3(21.6, 1.0, 12.6), roof)
	_box(house, "PorchBeam", pos + Vector3(0.0, 3.6, 6.4), Vector3(16.0, 0.6, 2.4), trim)
	for x_off: float in [-7.0, -2.5, 2.5, 7.0]:
		_box(
			house,
			"Post_%d" % int(x_off),
			pos + Vector3(x_off, 1.8, 7.2),
			Vector3(0.5, 3.6, 0.5),
			trim
		)


static func _add_outer_props(parent: Node3D) -> void:
	var outer: Node3D = _group(parent, "OuterCampAndVehicles")
	for p: Array in OUTER_PROPS:
		_prop(outer, p[0], p[1], p[2], p[3], p[4])


## Anillo exterior de selva del Chapare (árboles, arbustos y matas de pasto).
static func _add_jungle_ring(parent: Node3D) -> void:
	var jungle: Node3D = _group(parent, "JungleRing")
	for i: int in 16:
		var t: float = -38.0 + i * 5.2
		_tree(jungle, "WestTree_%d" % i, Vector3(-42.0 - (i % 3) * 5.0, 0.0, t), i)
		_tree(jungle, "EastTree_%d" % i, Vector3(42.0 + ((i + 1) % 3) * 5.0, 0.0, t), i + 2)
		if absf(t) > 10.0:
			_tree(jungle, "SouthTree_%d" % i, Vector3(t, 0.0, 42.0 + (i % 3) * 4.5), i + 3)
		if t < 6.0:
			_tree(jungle, "NorthTree_%d" % i, Vector3(t, 0.0, -43.0 - (i % 3) * 5.0), i + 1)
	for j: int in 14:
		var ang: float = (float(j) / 14.0) * TAU
		var r: float = 33.0
		var pos: Vector3 = Vector3(cos(ang) * r, 0.0, sin(ang) * r)
		if pos.z > 28.0 and absf(pos.x) < 8.0:
			continue
		var asset: String = "Bush_Common.gltf" if j % 2 == 0 else "Grass_Common_Short.gltf"
		_prop(jungle, "EdgeFlora_%d" % j, NATURE + asset, pos, 1.25, float(j * 37))


static func _tree(parent: Node3D, node_name: String, pos: Vector3, idx: int) -> void:
	var file: String = TREES[idx % TREES.size()]
	var scale: float = 1.65 + float(idx % 3) * 0.25
	_prop(parent, node_name, NATURE + file, pos, scale, float((idx * 53) % 360))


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


static func _prop(
	parent: Node3D, prop_name: String, path: String, pos: Vector3, size: float, rot_y: float
) -> void:
	if not ResourceLoader.exists(path):
		return
	var prop: Node3D = (load(path) as PackedScene).instantiate() as Node3D
	prop.name = prop_name
	prop.position = pos
	prop.scale = Vector3.ONE * size
	prop.rotation_degrees.y = rot_y
	parent.add_child(prop)
