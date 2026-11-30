extends Area3D
## Objeto recogible (botiquín, balas o escudo). Capa 5 (pickups), detecta
## al jugador (capa 2). Usa modelos 3D reales para botiquín y chaleco, más un
## brillo suave del color correspondiente para distinguirlos en el mapa.

const MODELS: Dictionary = {
	PickupStats.Kind.HEALTH: "res://assets/inventario_assets/pickups/first_aid_kit.glb",
	PickupStats.Kind.ARMOR: "res://assets/inventario_assets/pickups/tactical_armor_vest.glb",
}
const COLORS: Dictionary = {
	PickupStats.Kind.HEALTH: Color(0.2, 1.0, 0.35),
	PickupStats.Kind.AMMO: Color(0.95, 0.8, 0.2),
	PickupStats.Kind.ARMOR: Color(0.25, 0.55, 1.0),
}
const TARGET_SIZE: float = 0.58
const SPIN_SPEED: float = 1.5
const BOB_AMPLITUDE: float = 0.08
const BOB_SPEED: float = 2.4

@export var stats: PickupStats

var _player: Node3D = null
var _time: float = 0.0
var _base_y: float = 0.0

@onready var _visual: Node3D = $Visual
@onready var _glow: OmniLight3D = $GlowLight
@onready var _prompt: Label3D = $Prompt


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_prompt.visible = false
	_base_y = _visual.position.y
	if stats != null:
		_setup_visual()


func _process(delta: float) -> void:
	_time += delta
	_visual.rotate_y(SPIN_SPEED * delta)
	_visual.position.y = _base_y + sin(_time * BOB_SPEED) * BOB_AMPLITUDE


func _unhandled_input(event: InputEvent) -> void:
	if _player != null and event.is_action_pressed("interact"):
		try_collect()


## El jugador decide si le sirve: si devuelve true, el objeto desaparece.
func try_collect() -> void:
	if _player != null and _player.collect(stats):
		queue_free()


func _setup_visual() -> void:
	var color: Color = COLORS.get(stats.kind, Color.WHITE)
	_glow.light_color = color
	_add_base_halo(color)
	var model_path: String = MODELS.get(stats.kind, "")
	if model_path != "" and ResourceLoader.exists(model_path):
		var inst: Node3D = (load(model_path) as PackedScene).instantiate() as Node3D
		_visual.add_child(inst)
		_normalize_size(inst)
		return
	if stats.kind == PickupStats.Kind.AMMO:
		_build_ammo_model()
		return
	var fallback := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.36, 0.26, 0.36)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	box.material = mat
	fallback.mesh = box
	_visual.add_child(fallback)


## Caja militar verde-oliva con franja amarilla y 3 cartuchos dorados arriba.
func _build_ammo_model() -> void:
	var olive := StandardMaterial3D.new()
	olive.albedo_color = Color(0.22, 0.30, 0.16)
	olive.roughness = 0.7
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.95, 0.78, 0.22)
	brass.metallic = 0.85
	brass.roughness = 0.28
	var crate := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.42, 0.24, 0.28)
	box.material = olive
	crate.mesh = box
	_visual.add_child(crate)
	var stripe := MeshInstance3D.new()
	var s_box := BoxMesh.new()
	s_box.size = Vector3(0.43, 0.05, 0.29)
	s_box.material = brass
	stripe.mesh = s_box
	stripe.position = Vector3(0, 0.02, 0)
	_visual.add_child(stripe)
	for i: int in 3:
		var shell := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.028
		cyl.bottom_radius = 0.032
		cyl.height = 0.16
		cyl.material = brass
		shell.mesh = cyl
		shell.position = Vector3((i - 1) * 0.09, 0.18, 0)
		_visual.add_child(shell)


## Aro emisivo sutil en el suelo para destacar el botiquín/chaleco/munición.
func _add_base_halo(color: Color) -> void:
	var halo := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.46
	cyl.height = 0.02
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(color.r, color.g, color.b, 0.38)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.4
	cyl.material = mat
	halo.mesh = cyl
	halo.position = Vector3(0, 0.02, 0)
	add_child(halo)


func _normalize_size(node: Node3D) -> void:
	var total := AABB()
	var has_mesh := false
	for child: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi.mesh != null:
			var b: AABB = _relative_xform(mi, node) * mi.mesh.get_aabb()
			total = b if not has_mesh else total.merge(b)
			has_mesh = true
	if not has_mesh:
		return
	var max_dim: float = maxf(total.size.x, maxf(total.size.y, total.size.z))
	if max_dim > 0.001:
		var factor: float = TARGET_SIZE / max_dim
		node.scale = Vector3.ONE * factor
		node.position = -total.get_center() * factor


func _relative_xform(node: Node3D, root: Node3D) -> Transform3D:
	var xform: Transform3D = Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != root:
		if cur is Node3D:
			xform = (cur as Node3D).transform * xform
		cur = cur.get_parent()
	return xform


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player = body
		_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
		_prompt.visible = false
