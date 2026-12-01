extends AnimationPlayer
## Sincroniza el arma (fusil o palo) con la mano derecha del esqueleto Mixamo
## de eliseo.glb en enemigos (armed y club), replicando el comportamiento de
## player_animator.gd y aplicando un tinte visual para distinguirlos del jugador.

@export var is_armed: bool = false
@export var tint_color: Color = Color(0.55, 0.42, 0.38, 1.0)

var _hand_attach: BoneAttachment3D
var _weapon: Node3D
var _weapon_base_basis: Basis
var _enemy_root: Node3D


func _ready() -> void:
	var visual: Node = get_parent()
	if visual == null:
		return
	_enemy_root = visual.get_parent() as Node3D
	_tint_meshes(visual)
	_setup_hand_attachment(visual)


func _process(_delta: float) -> void:
	if _hand_attach == null or _weapon == null or _enemy_root == null:
		return
	var hand_pos: Vector3 = _hand_attach.global_position
	var hand_basis: Basis = _hand_attach.global_basis.orthonormalized()
	if is_armed:
		if current_animation in ["hit", "die"]:
			_weapon.global_position = hand_pos
			_weapon.global_basis = hand_basis * _weapon_base_basis
		else:
			# Misma alineación que player_animator.gd: apunta al frente del enemigo.
			var root_basis: Basis = _enemy_root.global_basis.orthonormalized()
			_weapon.global_position = hand_pos + root_basis * Vector3(0.0, 0.02, -0.16)
			_weapon.global_basis = root_basis * _weapon_base_basis
	else:
		_weapon.global_position = hand_pos
		_weapon.global_basis = hand_basis * _weapon_base_basis


func _setup_hand_attachment(visual: Node) -> void:
	var sk_nodes: Array[Node] = visual.find_children("*", "Skeleton3D", true, false)
	if sk_nodes.is_empty():
		return
	var sk: Skeleton3D = sk_nodes[0] as Skeleton3D
	if sk.find_bone("mixamorig_RightHand") == -1:
		return
	_hand_attach = BoneAttachment3D.new()
	_hand_attach.bone_name = "mixamorig_RightHand"
	sk.add_child(_hand_attach)
	if _enemy_root == null:
		return
	var weapon_name: String = "RifleWeapon" if is_armed else "ClubWeapon"
	_weapon = _enemy_root.get_node_or_null(weapon_name) as Node3D
	if _weapon != null:
		_weapon_base_basis = _weapon.transform.basis


func _tint_meshes(visual: Node) -> void:
	for node: Node in visual.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for surf: int in mi.mesh.get_surface_count():
			var mat: Material = mi.get_active_material(surf)
			if mat is StandardMaterial3D:
				var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.albedo_color = dup.albedo_color * tint_color
				mi.set_surface_override_material(surf, dup)
