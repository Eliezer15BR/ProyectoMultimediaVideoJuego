extends AnimationPlayer
## Generador de animaciones procedurales en tiempo de carga para el esqueleto
## de Superhero_Male_FullBody.gltf (club y armed). Construye una librería con
## idle, walk, run, melee, shoot, hit y die compatibles con EnemyBase.

## Si es true (enemigo armado), mantiene los brazos apuntando al frente.
@export var aim_pose: bool = false

var _sk: Skeleton3D
var _sk_path: String = ""
var _g_rest: Array[Quaternion] = []
var _l_rest: Array[Quaternion] = []


func _ready() -> void:
	var parent_model: Node = get_parent()
	if parent_model == null:
		return
	var skeletons: Array[Node] = parent_model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	_sk = skeletons[0] as Skeleton3D
	_sk_path = str(parent_model.get_path_to(_sk))
	_cache_rests(parent_model)
	_build_library()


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
	lib.add_animation("run", _make_locomotion(0.55, 0.75, true))
	lib.add_animation("melee", _make_shoot() if aim_pose else _make_melee())
	lib.add_animation("shoot", _make_shoot())
	lib.add_animation("hit", _make_hit())
	lib.add_animation("die", _make_die())
	add_animation_library("", lib)


## Rota un hueso respecto a su reposo usando un eje en el espacio del modelo.
func _rot_bone(bone_name: String, axis: Vector3, angle_rad: float) -> Quaternion:
	return _rot_bone_q(bone_name, Quaternion(axis.normalized(), angle_rad))


func _rot_bone_q(bone_name: String, q_world: Quaternion) -> Quaternion:
	var idx: int = _sk.find_bone(bone_name)
	if idx == -1:
		return Quaternion.IDENTITY
	var g_inv: Quaternion = _g_rest[idx].inverse()
	return (_l_rest[idx] * g_inv * q_world * _g_rest[idx]).normalized()


## Lleva el brazo desde A-pose al costado del cuerpo.
## drop_z: cuánto bajar (1.42 ≈ brazos pegados al costado).
## fwd_y:  rotación hacia adelante/atrás (swing del brazo).
func _arm_pose(is_right: bool, drop_z: float, fwd_y: float) -> Quaternion:
	var s: float = 1.0 if is_right else -1.0
	# Primero bajamos el brazo con Z (eje de caída lateral), luego swing con Y.
	var q_drop: Quaternion = Quaternion(Vector3(0.0, 0.0, 1.0), s * drop_z)
	var q_fwd: Quaternion = Quaternion(Vector3(0.0, 1.0, 0.0), fwd_y)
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


func _apply_aim_arms(anim: Animation, t: float, recoil: float = 0.0) -> void:
	var drop: float = 0.35 - recoil
	_add_rot_key(anim, "upperarm_r", t, _rot_bone_q("upperarm_r", _arm_pose(true, drop, 1.35)))
	_add_rot_key(anim, "lowerarm_r", t, _rot_bone("lowerarm_r", Vector3.UP, 0.35))
	_add_rot_key(anim, "upperarm_l", t, _rot_bone_q("upperarm_l", _arm_pose(false, drop, 1.20)))
	_add_rot_key(anim, "lowerarm_l", t, _rot_bone("lowerarm_l", Vector3.UP, -0.75))


func _make_idle() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 1.6
	anim.loop_mode = Animation.LOOP_LINEAR
	for i: int in 3:
		var t: float = i * 0.8
		var sway: float = 0.04 if i == 1 else 0.0
		_add_rot_key(anim, "spine_01", t, _rot_bone("spine_01", Vector3.RIGHT, sway))
		if aim_pose:
			_apply_aim_arms(anim, t)
		else:
			# drop_z 1.45 → brazos completamente pegados al costado (A-pose corregida)
			_add_rot_key(anim, "upperarm_r", t, _rot_bone_q("upperarm_r", _arm_pose(true,  1.45, 0.18)))
			_add_rot_key(anim, "lowerarm_r", t, _rot_bone("lowerarm_r", Vector3.UP,  0.40))
			_add_rot_key(anim, "upperarm_l", t, _rot_bone_q("upperarm_l", _arm_pose(false, 1.45, 0.08)))
			_add_rot_key(anim, "lowerarm_l", t, _rot_bone("lowerarm_l", Vector3.UP, -0.20))
	return anim


