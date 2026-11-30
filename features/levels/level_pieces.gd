class_name LevelPieces
extends RefCounted
## Piezas de un nivel (placeholders): suelo, cobertura, muro y disparador.
## Solo crean nodos; dónde van lo decide level_builder.gd con el JSON.

## Capas (docs/capas_colision.md): 1 world, 2 player, 6 triggers.
const LAYER_WORLD: int = 1
const LAYER_PLAYER: int = 2
const LAYER_TRIGGERS: int = 32
const FLOOR_THICKNESS: float = 0.2
const COVER_COLOR: Color = Color(0.45, 0.45, 0.45)


## Suelo: cuerpo estático (capa world) con una caja delgada justo debajo de
## y = 0 y un plano visible del tamaño indicado (ancho x largo).
static func floor_piece(size: Vector2, color: Color) -> StaticBody3D:
	var body: StaticBody3D = static_box(Vector3(size.x, FLOOR_THICKNESS, size.y))
	body.get_child(0).position.y = -FLOOR_THICKNESS / 2.0
	var visual: MeshInstance3D = MeshInstance3D.new()
	visual.name = "Visual"
	visual.mesh = PlaneMesh.new()
	(visual.mesh as PlaneMesh).size = size
	visual.material_override = material(color)
	body.add_child(visual)
	return body


## Cobertura: caja con colisión (capa world) apoyada en el suelo y su
## placeholder gris (nodo Visual).
static func cover_piece(size: Vector3) -> StaticBody3D:
	var body: StaticBody3D = static_box(size)
	body.get_child(0).position.y = size.y / 2.0
	var visual: MeshInstance3D = MeshInstance3D.new()
	visual.name = "Visual"
	visual.mesh = BoxMesh.new()
	(visual.mesh as BoxMesh).size = size
	visual.position.y = size.y / 2.0
	visual.material_override = material(COVER_COLOR)
	body.add_child(visual)
	return body


## Disparador: Area3D en la capa triggers que solo detecta al jugador.
static func trigger_piece(size: Vector3) -> Area3D:
	var area: Area3D = Area3D.new()
	area.collision_layer = LAYER_TRIGGERS
	area.collision_mask = LAYER_PLAYER
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "CollisionShape3D"
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = size
	area.add_child(shape)
	return area


## StaticBody3D en la capa world con una caja de colisión del tamaño dado
## (los muros invisibles son solo esto).
static func static_box(size: Vector3) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.collision_layer = LAYER_WORLD
	body.collision_mask = 0
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "CollisionShape3D"
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = size
	body.add_child(shape)
	return body


static func material(color: Color) -> StandardMaterial3D:
	var result: StandardMaterial3D = StandardMaterial3D.new()
	result.albedo_color = color
	return result
