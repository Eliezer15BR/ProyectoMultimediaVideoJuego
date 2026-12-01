extends AnimationPlayer
## Generador de animaciones procedurales para Superhero_Male_FullBody.gltf.
## Construye idle, walk, run, melee, shoot, hit y die en tiempo de carga.
## Funciona para enemigos con palo (aim_pose=false) y armados (aim_pose=true).

## Si es true (enemigo armado), mantiene los brazos en postura de apuntado.
@export var aim_pose: bool = false

var _sk: Skeleton3D
var _sk_path: String = ""
var _g_rest: Array[Quaternion] = []
var _l_rest: Array[Quaternion] = []
var _hand_attach: BoneAttachment3D
var _weapon: Node3D
var _weapon_base_basis: Basis
var _enemy_root: Node3D


func _ready() -> void:
	var parent_model: Node = get_parent()
	if parent_model == null:
		return
	_enemy_root = parent_model.get_parent() as Node3D
	var skeletons: Array[Node] = parent_model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	_sk = skeletons[0] as Skeleton3D
	_sk_path = str(parent_model.get_path_to(_sk))
	_cache_rests(parent_model)
	_build_library()
	_setup_hand_attachment()
	animation_started.connect(_on_animation_started)


func _process(_delta: float) -> void:
	if _hand_attach == null or _weapon == null or _enemy_root == null:
		return
	if current_animation == "die":
		return
	var hand_pos: Vector3 = _hand_attach.global_position
	var hand_basis: Basis = _hand_attach.global_basis.orthonormalized()
	if aim_pose:
		var root_basis: Basis = _enemy_root.global_basis.orthonormalized()
		_weapon.global_position = hand_pos + root_basis * Vector3(0.0, 0.02, -0.18)
		_weapon.global_basis = root_basis * _weapon_base_basis
	else:
		_weapon.global_position = hand_pos
		_weapon.global_basis = hand_basis * _weapon_base_basis


func _setup_hand_attachment() -> void:
	if _sk == null or _sk.find_bone("hand_r") == -1 or _enemy_root == null:
		return
	_hand_attach = BoneAttachment3D.new()
	_hand_attach.bone_name = "hand_r"
	_sk.add_child(_hand_attach)
	var weapon_name: String = "RifleWeapon" if aim_pose else "ClubWeapon"
	_weapon = _enemy_root.get_node_or_null(weapon_name) as Node3D
	if _weapon != null:
		_weapon_base_basis = _weapon.transform.basis


