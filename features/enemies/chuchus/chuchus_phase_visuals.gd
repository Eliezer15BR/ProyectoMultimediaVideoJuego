class_name ChuchusPhaseVisuals
extends RefCounted
## Indicadores visuales de fase sobre ChuChus: escudo en Fase 2 y aura rojiza en Fase 3.
## Separado de la lógica para mantener ChuchusPhases limpio y fácil de ajustar.

const AURA_NODE_NAME: String = "PhaseAura"


## Muestra el escudo de Fase 2, el aura rojiza de Fase 3, o limpia el efecto (fase 0 o 1).
static func set_phase_aura(boss: Node3D, phase: int) -> void:
	if boss == null:
		return
	var existing: Node = boss.get_node_or_null(AURA_NODE_NAME)
	if existing != null:
		existing.queue_free()
	if phase == 2:
		boss.add_child(_make_aura(1.15, 2.9, Color(0.25, 0.85, 1.0, 0.28)))
	elif phase == 3:
		boss.add_child(_make_aura(1.05, 2.7, Color(1.0, 0.2, 0.1, 0.18)))


static func _make_aura(radius: float, height: float, color: Color) -> MeshInstance3D:
	var aura: MeshInstance3D = MeshInstance3D.new()
	aura.name = AURA_NODE_NAME
	aura.position = Vector3(0.0, height * 0.48, 0.0)
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mesh: CapsuleMesh = CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = Color(color.r, color.g, color.b)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	aura.mesh = mesh
	return aura
