class_name Nivel1Vegetation
extends Node3D
## Selva del Nivel 1: anillos de árboles y arbustos a los lados del camino y
## árboles sólidos junto al camino. Para que sea liviano usa MultiMeshInstance3D:
## un solo nodo dibuja todas las copias de un mismo modelo (en vez de ~1100 nodos).

const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/glTF/"
const TREE_FILES: Array[String] = [
	"CommonTree_1.gltf",
	"CommonTree_2.gltf",
	"CommonTree_3.gltf",
	"CommonTree_4.gltf",
	"CommonTree_5.gltf",
]
const BUSH_FILE: String = "Bush_Common.gltf"

## Filas de selva a lo largo del nivel y separación entre filas (en Z), en metros.
## (Menos filas y 2 anillos en vez de 3: la selva era lo que más bajaba los FPS.)
const ROWS: int = 60
const ROW_START_Z: float = 12.0
const ROW_STEP_Z: float = 6.3
## Por cada anillo: [x mínima, variación de x, paso pseudoaleatorio, desfase z,
## escala base, paso de escala, ciclo de escala, paso de giro, proyecta sombra].
const TREE_RINGS: Array[Array] = [
	[27.0, 11, 7, 0.0, 2.2, 0.3, 4, 47, true],
	[42.0, 14, 11, -3.0, 2.8, 0.4, 3, 73, false],
]
## Arbustos entre anillos: [x mínima, variación, paso, desfase z, escala, paso, ciclo, giro].
const BUSH_RINGS: Array[Array] = [
	[22.0, 14, 5, -0.9, 1.5, 0.4, 2, 31],
	[33.0, 10, 9, -2.2, 1.3, 0.3, 3, 43],
]

## Las posiciones de los árboles sólidos del camino están en nivel1_road_trees.gd.
const ROAD_TREE_SCALE: float = 1.55
const ROAD_TREE_SCALE_STEP: float = 0.25
## Arbusto al pie de cada árbol del camino (separación en x y z) y su escala.
const ROAD_BUSH_OFFSET: Vector2 = Vector2(1.6, 1.2)
const ROAD_BUSH_SCALE: float = 1.35
## Arbustos sueltos a los lados del camino.
const SIDE_BUSHES: int = 65
const SIDE_BUSH_START_Z: float = -8.0
const SIDE_BUSH_STEP_Z: float = 5.2
const SIDE_BUSH_MIN_X: float = 9.5
## Tronco invisible para chocar con los árboles del camino (capa 1: mundo).
const TRUNK_RADIUS: float = 0.55
const TRUNK_HEIGHT: float = 4.4

## Largo (en Z) de cada tramo de selva: un MultiMesh por modelo y tramo.
const CHUNK_LENGTH: float = 40.0
## Distancia (m) desde la cámara a la que un tramo deja de dibujarse.
const VISIBLE_DISTANCE: float = 110.0

## Transformaciones pendientes por "modelo:tramo" → Array[Transform3D].
var _shadow_sets: Dictionary = {}
var _flat_sets: Dictionary = {}
## Malla ya cargada de cada modelo (para no abrir el glTF en cada tramo).
var _meshes: Dictionary = {}


func _ready() -> void:
	_add_rings()
	_add_road_trees()
	_add_side_bushes()
	_build_multimeshes(_shadow_sets, true)
	_build_multimeshes(_flat_sets, false)


## Anillos de árboles y arbustos a ambos lados, fila por fila.
func _add_rings() -> void:
	for i: int in ROWS:
		var z: float = ROW_START_Z - float(i) * ROW_STEP_Z
		for side: float in [-1.0, 1.0]:
			for r: int in TREE_RINGS.size():
				var tree: String = TREE_FILES[(i + r) % TREE_FILES.size()]
				_add_ring_item(TREE_RINGS[r], tree, i, z, side, TREE_RINGS[r][8])
			for ring: Array in BUSH_RINGS:
				_add_ring_item(ring, BUSH_FILE, i, z, side, false)


## Calcula posición, escala y giro de un elemento del anillo con su fórmula.
func _add_ring_item(ring: Array, file: String, i: int, z: float, side: float, shadow: bool) -> void:
	var x: float = side * (float(ring[0]) + float((i * int(ring[2])) % int(ring[1])))
	var item_scale: float = float(ring[4]) + float(i % int(ring[6])) * float(ring[5])
	var rot: float = float((i * int(ring[7])) % 360)
	_queue(file, Vector3(x, 0.0, z + float(ring[3])), item_scale, rot, shadow)