func _make_locomotion(dur: float, stride: float, is_run: bool) -> Animation:
	var anim: Animation = Animation.new()
	anim.length = dur
	anim.loop_mode = Animation.LOOP_LINEAR
	var lean: float = 0.18 if is_run and not aim_pose else 0.05
	for step: int in 5:
		var t: float = (step / 4.0) * dur
		var phase: float = sin(step * PI * 0.5)
		_add_rot_key(anim, "spine_01", t, _rot_bone("spine_01", Vector3.RIGHT, lean))
		_add_rot_key(anim, "thigh_l", t, _rot_bone("thigh_l", Vector3.RIGHT, -phase * stride))
		_add_rot_key(anim, "thigh_r", t, _rot_bone("thigh_r", Vector3.RIGHT, phase * stride))
		_add_rot_key(anim, "calf_l", t, _rot_bone("calf_l", Vector3.RIGHT, maxf(0.0, phase) * 0.55))
		_add_rot_key(
			anim, "calf_r", t, _rot_bone("calf_r", Vector3.RIGHT, maxf(0.0, -phase) * 0.55)
		)
		if aim_pose:
			_apply_aim_arms(anim, t)
		else:
			# Brazos swingando al lado del cuerpo mientras camina/corre
			_add_rot_key(
				anim, "upperarm_l", t, _rot_bone_q("upperarm_l", _arm_pose(false, 1.42, phase * stride * 0.85))
			)
			_add_rot_key(anim, "lowerarm_l", t, _rot_bone("lowerarm_l", Vector3.UP, -0.30))
			_add_rot_key(
				anim, "upperarm_r", t, _rot_bone_q("upperarm_r", _arm_pose(true, 1.42, 0.22 - phase * 0.28))
			)
			_add_rot_key(anim, "lowerarm_r", t, _rot_bone("lowerarm_r", Vector3.UP, 0.45))
	return anim


func _make_melee() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.5
	# Alza el palo desde el costado, golpea hacia adelante y regresa.
	var keys: Array[Array] = [
		[0.0, 1.15, 0.25, 0.5, 0.0],
		[0.15, -0.35, 0.85, 0.3, -0.12],
		[0.32, 0.95, 1.35, 0.2, 0.25],
		[0.5, 1.15, 0.25, 0.5, 0.0],
	]
	for k: Array in keys:
		_add_rot_key(anim, "upperarm_r", k[0], _rot_bone_q("upperarm_r", _arm_pose(true, k[1], k[2])))
		_add_rot_key(anim, "lowerarm_r", k[0], _rot_bone("lowerarm_r", Vector3.UP, k[3]))
		_add_rot_key(anim, "spine_01", k[0], _rot_bone("spine_01", Vector3.RIGHT, k[4]))
	return anim


func _make_shoot() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.28
	_apply_aim_arms(anim, 0.0, 0.0)
	_apply_aim_arms(anim, 0.08, 0.22)
	_apply_aim_arms(anim, 0.28, 0.0)
	return anim


func _make_hit() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.3
	_add_rot_key(anim, "spine_01", 0.0, _rot_bone("spine_01", Vector3.RIGHT, 0.0))
	_add_rot_key(anim, "spine_01", 0.1, _rot_bone("spine_01", Vector3.RIGHT, -0.35))
	_add_rot_key(anim, "spine_01", 0.3, _rot_bone("spine_01", Vector3.RIGHT, 0.0))
	return anim


