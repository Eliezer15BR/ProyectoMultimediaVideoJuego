class_name PickupModel
extends RefCounted
## Arma el aspecto de un objeto recogible: modelo 3D (botiquín y chaleco),
## caja de munición hecha con formas simples y un aro brillante en el suelo.
## Solo visual: la lógica de recoger está en pickup.gd.

const MODELS: Dictionary = {
	PickupStats.Kind.HEALTH: "res://assets/inventario_assets/pickups/first_aid_kit.glb",
	PickupStats.Kind.ARMOR: "res://assets/inventario_assets/pickups/tactical_armor_vest.glb",
}
## Tamaño (lado más largo, en metros) al que se escala cada modelo 3D.
const TARGET_SIZE: float = 0.58
## Caja si no hay modelo para el tipo.
const FALLBACK_BOX_SIZE: Vector3 = Vector3(0.36, 0.26, 0.36)

## Caja de munición: verde oliva con franja dorada y 3 balas encima.
const OLIVE_COLOR: Color = Color(0.22, 0.30, 0.16)
const BRASS_COLOR: Color = Color(0.95, 0.78, 0.22)
const CRATE_SIZE: Vector3 = Vector3(0.42, 0.24, 0.28)
const STRIPE_SIZE: Vector3 = Vector3(0.43, 0.05, 0.29)
const STRIPE_HEIGHT: float = 0.02
const SHELL_COUNT: int = 3
const SHELL_SPACING: float = 0.09
const SHELL_HEIGHT: float = 0.16
const SHELL_RADIUS: float = 0.03
const SHELL_Y: float = 0.18

## Aro brillante en el suelo.
const HALO_RADIUS: float = 0.44
const HALO_THICKNESS: float = 0.02
const HALO_ALPHA: float = 0.38
const HALO_GLOW: float = 1.4


## Agrega el modelo del tipo dentro de visual (o una caja de respaldo).
static func build(visual: Node3D, kind: PickupStats.Kind, color: Color) -> void:
	var model_path: String = MODELS.get(kind, "")
	if model_path != "" and ResourceLoader.exists(model_path):
		var model: Node3D = (load(model_path) as PackedScene).instantiate() as Node3D
		visual.add_child(model)
		_fit_size(model)
	elif kind == PickupStats.Kind.AMMO:
		_build_ammo_crate(visual)
	else:
		visual.add_child(_box(FALLBACK_BOX_SIZE, _material(color)))


## Aro semitransparente y brillante del color del objeto, apoyado en el suelo.
static func build_halo(color: Color) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = HALO_RADIUS
	mesh.bottom_radius = HALO_RADIUS
	mesh.height = HALO_THICKNESS
	var material: StandardMaterial3D = _material(Color(color, HALO_ALPHA))
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = HALO_GLOW
	mesh.material = material
	var halo: MeshInstance3D = MeshInstance3D.new()
	halo.mesh = mesh
	halo.position.y = HALO_THICKNESS
	return halo


static func _build_ammo_crate(visual: Node3D) -> void:
	var brass: StandardMaterial3D = _material(BRASS_COLOR)
	brass.metallic = 0.85
	visual.add_child(_box(CRATE_SIZE, _material(OLIVE_COLOR)))
	var stripe: MeshInstance3D = _box(STRIPE_SIZE, brass)
	stripe.position.y = STRIPE_HEIGHT
	visual.add_child(stripe)
	for i: int in SHELL_COUNT:
		var mesh: CylinderMesh = CylinderMesh.new()
		mesh.top_radius = SHELL_RADIUS
		mesh.bottom_radius = SHELL_RADIUS
		mesh.height = SHELL_HEIGHT
		mesh.material = brass
		var shell: MeshInstance3D = MeshInstance3D.new()
		shell.mesh = mesh
		shell.position = Vector3((i - 1) * SHELL_SPACING, SHELL_Y, 0.0)
		visual.add_child(shell)


## Escala el modelo para que su lado más largo mida TARGET_SIZE y lo centra.
static func _fit_size(model: Node3D) -> void:
	var bounds: AABB = AABB()
	var found: bool = false
	for child: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node: MeshInstance3D = child as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var box: AABB = _transform_to(mesh_node, model) * mesh_node.mesh.get_aabb()
		bounds = box if not found else bounds.merge(box)
		found = true
	var longest: float = bounds.get_longest_axis_size()
	if not found or longest <= 0.0:
		return
	var factor: float = TARGET_SIZE / longest
	model.scale = Vector3.ONE * factor
	model.position = -bounds.get_center() * factor


## Transformación de node relativa a root (el árbol aún no está en escena).
static func _transform_to(node: Node3D, root: Node3D) -> Transform3D:
	var result: Transform3D = Transform3D.IDENTITY
	var current: Node = node
	while current != null and current != root:
		if current is Node3D:
			result = (current as Node3D).transform * result
		current = current.get_parent()
	return result


static func _material(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	return material


static func _box(size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var box: MeshInstance3D = MeshInstance3D.new()
	box.mesh = mesh
	return box