func _add_road_trees() -> void:
	for i: int in Nivel1RoadTrees.POSITIONS.size():
		var pos: Vector3 = Vector3(
			Nivel1RoadTrees.POSITIONS[i].x, 0.0, Nivel1RoadTrees.POSITIONS[i].y
		)
		var tree_scale: float = ROAD_TREE_SCALE + float(i % 3) * ROAD_TREE_SCALE_STEP
		_queue(TREE_FILES[i % TREE_FILES.size()], pos, tree_scale, float((i * 53) % 360), true)
		_add_trunk(pos)
		var bush_x: float = ROAD_BUSH_OFFSET.x if pos.x < 0.0 else -ROAD_BUSH_OFFSET.x
		var bush_pos: Vector3 = pos + Vector3(bush_x, 0.0, ROAD_BUSH_OFFSET.y)
		_queue(BUSH_FILE, bush_pos, ROAD_BUSH_SCALE, float(i * 37), false)


func _add_side_bushes() -> void:
	for j: int in SIDE_BUSHES:
		var side: float = -1.0 if j % 2 == 0 else 1.0
		var x: float = side * (SIDE_BUSH_MIN_X + float((j * 9) % 24))
		var z: float = SIDE_BUSH_START_Z - float(j) * SIDE_BUSH_STEP_Z
		var bush_scale: float = 1.2 + float(j % 3) * 0.35
		_queue(BUSH_FILE, Vector3(x, 0.0, z), bush_scale, float((j * 61) % 360), false)


## Guarda la transformación de una copia para dibujarla después en su MultiMesh.
func _queue(file: String, pos: Vector3, item_scale: float, rot_deg: float, shadow: bool) -> void:
	var sets: Dictionary = _shadow_sets if shadow else _flat_sets
	# Se agrupa por modelo Y por tramo del nivel ("archivo:tramo"): así Godot
	# deja de dibujar los tramos que la cámara no ve (si fuera un solo
	# MultiMesh para todo el nivel, se dibujaría entero siempre).
	var key: String = "%s:%d" % [file, floori(-pos.z / CHUNK_LENGTH)]
	if not sets.has(key):
		sets[key] = [] as Array[Transform3D]
	var basis: Basis = Basis(Vector3.UP, deg_to_rad(rot_deg)).scaled(Vector3.ONE * item_scale)
	(sets[key] as Array[Transform3D]).append(Transform3D(basis, pos))


## Crea un MultiMeshInstance3D por modelo y tramo con todas sus copias.
func _build_multimeshes(sets: Dictionary, shadow: bool) -> void:
	for key: String in sets.keys():
		var file: String = key.get_slice(":", 0)
		if not _meshes.has(file):
			_meshes[file] = _load_mesh(NATURE + file)
		var mesh: Mesh = _meshes[file]
		if mesh == null:
			continue
		var transforms: Array[Transform3D] = sets[key]
		var multimesh: MultiMesh = MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = mesh
		multimesh.instance_count = transforms.size()
		for k: int in transforms.size():
			multimesh.set_instance_transform(k, transforms[k])
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.multimesh = multimesh
		if not shadow:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Los tramos lejanos se esconden (la niebla ya los tapa).
		node.visibility_range_end = VISIBLE_DISTANCE
		add_child(node)


## Saca la malla del primer MeshInstance3D del modelo glTF.
func _load_mesh(path: String) -> Mesh:
	if not ResourceLoader.exists(path):
		return null
	var model: Node = (load(path) as PackedScene).instantiate()
	var found: Array[Node] = model.find_children("*", "MeshInstance3D", true, false)
	var mesh: Mesh = null
	if model is MeshInstance3D:
		mesh = (model as MeshInstance3D).mesh
	elif not found.is_empty():
		mesh = (found[0] as MeshInstance3D).mesh
	model.free()
	return mesh


func _add_trunk(pos: Vector3) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.position = pos + Vector3.UP * (TRUNK_HEIGHT * 0.5)
	body.collision_layer = 1
	body.collision_mask = 0
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = TRUNK_RADIUS
	shape.height = TRUNK_HEIGHT
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
