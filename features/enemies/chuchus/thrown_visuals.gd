class_name ThrownVisuals
extends RefCounted
## Placeholders visuales para los objetos lanzados por ChuChus y la explosión de la molotov.
## Separado de ThrownObject para reemplazar fácilmente por modelos .glb sin tocar la lógica.

const KIND_MOLOTOV: int = 0
const KIND_CRATE: int = 1


## Asigna forma y color placeholder al nodo Visual según el tipo (0=molotov, 1=caja, 2=lata).
static func apply_mesh(target: MeshInstance3D, kind: int) -> void:
	match kind:
		KIND_MOLOTOV:
			var bottle: CylinderMesh = CylinderMesh.new()
			bottle.top_radius = 0.08
			bottle.bottom_radius = 0.14
			bottle.height = 0.42
			bottle.material = make_material(Color(1.0, 0.3, 0.05), true)
			target.mesh = bottle
		KIND_CRATE:
			var crate: BoxMesh = BoxMesh.new()
			crate.size = Vector3(0.55, 0.55, 0.55)
			crate.material = make_material(Color(0.55, 0.35, 0.18), false)
			target.mesh = crate
		_:
			var can: CylinderMesh = CylinderMesh.new()
			can.top_radius = 0.12
			can.bottom_radius = 0.12
			can.height = 0.28
			can.material = make_material(Color(0.75, 0.78, 0.82), false)
			target.mesh = can


static func make_material(color: Color, glowing: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	if glowing:
		mat.emission_enabled = true
		mat.emission = color
	return mat


## Muestra una esfera naranja expansiva del radio de la molotov y devuelve su Tween.
static func play_blast(parent: Node3D, radius: float, duration: float) -> Tween:
	var blast: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	var mat: StandardMaterial3D = make_material(Color(1.0, 0.35, 0.05, 0.45), true)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sphere.material = mat
	blast.mesh = sphere
	blast.scale = Vector3.ONE * 0.15
	parent.add_child(blast)
	var tween: Tween = parent.create_tween().set_parallel(true)
	tween.tween_property(blast, "scale", Vector3.ONE, duration)
	tween.tween_property(mat, "albedo_color:a", 0.0, duration)
	return tween
