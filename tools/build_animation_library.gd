extends SceneTree
## HERRAMIENTA DEL EDITOR (no se usa en el juego). Crea la librería de
## animaciones de cada personaje (assets/animations/libraries/<nombre>.tres)
## con los nombres del contrato, a partir de los .fbx de Mixamo.
## El mapeo sale de assets/animations/assets_guia.md, sección 4.
## Uso (todos):  godot --headless --path . -s tools/build_animation_library.gd
## Uno solo:     ... -s tools/build_animation_library.gd -- eliseo

const ANIMS: String = "res://assets/animations/"
## Clip de referencia para medir la altura de la cadera de pie.
const REFERENCE_FBX: String = "rifle/Rifle_Idle.fbx"
const FOOT_BONES: Array[String] = ["mixamorig_LeftToeBase", "mixamorig_RightToeBase"]
const LOOP: Array[String] = ["idle", "walk", "run"]

## personaje -> { nombre del contrato -> archivo .fbx }
const CHARACTERS: Dictionary = {
	"eliseo":
	{
		"idle": "rifle/Rifle_Idle.fbx",
		"walk": "rifle/Rifle_Walk.fbx",
		"run": "rifle/Rifle_Run.fbx",
		"shoot": "rifle/Firing_Rifle.fbx",
		"melee": "melee/Punching.fbx",
		"hit": "reactions_deaths/Hit_Reaction.fbx",
		"die": "reactions_deaths/Death.fbx",
		"jump": "rifle/Rifle_Jump.fbx",
		"reload": "rifle/Reload.fbx",
		"reload_still": "rifle/Reloading.fbx",
	},
	## Enemigo con palo y armado (farmer.glb). Mismos clips que eliseo.
	"farmer":
	{
		"idle": "rifle/Rifle_Idle.fbx",
		"walk": "rifle/Rifle_Walk.fbx",
		"run": "rifle/Rifle_Run.fbx",
		"shoot": "rifle/Firing_Rifle.fbx",
		"melee": "melee/Punching.fbx",
		"hit": "reactions_deaths/Hit_Reaction.fbx",
		"die": "reactions_deaths/Death.fbx",
		"jump": "rifle/Rifle_Jump.fbx",
		"reload": "rifle/Reload.fbx",
		"reload_still": "rifle/Reloading.fbx",
	},
	"monkey":
	{
		"idle": "locomotion/Mutant_Idle.fbx",
		"walk": "locomotion/Fast_Run.fbx",
		"run": "locomotion/Fast_Run.fbx",
		"melee": "melee/Stabbing.fbx",
		"hit": "reactions_deaths/Standing_React_Large_From_Front.fbx",
		"die": "reactions_deaths/Flying_Back_Death.fbx",
	},
	"leojobs":
	{
		"idle": "locomotion/Mutant_Idle.fbx",
		"walk": "locomotion/Mutant_Run.fbx",
		"run": "locomotion/Mutant_Run.fbx",
		"melee": "melee/Mutant_Punch.fbx",
		"hit": "reactions_deaths/Standing_React_Large_From_Front.fbx",
		"die": "reactions_deaths/Mutant_Dying.fbx",
	},
	"chuchus":
	{
		"idle": "locomotion/Orc_Idle.fbx",
		"walk": "locomotion/Running_1.fbx",
		"run": "locomotion/Running_1.fbx",
		"melee": "melee/Charge.fbx",
		"throw": "special_actions/Throw_Object.fbx",
		"phase_change": "special_actions/Mutant_Roaring.fbx",
		"hit": "reactions_deaths/Standing_React_Large_From_Front.fbx",
		"die": "reactions_deaths/Mutant_Dying.fbx",
	},
}

var _done: bool = false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var only: PackedStringArray = OS.get_cmdline_user_args()
	for character: String in CHARACTERS:
		if only.is_empty() or character in only:
			_build_character(character)
	return true


