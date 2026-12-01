extends Node3D
## Paisaje alrededor del Nivel 1: suelo exterior, cercas del perímetro y
## montañas low poly (mismo estilo que el Nivel 2). La selva la agrega
## Nivel1Vegetation (nivel1_vegetation.gd) como hijo.

const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/"
const TEX_ROCK: String = NATURE + "Textures/Rocks_Diffuse.png"
const TEX_WOOD: String = NATURE + "Textures/Bark_NormalTree.png"
const ROCK_COLOR: Color = Color(0.58, 0.54, 0.48)
const WOOD_COLOR: Color = Color(0.46, 0.28, 0.15)
const GRASS_COLOR: Color = Color(0.18, 0.32, 0.15)
const MATERIAL_ROUGHNESS: float = 0.92
const WALL_UV_SCALE: float = 0.35

## Suelo exterior: tamaño, centro (en Z) y escala de textura.
const GROUND_SIZE: Vector3 = Vector3(420.0, 0.1, 640.0)
const GROUND_POS: Vector3 = Vector3(0.0, -0.15, -175.0)
const GROUND_UV_SCALE: float = 0.10

## Bordes del mapa donde van las cercas.
const FENCE_X: float = 45.2
const FENCE_NORTH_Z: float = 15.2
const FENCE_SOUTH_Z: float = -365.2
const FENCE_SIDE_LENGTH: float = 380.0
const FENCE_END_LENGTH: float = 90.0
## Postes de piedra cada FENCE_POST_STEP metros y dos travesaños de madera.
const FENCE_POST_STEP: float = 10.0
const FENCE_POST_SIZE: Vector3 = Vector3(0.8, 2.6, 0.8)
const FENCE_RAIL_THICKNESS: Vector2 = Vector2(0.28, 0.25)
const FENCE_RAIL_HEIGHTS: Array[float] = [0.9, 1.85]

## Montañas: [cantidad, radio en X, radio en Z, altura mín., altura máx., color, uv].
const MOUNTAIN_RINGS: Array[Array] = [
	[28, 105.0, 210.0, 22.0, 40.0, Color(0.18, 0.32, 0.17), 0.06],
	[30, 145.0, 260.0, 36.0, 62.0, Color(0.24, 0.32, 0.27), 0.04],
]
## Centro del valle (en Z) alrededor del que se ponen las montañas.
const VALLEY_CENTER_Z: float = -175.0
## Proporciones de cada montaña respecto a su altura.
const MOUNTAIN_BASE_RATIO: float = 1.15
const MOUNTAIN_TOP_RATIO: float = 0.16

var _rock_mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D


func _ready() -> void:
	_rock_mat = _make_material(ROCK_COLOR, TEX_ROCK, WALL_UV_SCALE)
	_wood_mat = _make_material(WOOD_COLOR, TEX_WOOD, WALL_UV_SCALE)
	var ground_mat: StandardMaterial3D = _make_material(GRASS_COLOR, TEX_ROCK, GROUND_UV_SCALE)
	_add_box(GROUND_POS, GROUND_SIZE, ground_mat)
	_add_perimeter_fences()
	for ring: Array in MOUNTAIN_RINGS:
		_add_mountain_ring(ring)
	add_child(Nivel1Vegetation.new())


func _make_material(color: Color, texture_path: String, uv_scale: float) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = MATERIAL_ROUGHNESS
	if ResourceLoader.exists(texture_path):
		material.albedo_texture = load(texture_path)
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * uv_scale
	return material


## Cercas de piedra y madera en los 4 bordes del mapa.
func _add_perimeter_fences() -> void:
	var south_west: Vector3 = Vector3(-FENCE_X, 0.0, FENCE_SOUTH_Z)
	_add_fence(south_west, Vector3.BACK, FENCE_SIDE_LENGTH)
	_add_fence(Vector3(FENCE_X, 0.0, FENCE_SOUTH_Z), Vector3.BACK, FENCE_SIDE_LENGTH)
	_add_fence(Vector3(-FENCE_X, 0.0, FENCE_NORTH_Z), Vector3.RIGHT, FENCE_END_LENGTH)
	_add_fence(south_west, Vector3.RIGHT, FENCE_END_LENGTH)


## Una línea de cerca desde start en la dirección axis: postes y travesaños.
func _add_fence(start: Vector3, axis: Vector3, length: float) -> void:
	var posts: int = int(length / FENCE_POST_STEP) + 1
	for i: int in posts:
		var post_pos: Vector3 = start + axis * minf(float(i) * FENCE_POST_STEP, length)
		_add_box(post_pos + Vector3.UP * FENCE_POST_SIZE.y * 0.5, FENCE_POST_SIZE, _rock_mat)
	var middle: Vector3 = start + axis * (length * 0.5)
	var rail_size: Vector3 = Vector3(
		FENCE_RAIL_THICKNESS.y, FENCE_RAIL_THICKNESS.x, FENCE_RAIL_THICKNESS.y
	)
	if axis == Vector3.RIGHT:
		rail_size.x = length
	else:
		rail_size.z = length
	for height: float in FENCE_RAIL_HEIGHTS:
		_add_box(middle + Vector3.UP * height, rail_size, _wood_mat)


## Anillo de montañas facetadas (conos de 6 o 7 lados) alrededor del valle.
func _add_mountain_ring(ring: Array) -> void:
	var count: int = ring[0]
	var material: StandardMaterial3D = _make_material(ring[5], TEX_ROCK, ring[6])
	for i: int in count:
		var angle: float = float(i) / float(count) * TAU + float(i % 2) * 0.1
		var height: float = lerpf(ring[3], ring[4], float((i * 5) % 7) / 6.0)
		var mesh: CylinderMesh = CylinderMesh.new()
		mesh.bottom_radius = height * MOUNTAIN_BASE_RATIO
		mesh.top_radius = mesh.bottom_radius * MOUNTAIN_TOP_RATIO
		mesh.height = height
		mesh.radial_segments = 6 + (i % 2)
		mesh.rings = 1
		var peak: MeshInstance3D = MeshInstance3D.new()
		peak.mesh = mesh
		peak.material_override = material
		var x: float = cos(angle) * float(ring[1])
		var z: float = VALLEY_CENTER_Z + sin(angle) * float(ring[2])
		peak.position = Vector3(x, height * 0.45, z)
		peak.rotation_degrees.y = float((i * 43) % 360)
		add_child(peak)


func _add_box(pos: Vector3, size: Vector3, material: StandardMaterial3D) -> void:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var box: MeshInstance3D = MeshInstance3D.new()
	box.mesh = mesh
	box.position = pos
	box.material_override = material
	add_child(box)
