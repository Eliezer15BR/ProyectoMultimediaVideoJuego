@tool
class_name Nivel2Horizon
extends RefCounted
## Horizonte 360° del Nivel 2: segundo anillo denso de selva y cerros low-poly del Chapare
## para cerrar completamente la vista más allá de los árboles cercanos.

const DECOR: GDScript = preload("res://tools/nivel2_decor.gd")
const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/glTF/"
const TREES: Array[String] = [
	"CommonTree_1.gltf",
	"CommonTree_2.gltf",
	"CommonTree_3.gltf",
	"CommonTree_4.gltf",
	"CommonTree_5.gltf",
]


static func add_all(root: Node3D) -> void:
	var horizon: Node3D = Node3D.new()
	horizon.name = "ChapareHorizon"
	root.add_child(horizon)
	_add_deep_forest(horizon)
	_add_mountain_ring(
		horizon,
		"NearHill",
		16,
		88.0,
		18.0,
		34.0,
		DECOR.material(Color(0.18, 0.30, 0.17), DECOR.TEX_ROCK, 0.06)
	)
	_add_mountain_ring(
		horizon,
		"FarPeak",
		18,
		132.0,
		30.0,
		52.0,
		DECOR.material(Color(0.24, 0.30, 0.26), DECOR.TEX_ROCK, 0.04)
	)


## Segundo anillo de árboles más grandes entre 56 y 68 m para cerrar huecos en el follaje.
static func _add_deep_forest(parent: Node3D) -> void:
	var forest: Node3D = Node3D.new()
	forest.name = "DeepForest"
	parent.add_child(forest)
	for i: int in 36:
		var ang: float = (float(i) / 36.0) * TAU + 0.09
		var radius: float = 57.0 + float(i % 3) * 5.5
		var pos: Vector3 = Vector3(cos(ang) * radius, 0.0, sin(ang) * radius)
		var path: String = NATURE + TREES[i % TREES.size()]
		if not ResourceLoader.exists(path):
			continue
		var tree: Node3D = (load(path) as PackedScene).instantiate() as Node3D
		tree.name = "DeepTree_%d" % i
		tree.position = pos
		tree.scale = Vector3.ONE * (2.5 + float(i % 4) * 0.35)
		tree.rotation_degrees.y = float((i * 71) % 360)
		forest.add_child(tree)


## Anillo 360° de montañas low-poly facetadas (6-7 caras) alrededor del valle.
static func _add_mountain_ring(
	parent: Node3D,
	prefix: String,
	count: int,
	radius: float,
	min_h: float,
	max_h: float,
	mat: StandardMaterial3D
) -> void:
	for i: int in count:
		var ang: float = (float(i) / float(count)) * TAU + float(i % 2) * 0.12
		var dist: float = radius + float((i * 7) % 15) - 7.0
		var height: float = lerpf(min_h, max_h, float((i * 5) % 7) / 6.0)
		var base_r: float = height * 1.15
		var mesh: CylinderMesh = CylinderMesh.new()
		mesh.top_radius = base_r * 0.16
		mesh.bottom_radius = base_r
		mesh.height = height
		mesh.radial_segments = 6 + (i % 2)
		mesh.rings = 1
		var peak: MeshInstance3D = MeshInstance3D.new()
		peak.name = "%s_%d" % [prefix, i]
		peak.mesh = mesh
		peak.position = Vector3(cos(ang) * dist, height * 0.45, sin(ang) * dist)
		peak.rotation_degrees.y = float((i * 43) % 360)
		peak.material_override = mat
		parent.add_child(peak)
