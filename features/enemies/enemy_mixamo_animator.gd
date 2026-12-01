extends AnimationPlayer
## Sincroniza el arma (fusil o palo) con la mano derecha del esqueleto Mixamo
## de eliseo.glb en enemigos (armed y club), replicando el comportamiento de
## player_animator.gd y aplicando un tinte visual para distinguirlos del jugador.

const HAND_BONE: String = "mixamorig_RightHand"
## Desplazamiento del fusil respecto a la mano al apuntar (en ejes del enemigo).
const RIFLE_AIM_OFFSET: Vector3 = Vector3(0.0, 0.02, -0.16)
## Animaciones en las que el fusil sigue la rotación de la mano en vez del cuerpo.
const LOOSE_RIFLE_ANIMS: Array[String] = ["hit", "die"]

## Si es true sujeta el fusil (RifleWeapon); si es false, el palo (ClubWeapon).
@export var is_armed: bool = false
## Color que multiplica los materiales para no confundir al enemigo con el jugador.
@export var tint_color: Color = Color(0.55, 0.42, 0.38, 1.0)

var _hand_attach: BoneAttachment3D
var _weapon: Node3D
var _weapon_base_basis: Basis
var _enemy_root: Node3D


func _ready() -> void:
	var parent_model: Node = get_parent()
	if parent_model == null:
		return
	_enemy_root = parent_model.get_parent() as Node3D
	_tint_meshes(parent_model)
	_setup_hand_attachment(parent_model)


func _process(_delta: float) -> void:
	if not active or _hand_attach == null or _weapon == null or _enemy_root == null:
		return
	var hand_pos: Vector3 = _hand_attach.global_position
	var hand_basis: Basis = _hand_attach.global_basis.orthonormalized()
	if is_armed and not current_animation in LOOSE_RIFLE_ANIMS:
		# Apuntando: el fusil mira hacia donde mira el cuerpo, no la mano.
		var root_basis: Basis = _enemy_root.global_basis.orthonormalized()
		_weapon.global_position = hand_pos + root_basis * RIFLE_AIM_OFFSET
		_weapon.global_basis = root_basis * _weapon_base_basis
		return
	_weapon.global_position = hand_pos
	_weapon.global_basis = hand_basis * _weapon_base_basis


## Crea un BoneAttachment3D en la mano y guarda el arma que debe seguirla.
func _setup_hand_attachment(visual: Node) -> void:
	var sk_nodes: Array[Node] = visual.find_children("*", "Skeleton3D", true, false)
	if sk_nodes.is_empty():
		return
	var sk: Skeleton3D = sk_nodes[0] as Skeleton3D
	if sk.find_bone(HAND_BONE) == -1:
		return
	_hand_attach = BoneAttachment3D.new()
	_hand_attach.bone_name = HAND_BONE
	sk.add_child(_hand_attach)
	if _enemy_root == null:
		return
	var weapon_name: String = "RifleWeapon" if is_armed else "ClubWeapon"
	_weapon = _enemy_root.get_node_or_null(weapon_name) as Node3D
	if _weapon != null:
		_weapon_base_basis = _weapon.transform.basis


## Duplica cada material y lo tiñe con tint_color (no cambia el del jugador).
func _tint_meshes(visual: Node) -> void:
	for node: Node in visual.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for surf: int in mi.mesh.get_surface_count():
			var mat: Material = mi.get_active_material(surf)
			if mat is StandardMaterial3D:
				var dup: StandardMaterial3D = (
					(mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				)
				dup.albedo_color = dup.albedo_color * tint_color
				mi.set_surface_override_material(surf, dup)
