class_name LevelCollisions
extends StaticBody3D
## Prueba rápida: da colisión al decorado del Nivel 1 al empezar el nivel.
##   - Tablas de madera (Landscape/Fences): una caja del tamaño de su malla.
##   - Árboles de la selva (Landscape/Jungle, MultiMesh): un cilindro en el
##     tronco, solo para los árboles dentro de los límites jugables.
##   - Scenery: la rampa de madera (Tent_*) y los troncos sueltos (Log_*) con
##     la forma exacta de su malla; los árboles sueltos (Tree_*) con un cilindro.
## Todo va en este único StaticBody3D, en la capa world (docs/capas_colision.md).

## Capa 1 = world.
const WORLD_LAYER: int = 1
## Límites jugables del Nivel 1 (data/levels/niveles.json → "limites").
const LIMIT_X: float = 45.0
const LIMIT_Z_MIN: float = -360.0
const LIMIT_Z_MAX: float = 20.0
## Radio y alto del tronco para un árbol de escala 1 (se multiplican por su escala).
const TRUNK_RADIUS: float = 0.3
const TRUNK_HEIGHT: float = 4.0
## Prefijos de nombre en Scenery que reciben la forma exacta de su malla.
const MESH_SHAPE_PREFIXES: Array[String] = ["Tent_", "Log_"]
## Prefijo de los árboles sueltos de Scenery.
const TREE_PREFIX: String = "Tree_"

var _landscape: Node3D
var _scenery: Node3D


func _init(landscape: Node3D, scenery: Node3D) -> void:
	name = "LevelCollisions"
	_landscape = landscape
	_scenery = scenery
	collision_layer = WORLD_LAYER
	collision_mask = 0


func _ready() -> void:
	for fence: Node in _landscape.get_node("Fences").get_children():
		if fence is MeshInstance3D:
			_add_fence(fence)
	for chunk: Node in _landscape.get_node("Jungle").get_children():
		if chunk is MultiMeshInstance3D:
			_add_trees(chunk)
	for prop: Node in _scenery.get_children():
		_add_scenery_prop(prop)


## Elige la colisión de un objeto de Scenery según el inicio de su nombre.
func _add_scenery_prop(prop: Node) -> void:
	if not prop is Node3D:
		return
	if prop.name.begins_with(TREE_PREFIX):
		_add_trunk(prop.global_transform)
		return
	for prefix: String in MESH_SHAPE_PREFIXES:
		if prop.name.begins_with(prefix):
			_add_mesh_shapes(prop)


## Copia la forma exacta (trimesh) de cada malla del objeto.
func _add_mesh_shapes(prop: Node) -> void:
	for mesh_node: Node in prop.find_children("*", "MeshInstance3D"):
		var mesh_instance: MeshInstance3D = mesh_node
		_add_shape(mesh_instance.mesh.create_trimesh_shape(), mesh_instance.global_transform)


## Caja con el mismo tamaño y posición que la malla de la tabla.
func _add_fence(fence: MeshInstance3D) -> void:
	var aabb: AABB = fence.get_aabb()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = aabb.size
	var center: Transform3D = Transform3D(Basis.IDENTITY, aabb.get_center())
	_add_shape(box, fence.global_transform * center)


## Un cilindro por cada árbol del MultiMesh que esté dentro del nivel.
func _add_trees(chunk: MultiMeshInstance3D) -> void:
	var multimesh: MultiMesh = chunk.multimesh
	for i: int in multimesh.instance_count:
		var tree: Transform3D = chunk.global_transform * multimesh.get_instance_transform(i)
		if _is_reachable(tree.origin):
			_add_trunk(tree)


func _add_trunk(tree: Transform3D) -> void:
	var tree_scale: float = tree.basis.get_scale().y
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = TRUNK_RADIUS * tree_scale
	cylinder.height = TRUNK_HEIGHT * tree_scale
	# El cilindro se centra en su mitad: se sube para que empiece en el suelo.
	var up: Vector3 = Vector3.UP * cylinder.height / 2.0
	_add_shape(cylinder, Transform3D(Basis.IDENTITY, tree.origin + up))


func _is_reachable(point: Vector3) -> bool:
	return absf(point.x) <= LIMIT_X and point.z >= LIMIT_Z_MIN and point.z <= LIMIT_Z_MAX


func _add_shape(shape: Shape3D, shape_transform: Transform3D) -> void:
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)
	collision.global_transform = shape_transform