func _on_animation_started(anim_name: StringName) -> void:
	if anim_name != &"die":
		return
	var enemy_root: Node = get_parent().get_parent() if get_parent() != null else null
	if enemy_root == null:
		return
	for weapon_name: String in ["ClubWeapon", "RifleWeapon"]:
		var weapon: Node3D = enemy_root.get_node_or_null(weapon_name) as Node3D
		if weapon != null:
			var tw: Tween = create_tween().set_parallel(true)
			tw.tween_property(weapon, "position:y", 0.08, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(weapon, "rotation_degrees:x", 85.0, 0.45)
			tw.tween_property(weapon, "rotation_degrees:z", 35.0, 0.45)


## Precalcula la orientación global y local de reposo de cada hueso.
func _cache_rests(model_root: Node) -> void:
	var count: int = _sk.get_bone_count()
	_g_rest.resize(count)
	_l_rest.resize(count)
	var parent_node: Node3D = _sk.get_parent() as Node3D
	var root_rot: Quaternion = Quaternion.IDENTITY
	if parent_node != null and parent_node != model_root:
		root_rot = parent_node.transform.basis.get_rotation_quaternion()
	for i: int in count:
		var local_q: Quaternion = _sk.get_bone_rest(i).basis.get_rotation_quaternion()
		_l_rest[i] = local_q
		var p: int = _sk.get_bone_parent(i)
		var p_rot: Quaternion = root_rot if p == -1 else _g_rest[p]
		_g_rest[i] = (p_rot * local_q).normalized()


func _build_library() -> void:
	var lib: AnimationLibrary = AnimationLibrary.new()
	lib.add_animation("idle", _make_idle())
	lib.add_animation("walk", _make_locomotion(0.9, 0.45, false))
	lib.add_animation("run",  _make_run())
	lib.add_animation("melee", _make_shoot() if aim_pose else _make_melee())
	lib.add_animation("shoot", _make_shoot())
	lib.add_animation("hit",  _make_hit())
	lib.add_animation("die",  _make_die())
	add_animation_library("", lib)


# ---------------------------------------------------------------------------
# Helpers de rotación de huesos
# ---------------------------------------------------------------------------

## Rota un hueso respecto a su reposo usando eje+ángulo en espacio del modelo.
func _rot_bone(bone_name: String, axis: Vector3, angle_rad: float) -> Quaternion:
	return _rot_bone_q(bone_name, Quaternion(axis.normalized(), angle_rad))


func _rot_bone_q(bone_name: String, q_world: Quaternion) -> Quaternion:
	var idx: int = _sk.find_bone(bone_name)
	if idx == -1:
		return Quaternion.IDENTITY
	var g_inv: Quaternion = _g_rest[idx].inverse()
	return (_l_rest[idx] * g_inv * q_world * _g_rest[idx]).normalized()


## Lleva el brazo desde A-pose al costado del cuerpo.
## drop_z ≈ 1.45 → brazos completamente pegados al costado.
## fwd_y → swing hacia adelante/atrás.
func _arm_pose(is_right: bool, drop_z: float, fwd_y: float) -> Quaternion:
	var s: float = 1.0 if is_right else -1.0
	var q_drop: Quaternion = Quaternion(Vector3(0.0, 0.0, 1.0), s * drop_z)
	var q_fwd:  Quaternion = Quaternion(Vector3(0.0, 1.0, 0.0), fwd_y)
	return q_fwd * q_drop


func _add_rot_key(anim: Animation, bone: String, time: float, q: Quaternion) -> void:
	if _sk.find_bone(bone) == -1:
		return
	var track_path: String = "%s:%s" % [_sk_path, bone]
	var t: int = anim.find_track(track_path, Animation.TYPE_ROTATION_3D)
	if t == -1:
		t = anim.add_track(Animation.TYPE_ROTATION_3D)
		anim.track_set_path(t, track_path)
	anim.rotation_track_insert_key(t, time, q)


func _add_pos_key(anim: Animation, node_path: String, time: float, pos: Vector3) -> void:
	var t: int = anim.find_track(node_path, Animation.TYPE_POSITION_3D)
	if t == -1:
		t = anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(t, node_path)
	anim.position_track_insert_key(t, time, pos)


# ---------------------------------------------------------------------------
# Postura de apuntado mejorada — brazos levantados al frente sujetando el arma
# ---------------------------------------------------------------------------
## Aplica la postura de apuntado con ambos brazos.
## recoil: retroceso extra en el brazo derecho (disparo).
func _apply_aim_arms(anim: Animation, t: float, recoil: float = 0.0) -> void:
	# Brazo derecho: eleva al frente apuntando, codo doblado
	_add_rot_key(anim, "upperarm_r", t,
		_rot_bone_q("upperarm_r", _aim_arm_pose(true, recoil)))
	_add_rot_key(anim, "lowerarm_r", t,
		_rot_bone("lowerarm_r", Vector3.RIGHT, -0.30 - recoil * 0.4))
	# Brazo izquierdo: soporte del arma, ligeramente más cerrado
	_add_rot_key(anim, "upperarm_l", t,
		_rot_bone_q("upperarm_l", _aim_arm_pose(false, 0.0)))
	_add_rot_key(anim, "lowerarm_l", t,
		_rot_bone("lowerarm_l", Vector3.RIGHT, -0.55))
	# Inclinar levemente la columna hacia adelante en postura de combate
	_add_rot_key(anim, "spine_01", t, _rot_bone("spine_01", Vector3.RIGHT, 0.08))
	_add_rot_key(anim, "spine_02", t, _rot_bone("spine_02", Vector3.RIGHT, 0.06))


## Quaternion de postura de apuntado para un brazo.
## Levanta el upperarm hacia adelante (Y) y lo alinea al frente (Z mínimo).
func _aim_arm_pose(is_right: bool, recoil: float) -> Quaternion:
	var s: float = 1.0 if is_right else -1.0
	# Levantar el brazo hacia el frente: drop_z pequeño (casi horizontal),
	# fwd_y grande (hacia adelante del cuerpo).
	var drop_z: float = 0.28 + recoil * 0.18    # cuánto baja del horizontal
	var fwd_y:  float = s * (1.30 if is_right else 1.15)  # hacia el eje central
	var q_drop: Quaternion = Quaternion(Vector3(0.0, 0.0, 1.0), s * drop_z)
	var q_fwd:  Quaternion = Quaternion(Vector3(0.0, 1.0, 0.0), fwd_y)
	# Rotación adicional X para elevar el brazo hacia adelante
	var q_up: Quaternion = Quaternion(Vector3(1.0, 0.0, 0.0), -0.70)
	return q_up * q_fwd * q_drop


# ---------------------------------------------------------------------------
# Animaciones
# ---------------------------------------------------------------------------

func _make_idle() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 1.6
	anim.loop_mode = Animation.LOOP_LINEAR
	for i: int in 3:
		var t: float = i * 0.8
		var sway: float = 0.04 if i == 1 else 0.0
		if aim_pose:
			_apply_aim_arms(anim, t)
			# Leve balanceo de peso (caderas) mientras está quieto apuntando
			_add_rot_key(anim, "pelvis", t,
				_rot_bone("pelvis", Vector3.UP, sway * 0.5))
		else:
			_add_rot_key(anim, "spine_01", t, _rot_bone("spine_01", Vector3.RIGHT, sway))
			# drop_z 1.45 → brazos completamente pegados al costado
			_add_rot_key(anim, "upperarm_r", t,
				_rot_bone_q("upperarm_r", _arm_pose(true,  1.45, 0.18)))
			_add_rot_key(anim, "lowerarm_r", t,
				_rot_bone("lowerarm_r", Vector3.UP, 0.40))
			_add_rot_key(anim, "upperarm_l", t,
				_rot_bone_q("upperarm_l", _arm_pose(false, 1.45, 0.08)))
			_add_rot_key(anim, "lowerarm_l", t,
				_rot_bone("lowerarm_l", Vector3.UP, -0.20))
	return anim


## Caminar: piernas y brazos correctos para ambos tipos de enemigo.
func _make_locomotion(dur: float, stride: float, _is_run: bool) -> Animation:
	var anim: Animation = Animation.new()
	anim.length = dur
	anim.loop_mode = Animation.LOOP_LINEAR
	var lean: float = 0.05
	for step: int in 5:
		var t: float = (step / 4.0) * dur
		var phase: float = sin(step * PI * 0.5)
		_add_rot_key(anim, "thigh_l", t, _rot_bone("thigh_l", Vector3.RIGHT, -phase * stride))
		_add_rot_key(anim, "thigh_r", t, _rot_bone("thigh_r", Vector3.RIGHT,  phase * stride))
		_add_rot_key(anim, "calf_l",  t, _rot_bone("calf_l",  Vector3.RIGHT, maxf(0.0,  phase) * 0.55))
		_add_rot_key(anim, "calf_r",  t, _rot_bone("calf_r",  Vector3.RIGHT, maxf(0.0, -phase) * 0.55))
		if aim_pose:
			# Mientras camina apuntando: mantiene postura de aim y balancea caderas
			_apply_aim_arms(anim, t)
			_add_rot_key(anim, "pelvis", t,
				_rot_bone("pelvis", Vector3.UP, phase * 0.06))
		else:
			_add_rot_key(anim, "spine_01", t, _rot_bone("spine_01", Vector3.RIGHT, lean))
			_add_rot_key(anim, "upperarm_l", t,
				_rot_bone_q("upperarm_l", _arm_pose(false, 1.42, phase * stride * 0.85)))
			_add_rot_key(anim, "lowerarm_l", t,
				_rot_bone("lowerarm_l", Vector3.UP, -0.30))
			_add_rot_key(anim, "upperarm_r", t,
				_rot_bone_q("upperarm_r", _arm_pose(true, 1.42, 0.22 - phase * 0.28)))
			_add_rot_key(anim, "lowerarm_r", t,
				_rot_bone("lowerarm_r", Vector3.UP, 0.45))
	return anim


## Correr: igual que walk pero más rápido, con lean y stride mayores.
## Los armados corren mientras siguen apuntando (postura táctica).
func _make_run() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.52
	anim.loop_mode = Animation.LOOP_LINEAR
	var stride: float = 0.80
	for step: int in 5:
		var t: float = (step / 4.0) * anim.length
		var phase: float = sin(step * PI * 0.5)
		_add_rot_key(anim, "thigh_l", t, _rot_bone("thigh_l", Vector3.RIGHT, -phase * stride))
		_add_rot_key(anim, "thigh_r", t, _rot_bone("thigh_r", Vector3.RIGHT,  phase * stride))
		_add_rot_key(anim, "calf_l",  t, _rot_bone("calf_l",  Vector3.RIGHT, maxf(0.0,  phase) * 0.75))
		_add_rot_key(anim, "calf_r",  t, _rot_bone("calf_r",  Vector3.RIGHT, maxf(0.0, -phase) * 0.75))
		if aim_pose:
			# Al correr armado: postura táctica inclinada, brazos con arma
			_apply_aim_arms(anim, t)
			# Lean de torso hacia adelante al correr
			_add_rot_key(anim, "spine_01", t,
				_rot_bone("spine_01", Vector3.RIGHT, 0.22))
			_add_rot_key(anim, "spine_02", t,
				_rot_bone("spine_02", Vector3.RIGHT, 0.14))
			# Balanceo de cadera mientras corre
			_add_rot_key(anim, "pelvis", t,
				_rot_bone("pelvis", Vector3.UP, phase * 0.08))
		else:
			_add_rot_key(anim, "spine_01", t,
				_rot_bone("spine_01", Vector3.RIGHT, 0.20))
			# Braceo pronunciado al correr
			_add_rot_key(anim, "upperarm_l", t,
				_rot_bone_q("upperarm_l", _arm_pose(false, 1.35, phase * stride * 1.1)))
			_add_rot_key(anim, "lowerarm_l", t,
				_rot_bone("lowerarm_l", Vector3.UP, -0.55 + phase * 0.25))
			_add_rot_key(anim, "upperarm_r", t,
				_rot_bone_q("upperarm_r", _arm_pose(true, 1.35, 0.30 - phase * 0.45)))
			_add_rot_key(anim, "lowerarm_r", t,
				_rot_bone("lowerarm_r", Vector3.UP, 0.60 - phase * 0.25))
	return anim


func _make_melee() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.5
	# Alza el palo desde el costado, golpea hacia adelante y regresa.
	# [tiempo, drop_z, fwd_y, lowerarm_bend, spine_lean]
	var keys: Array[Array] = [
		[0.00, 1.45, 0.18, 0.40,  0.00],
		[0.12, 0.60, 0.80, 0.25, -0.10],
		[0.28, -0.20, 1.40, 0.15,  0.22],
		[0.40, 0.90, 1.20, 0.30,  0.18],
		[0.50, 1.45, 0.18, 0.40,  0.00],
	]
	for k: Array in keys:
		_add_rot_key(anim, "upperarm_r", k[0],
			_rot_bone_q("upperarm_r", _arm_pose(true, k[1], k[2])))
		_add_rot_key(anim, "lowerarm_r", k[0],
			_rot_bone("lowerarm_r", Vector3.UP, k[3]))
		_add_rot_key(anim, "spine_01",   k[0],
			_rot_bone("spine_01", Vector3.RIGHT, k[4]))
	return anim


## Disparar: brazo derecho da recoil, luego vuelve.
func _make_shoot() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.35
	anim.loop_mode = Animation.LOOP_NONE
	# Pose de apuntado normal
	_apply_aim_arms(anim, 0.00, 0.00)
	# Recoil al disparar (brazo sube un poco)
	_apply_aim_arms(anim, 0.07, 0.30)
	# Vuelve a postura normal
	_apply_aim_arms(anim, 0.20, 0.08)
	_apply_aim_arms(anim, 0.35, 0.00)
	return anim


func _make_hit() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.30
	anim.loop_mode = Animation.LOOP_NONE
	_add_rot_key(anim, "spine_01", 0.00, _rot_bone("spine_01", Vector3.RIGHT,  0.00))
	_add_rot_key(anim, "spine_01", 0.10, _rot_bone("spine_01", Vector3.RIGHT, -0.38))
	_add_rot_key(anim, "spine_01", 0.30, _rot_bone("spine_01", Vector3.RIGHT,  0.00))
	return anim


## Caída natural hacia adelante/costado con descenso real al suelo.
## 4 fases: de pie → rodillas ceden → desplome frontal → tendido en el suelo.
func _make_die() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.85
	anim.loop_mode = Animation.LOOP_NONE

	# t = 0.00 : de pie
	_add_pos_key(anim, ".", 0.00, Vector3.ZERO)
	_add_rot_key(anim, "pelvis",   0.00, _rot_bone("pelvis",   Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "spine_01", 0.00, _rot_bone("spine_01", Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "spine_02", 0.00, _rot_bone("spine_02", Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "head",     0.00, _rot_bone("head",     Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "thigh_r",  0.00, _rot_bone("thigh_r",  Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "thigh_l",  0.00, _rot_bone("thigh_l",  Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "calf_r",   0.00, _rot_bone("calf_r",   Vector3.RIGHT, 0.00))
	_add_rot_key(anim, "calf_l",   0.00, _rot_bone("calf_l",   Vector3.RIGHT, 0.00))
	if aim_pose:
		_add_rot_key(anim, "upperarm_r", 0.00, _rot_bone_q("upperarm_r", _aim_arm_pose(true, 0.0)))
		_add_rot_key(anim, "upperarm_l", 0.00, _rot_bone_q("upperarm_l", _aim_arm_pose(false, 0.0)))

	# t = 0.22 : impacto y rodillas ceden hacia abajo
	_add_pos_key(anim, ".", 0.22, Vector3(0.0, -0.34, -0.05))
	var q_pelvis_1: Quaternion = Quaternion(Vector3.UP, 0.12) * Quaternion(Vector3.RIGHT, 0.28)
	_add_rot_key(anim, "pelvis",   0.22, _rot_bone_q("pelvis", q_pelvis_1))
	_add_rot_key(anim, "spine_01", 0.22, _rot_bone("spine_01", Vector3.RIGHT,  0.38))
	_add_rot_key(anim, "spine_02", 0.22, _rot_bone("spine_02", Vector3.RIGHT,  0.25))
	_add_rot_key(anim, "head",     0.22, _rot_bone("head",     Vector3.RIGHT,  0.30))
	_add_rot_key(anim, "thigh_r",  0.22, _rot_bone("thigh_r",  Vector3.RIGHT, -0.78))
	_add_rot_key(anim, "thigh_l",  0.22, _rot_bone("thigh_l",  Vector3.RIGHT, -0.68))
	_add_rot_key(anim, "calf_r",   0.22, _rot_bone("calf_r",   Vector3.RIGHT,  1.40))
	_add_rot_key(anim, "calf_l",   0.22, _rot_bone("calf_l",   Vector3.RIGHT,  1.25))
	_add_rot_key(anim, "upperarm_r", 0.22, _rot_bone_q("upperarm_r", _arm_pose(true,  1.05, 0.45)))
	_add_rot_key(anim, "upperarm_l", 0.22, _rot_bone_q("upperarm_l", _arm_pose(false, 1.05, 0.35)))

	# t = 0.52 : desplome hacia adelante y levemente de lado
	_add_pos_key(anim, ".", 0.52, Vector3(0.0, -0.68, -0.14))
	var q_pelvis_2: Quaternion = Quaternion(Vector3.FORWARD, 0.25) * Quaternion(Vector3.RIGHT, 1.08)
	_add_rot_key(anim, "pelvis",   0.52, _rot_bone_q("pelvis", q_pelvis_2))
	_add_rot_key(anim, "spine_01", 0.52, _rot_bone("spine_01", Vector3.RIGHT,  0.22))
	_add_rot_key(anim, "spine_02", 0.52, _rot_bone("spine_02", Vector3.RIGHT,  0.12))
	_add_rot_key(anim, "head",     0.52, _rot_bone("head",     Vector3.RIGHT, -0.10))
	_add_rot_key(anim, "thigh_r",  0.52, _rot_bone("thigh_r",  Vector3.RIGHT, -0.35))
	_add_rot_key(anim, "thigh_l",  0.52, _rot_bone("thigh_l",  Vector3.RIGHT, -0.50))
	_add_rot_key(anim, "calf_r",   0.52, _rot_bone("calf_r",   Vector3.RIGHT,  0.55))
	_add_rot_key(anim, "calf_l",   0.52, _rot_bone("calf_l",   Vector3.RIGHT,  0.85))
	_add_rot_key(anim, "upperarm_r", 0.52, _rot_bone_q("upperarm_r", _arm_pose(true,  1.25, 0.75)))
	_add_rot_key(anim, "upperarm_l", 0.52, _rot_bone_q("upperarm_l", _arm_pose(false, 1.25, 0.55)))

	# t = 0.85 : tendido en el suelo
	_add_pos_key(anim, ".", 0.85, Vector3(0.0, -0.82, -0.20))
	var q_pelvis_3: Quaternion = Quaternion(Vector3.FORWARD, 0.22) * Quaternion(Vector3.RIGHT, 1.48)
	_add_rot_key(anim, "pelvis",   0.85, _rot_bone_q("pelvis", q_pelvis_3))
	_add_rot_key(anim, "spine_01", 0.85, _rot_bone("spine_01", Vector3.RIGHT,  0.08))
	_add_rot_key(anim, "spine_02", 0.85, _rot_bone("spine_02", Vector3.RIGHT,  0.05))
	_add_rot_key(anim, "head",     0.85, _rot_bone("head",     Vector3.RIGHT, -0.22))
	_add_rot_key(anim, "thigh_r",  0.85, _rot_bone("thigh_r",  Vector3.RIGHT, -0.10))
	_add_rot_key(anim, "thigh_l",  0.85, _rot_bone("thigh_l",  Vector3.RIGHT, -0.22))
	_add_rot_key(anim, "calf_r",   0.85, _rot_bone("calf_r",   Vector3.RIGHT,  0.15))
	_add_rot_key(anim, "calf_l",   0.85, _rot_bone("calf_l",   Vector3.RIGHT,  0.35))
	_add_rot_key(anim, "upperarm_r", 0.85, _rot_bone_q("upperarm_r", _arm_pose(true,  1.38, 0.55)))
	_add_rot_key(anim, "upperarm_l", 0.85, _rot_bone_q("upperarm_l", _arm_pose(false, 1.38, 0.35)))
	return anim