func _make_die() -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.80
	anim.loop_mode = Animation.LOOP_NONE
	# Caída natural hacia adelante: pelvis colapsa, rodillas se doblan, luego todo al suelo.
	# t=0.0: postura normal
	_add_rot_key(anim, "pelvis",   0.0,  _rot_bone("pelvis",   Vector3.RIGHT,  0.0))
	_add_rot_key(anim, "spine_01", 0.0,  _rot_bone("spine_01", Vector3.RIGHT,  0.0))
	_add_rot_key(anim, "spine_02", 0.0,  _rot_bone("spine_02", Vector3.RIGHT,  0.0))
	_add_rot_key(anim, "thigh_r",  0.0,  _rot_bone("thigh_r",  Vector3.RIGHT,  0.0))
	_add_rot_key(anim, "thigh_l",  0.0,  _rot_bone("thigh_l",  Vector3.RIGHT,  0.0))
	_add_rot_key(anim, "calf_r",   0.0,  _rot_bone("calf_r",   Vector3.RIGHT,  0.0))
	_add_rot_key(anim, "calf_l",   0.0,  _rot_bone("calf_l",   Vector3.RIGHT,  0.0))
	# t=0.25: empieza a doblarse (rodillas ceden, espalda se arquea)
	_add_rot_key(anim, "pelvis",   0.25, _rot_bone("pelvis",   Vector3.RIGHT, -0.55))
	_add_rot_key(anim, "spine_01", 0.25, _rot_bone("spine_01", Vector3.RIGHT, -0.35))
	_add_rot_key(anim, "thigh_r",  0.25, _rot_bone("thigh_r",  Vector3.RIGHT,  0.45))
	_add_rot_key(anim, "thigh_l",  0.25, _rot_bone("thigh_l",  Vector3.RIGHT,  0.45))
	_add_rot_key(anim, "calf_r",   0.25, _rot_bone("calf_r",   Vector3.RIGHT,  0.65))
	_add_rot_key(anim, "calf_l",   0.25, _rot_bone("calf_l",   Vector3.RIGHT,  0.65))
	# t=0.55: casi en el suelo (cuerpo ladeado)
	_add_rot_key(anim, "pelvis",   0.55, _rot_bone("pelvis",   Vector3.RIGHT, -1.20))
	_add_rot_key(anim, "spine_01", 0.55, _rot_bone("spine_01", Vector3.RIGHT, -0.60))
	_add_rot_key(anim, "spine_02", 0.55, _rot_bone("spine_02", Vector3.RIGHT, -0.30))
	_add_rot_key(anim, "thigh_r",  0.55, _rot_bone("thigh_r",  Vector3.RIGHT,  0.80))
	_add_rot_key(anim, "thigh_l",  0.55, _rot_bone("thigh_l",  Vector3.RIGHT,  0.80))
	_add_rot_key(anim, "calf_r",   0.55, _rot_bone("calf_r",   Vector3.RIGHT,  1.10))
	_add_rot_key(anim, "calf_l",   0.55, _rot_bone("calf_l",   Vector3.RIGHT,  1.10))
	# t=0.80: en el suelo (pose final)
	_add_rot_key(anim, "pelvis",   0.80, _rot_bone("pelvis",   Vector3.RIGHT, -1.55))
	_add_rot_key(anim, "spine_01", 0.80, _rot_bone("spine_01", Vector3.RIGHT, -0.75))
	_add_rot_key(anim, "spine_02", 0.80, _rot_bone("spine_02", Vector3.RIGHT, -0.40))
	_add_rot_key(anim, "thigh_r",  0.80, _rot_bone("thigh_r",  Vector3.RIGHT,  0.95))
	_add_rot_key(anim, "thigh_l",  0.80, _rot_bone("thigh_l",  Vector3.RIGHT,  0.95))
	_add_rot_key(anim, "calf_r",   0.80, _rot_bone("calf_r",   Vector3.RIGHT,  1.30))
	_add_rot_key(anim, "calf_l",   0.80, _rot_bone("calf_l",   Vector3.RIGHT,  1.30))
	return anim
