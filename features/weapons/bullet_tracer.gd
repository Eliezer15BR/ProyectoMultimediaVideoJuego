class_name BulletTracer
extends MeshInstance3D
## Efecto visual del disparo: una línea amarilla del cañón al impacto y un
## punto donde pegó. Dura un instante y se borra sola. No hace daño: el daño
## lo hace el raycast del fusil (que es invisible).

const COLOR: Color = Color(1.0, 0.85, 0.2)
const LIFETIME: float = 0.05
const IMPACT_RADIUS: float = 0.05


## Crea el efecto en "parent" (la escena) desde "from" hasta "to".
static func spawn(parent: Node, from: Vector3, to: Vector3) -> void:
	var tracer: BulletTracer = BulletTracer.new()
	parent.add_child(tracer)
	tracer.draw(from, to)


func draw(from: Vector3, to: Vector3) -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = COLOR
	var line: ImmediateMesh = ImmediateMesh.new()
	line.surface_begin(Mesh.PRIMITIVE_LINES, material)
	line.surface_add_vertex(from)
	line.surface_add_vertex(to)
	line.surface_end()
	mesh = line
	var impact: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = IMPACT_RADIUS
	sphere.height = IMPACT_RADIUS * 2.0
	sphere.material = material
	impact.mesh = sphere
	impact.position = to
	add_child(impact)
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)