func _build_character(character: String) -> void:
	var model: Node3D = load("res://assets/models/%s.glb" % character).instantiate()
	root.add_child(model)
	var sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var node: Transform3D = (sk.get_parent() as Node3D).transform
	var path: String = str(model.get_path_to(sk))
	var scale: float = _hips_scale(sk, node)
	var library: AnimationLibrary = AnimationLibrary.new()
	var clips: Dictionary = CHARACTERS[character]
	for clip_name: String in clips:
		var src: Array = _source(ANIMS + clips[clip_name])
		var anim: Animation = Retarget.bake(src[2], src[1], sk, node, path, scale)
		src[0].queue_free()
		anim.loop_mode = Animation.LOOP_LINEAR if clip_name in LOOP else Animation.LOOP_NONE
		_put_feet_on_floor(anim, sk, node)
		library.add_animation(clip_name, anim)
		print("%s/%s: %.2f s" % [character, clip_name, anim.length])
	var out: String = "res://assets/animations/libraries/%s.tres" % character
	print("guardar %s = %d" % [out, ResourceSaver.save(library, out)])
	model.queue_free()


func _source(fbx: String) -> Array:
	var scene: Node = load(fbx).instantiate()
	root.add_child(scene)
	var sk: Skeleton3D = scene.find_children("*", "Skeleton3D", true, false)[0]
	var player: AnimationPlayer = scene.find_children("*", "AnimationPlayer", true, false)[0]
	player.active = false
	return [scene, sk, player.get_animation(player.get_animation_list()[0])]


## Cuánto más grande es el modelo que el esqueleto de Mixamo (por la cadera).
func _hips_scale(sk: Skeleton3D, node: Transform3D) -> float:
	var src: Array = _source(ANIMS + REFERENCE_FBX)
	var anim: Animation = src[2]
	var src_height: float = 1.0
	for t in anim.get_track_count():
		if anim.track_get_type(t) == Animation.TYPE_POSITION_3D:
			src_height = (anim.track_get_key_value(t, 0) as Vector3).y
			break
	src[0].queue_free()
	return (node * sk.get_bone_rest(0).origin).y / src_height


## Altura del pie más bajo en el instante "time".
func _feet_height(anim: Animation, sk: Skeleton3D, node: Transform3D, time: float) -> float:
	_apply(anim, sk, time)
	var lowest: float = INF
	for bone_name in FOOT_BONES:
		var pose: Transform3D = sk.get_bone_global_pose(sk.find_bone(bone_name))
		lowest = minf(lowest, (node * pose.origin).y)
	return lowest


## Sube o baja la cadera para que lo más bajo que lleguen los pies en todo
## el clip quede en y = 0 (ni flota ni se hunde).
func _put_feet_on_floor(anim: Animation, sk: Skeleton3D, node: Transform3D) -> void:
	var lowest: float = INF
	var frames: int = int(anim.length * Retarget.FPS)
	for frame in frames + 1:
		lowest = minf(lowest, _feet_height(anim, sk, node, minf(frame / Retarget.FPS, anim.length)))
	var shift: Vector3 = node.basis.inverse() * Vector3(0.0, -lowest, 0.0)
	for t in anim.get_track_count():
		if anim.track_get_type(t) != Animation.TYPE_POSITION_3D:
			continue
		for k in anim.track_get_key_count(t):
			anim.track_set_key_value(t, k, (anim.track_get_key_value(t, k) as Vector3) + shift)
	sk.reset_bone_poses()


func _apply(anim: Animation, sk: Skeleton3D, time: float) -> void:
	sk.reset_bone_poses()
	for t in anim.get_track_count():
		var bone: int = sk.find_bone(str(anim.track_get_path(t)).get_slice(":", 1))
		if anim.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bone, anim.rotation_track_interpolate(t, time))
		else:
			sk.set_bone_pose_position(bone, anim.position_track_interpolate(t, time))
	sk.force_update_all_bone_transforms()
