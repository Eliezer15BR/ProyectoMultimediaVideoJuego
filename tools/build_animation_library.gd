extends SceneTree
## HERRAMIENTA DEL EDITOR (no se usa en el juego). Agrega animaciones de
## Mixamo a la librería de un personaje, con los nombres del contrato.
## Uso: godot --headless --path . -s tools/build_animation_library.gd
## Para otro personaje o más clips, edita las constantes de abajo.

const MODEL: String = "res://assets/models/eliseo.glb"
const LIBRARY: String = "res://assets/animations/libraries/eliseo.tres"
## Clip de referencia para medir la altura de la cadera de pie.
const REFERENCE_FBX: String = "res://assets/animations/rifle/Rifle_Idle.fbx"
## nombre del contrato -> [archivo .fbx, ¿en bucle?]
const CLIPS: Dictionary = {
	"jump": ["res://assets/animations/rifle/Rifle_Jump.fbx", false],
	"reload": ["res://assets/animations/rifle/Reload.fbx", false],
	"crouch": ["res://assets/animations/locomotion/Walk_Crouching_Forward.fbx", true],
}
const FOOT_BONES: Array[String] = ["mixamorig_LeftToeBase", "mixamorig_RightToeBase"]
const SAMPLES: int = 30

var _done: bool = false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var model: Node3D = load(MODEL).instantiate()
	root.add_child(model)
	var dst_sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var dst_node: Transform3D = (dst_sk.get_parent() as Node3D).transform
	var path: String = str(model.get_path_to(dst_sk))
	var scale: float = _hips_scale(dst_sk, dst_node)
	var library: AnimationLibrary = load(LIBRARY)
	for clip_name: String in CLIPS:
		var info: Array = CLIPS[clip_name]
		var anim: Animation = _build(info[0], dst_sk, dst_node, path, scale)
		anim.loop_mode = Animation.LOOP_LINEAR if info[1] else Animation.LOOP_NONE
		_put_feet_on_floor(anim, dst_sk, dst_node)
		if library.has_animation(clip_name):
			library.remove_animation(clip_name)
		library.add_animation(clip_name, anim)
		print("%s: %.2f s" % [clip_name, anim.length])
	print("guardar=", ResourceSaver.save(library, LIBRARY))
	return true


func _source(fbx: String) -> Array:
	var scene: Node = load(fbx).instantiate()
	root.add_child(scene)
	var sk: Skeleton3D = scene.find_children("*", "Skeleton3D", true, false)[0]
	var player: AnimationPlayer = scene.find_children("*", "AnimationPlayer", true, false)[0]
	player.active = false
	return [scene, sk, player.get_animation(player.get_animation_list()[0])]


## Cuánto más grande es el modelo que el esqueleto de Mixamo (por la cadera).
func _hips_scale(dst_sk: Skeleton3D, dst_node: Transform3D) -> float:
	var src: Array = _source(REFERENCE_FBX)
	var anim: Animation = src[2]
	var src_height: float = 1.0
	for t in anim.get_track_count():
		if anim.track_get_type(t) == Animation.TYPE_POSITION_3D:
			src_height = (anim.track_get_key_value(t, 0) as Vector3).y
			break
	var dst_height: float = (dst_node * dst_sk.get_bone_rest(0).origin).y
	src[0].queue_free()
	return dst_height / src_height


func _build(
	fbx: String, dst_sk: Skeleton3D, dst_node: Transform3D, path: String, scale: float
) -> Animation:
	var src: Array = _source(fbx)
	var anim: Animation = Retarget.retarget(src[2], src[1], dst_sk, dst_node, path, scale)
	src[0].queue_free()
	return anim


## Mide lo más bajo que llegan los pies en todo el clip y sube o baja la
## cadera para que eso quede en y = 0 (ni flota ni se hunde).
func _put_feet_on_floor(anim: Animation, sk: Skeleton3D, node: Transform3D) -> void:
	var lowest: float = INF
	for i in SAMPLES + 1:
		_apply(anim, sk, anim.length * i / SAMPLES)
		for bone_name in FOOT_BONES:
			lowest = minf(
				lowest, (node * sk.get_bone_global_pose(sk.find_bone(bone_name)).origin).y
			)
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
