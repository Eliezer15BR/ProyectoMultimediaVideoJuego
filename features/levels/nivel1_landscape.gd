extends Node3D
## Paisaje exterior, rejas de hacienda, vegetación densa y montañas low-poly
## alrededor del Nivel 1 (mismo estilo visual que el Nivel 2).

const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/"
const TEX_ROCK: String = NATURE + "Textures/Rocks_Diffuse.png"
const TEX_WOOD: String = NATURE + "Textures/Bark_NormalTree.png"
const TREES: Array[String] = [
	"CommonTree_1.gltf",
	"CommonTree_2.gltf",
	"CommonTree_3.gltf",
	"CommonTree_4.gltf",
	"CommonTree_5.gltf",
]
const BUSH: String = NATURE + "glTF/Bush_Common.gltf"

var _rock_mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D


func _ready() -> void:
	_rock_mat = _mat(Color(0.58, 0.54, 0.48), TEX_ROCK, 0.35)
	_wood_mat = _mat(Color(0.46, 0.28, 0.15), TEX_WOOD, 0.35)
	_add_outer_ground()
	_add_perimeter_fences()
	_add_dense_vegetation()
	_add_chapare_mountains()


func _mat(color: Color, tex: String, uv_scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.92
	if ResourceLoader.exists(tex):
		m.albedo_texture = load(tex)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * uv_scale
	return m


func _add_outer_ground() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(420.0, 0.1, 640.0)
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = Vector3(0.0, -0.15, -175.0)
	inst.material_override = _mat(Color(0.18, 0.32, 0.15), TEX_ROCK, 0.10)
	add_child(inst)


## Cercas de piedra y madera rodeando los 4 bordes del mapa (X=±45.2, Z=15.2/-365.2).
func _add_perimeter_fences() -> void:
	_fence_line(Vector3(-45.2, 0.0, -365.0), Vector3.BACK, 380.0)
	_fence_line(Vector3(45.2, 0.0, -365.0), Vector3.BACK, 380.0)
	_fence_line(Vector3(-45.0, 0.0, 15.2), Vector3.RIGHT, 90.0)
	_fence_line(Vector3(-45.0, 0.0, -365.2), Vector3.RIGHT, 90.0)


func _fence_line(start: Vector3, axis: Vector3, length: float) -> void:
	var steps: int = int(length / 10.0) + 1
	for i: int in steps:
		var p: Vector3 = start + axis * minf(float(i) * 10.0, length)
		_box(p + Vector3(0.0, 1.3, 0.0), Vector3(0.8, 2.6, 0.8), _rock_mat)
	var mid: Vector3 = start + axis * (length * 0.5)
	var sz: Vector3 = (
		Vector3(length, 0.28, 0.25) if axis == Vector3.RIGHT else Vector3(0.25, 0.28, length)
	)
	_box(mid + Vector3(0.0, 0.9, 0.0), sz, _wood_mat)
	_box(mid + Vector3(0.0, 1.85, 0.0), sz, _wood_mat)


## Densa selva interior (arbustos/árboles laterales) y doble anillo exterior.
func _add_dense_vegetation() -> void:
	var tree_scenes: Array[PackedScene] = []
	for f: String in TREES:
		var path: String = NATURE + "glTF/" + f
		if ResourceLoader.exists(path):
			tree_scenes.append(load(path) as PackedScene)
	var bush_scene: PackedScene = load(BUSH) as PackedScene if ResourceLoader.exists(BUSH) else null
	if tree_scenes.is_empty():
		return
	for i: int in 72:
		var z: float = 12.0 - float(i) * 5.3
		for side: float in [-1.0, 1.0]:
			var x_inner: float = side * (34.0 + float((i * 7) % 10))
			_spawn(tree_scenes[i % tree_scenes.size()], Vector3(x_inner, 0.0, z), 1.9 + float(i % 3) * 0.35, float((i * 47) % 360))
			var x_outer: float = side * (50.0 + float((i * 11) % 16))
			_spawn(tree_scenes[(i + 2) % tree_scenes.size()], Vector3(x_outer, 0.0, z - 2.5), 2.5 + float(i % 4) * 0.4, float((i * 73) % 360))
			if bush_scene != null and i % 2 == 0:
				var bx: float = side * (22.0 + float((i * 5) % 18))
				_spawn(bush_scene, Vector3(bx, 0.0, z - 1.5), 1.4 + float(i % 2) * 0.4, float((i * 31) % 360))


## Anillo de montañas low-poly facetadas alrededor del valle del Chapare.
func _add_chapare_mountains() -> void:
	var near_mat := _mat(Color(0.18, 0.32, 0.17), TEX_ROCK, 0.06)
	var far_mat := _mat(Color(0.24, 0.32, 0.27), TEX_ROCK, 0.04)
	_mountain_ring(28, 105.0, 210.0, 22.0, 40.0, near_mat)
	_mountain_ring(30, 145.0, 260.0, 36.0, 62.0, far_mat)


func _mountain_ring(
	count: int, rx: float, rz: float, min_h: float, max_h: float, mat: StandardMaterial3D
) -> void:
	for i: int in count:
		var ang: float = (float(i) / float(count)) * TAU + float(i % 2) * 0.1
		var h: float = lerpf(min_h, max_h, float((i * 5) % 7) / 6.0)
		var base_r: float = h * 1.15
		var mesh := CylinderMesh.new()
		mesh.top_radius = base_r * 0.16
		mesh.bottom_radius = base_r
		mesh.height = h
		mesh.radial_segments = 6 + (i % 2)
		mesh.rings = 1
		var peak := MeshInstance3D.new()
		peak.mesh = mesh
		peak.position = Vector3(cos(ang) * rx, h * 0.45, -175.0 + sin(ang) * rz)
		peak.rotation_degrees.y = float((i * 43) % 360)
		peak.material_override = mat
		add_child(peak)


func _box(pos: Vector3, size: Vector3, mat: StandardMaterial3D) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	add_child(inst)


func _spawn(scene: PackedScene, pos: Vector3, s: float, rot_y: float) -> void:
	var inst := scene.instantiate() as Node3D
	inst.position = pos
	inst.scale = Vector3.ONE * s
	inst.rotation_degrees.y = rot_y
	add_child(inst)
