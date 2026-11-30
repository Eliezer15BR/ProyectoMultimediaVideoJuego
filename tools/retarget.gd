class_name Retarget
extends RefCounted
## HERRAMIENTA DEL EDITOR (no se usa en el juego). Adapta una animación de
## Mixamo (.fbx de assets/animations/) al esqueleto de un modelo (.glb).
## Los huesos se llaman igual, pero la pose de reposo es distinta (por
## ejemplo, los brazos). Por eso se "hornea" frame a frame haciendo que cada
## hueso del modelo APUNTE hacia donde apunta el de Mixamo.
## La cadera se queda en el lugar (sin avanzar) y escalada al modelo.

const FPS: float = 30.0


## Hornea "src" desde "start" (segundos) hasta el final. Las pistas quedan
## en "target_path:<hueso>" (por ejemplo "Armature/Skeleton3D:mixamorig_Hips").
static func bake(
	src: Animation,
	src_sk: Skeleton3D,
	dst_sk: Skeleton3D,
	dst_node: Transform3D,
	target_path: String,
	hips_scale: float,
	start: float = 0.0
) -> Animation:
	var dst_rot: Quaternion = dst_node.basis.get_rotation_quaternion()
	var src_rest: Array[Transform3D] = _global_rests(src_sk, Transform3D.IDENTITY)
	var dst_rest: Array[Transform3D] = _global_rests(dst_sk, dst_node)
	var fix: Array[Quaternion] = _direction_fixes(src_sk, dst_sk, src_rest, dst_rest)
	var tracks: Dictionary = _source_tracks(src, src_sk)
	var out: Animation = Animation.new()
	out.length = src.length - start
	var rot_tracks: Dictionary = {}
	for bone in dst_sk.get_bone_count():
		if src_sk.find_bone(dst_sk.get_bone_name(bone)) != -1:
			rot_tracks[bone] = _new_track(
				out, Animation.TYPE_ROTATION_3D, target_path, dst_sk, bone
			)
	var hips_track: int = _new_track(out, Animation.TYPE_POSITION_3D, target_path, dst_sk, 0)
	var frames: int = int(ceil(out.length * FPS))
	for frame in frames + 1:
		var time: float = minf(start + frame / FPS, src.length)
		var src_world: Array[Quaternion] = _source_world(src, src_sk, tracks, time)
		var dst_world: Array[Quaternion] = []
		dst_world.resize(dst_sk.get_bone_count())
		for bone in dst_sk.get_bone_count():
			var parent: int = dst_sk.get_bone_parent(bone)
			var parent_world: Quaternion = dst_rot if parent == -1 else dst_world[parent]
			var sb: int = src_sk.find_bone(dst_sk.get_bone_name(bone))
			if sb == -1:
				dst_world[bone] = (
					parent_world * dst_sk.get_bone_rest(bone).basis.get_rotation_quaternion()
				)
				continue
			var gs: Quaternion = src_rest[sb].basis.get_rotation_quaternion()
			var gd: Quaternion = dst_rest[bone].basis.get_rotation_quaternion()
			dst_world[bone] = (src_world[sb] * gs.inverse() * fix[bone] * gd).normalized()
			var local: Quaternion = (parent_world.inverse() * dst_world[bone]).normalized()
			out.rotation_track_insert_key(rot_tracks[bone], time - start, local)
		var hips: Vector3 = _hips_position(src, tracks, time, start)
		out.position_track_insert_key(
			hips_track, time - start, dst_node.affine_inverse() * (hips * hips_scale)
		)
	return out


static func _new_track(anim: Animation, kind: int, path: String, sk: Skeleton3D, bone: int) -> int:
	var t: int = anim.add_track(kind)
	anim.track_set_path(t, "%s:%s" % [path, sk.get_bone_name(bone)])
	return t


## Reposo de cada hueso en el espacio del modelo (incluye el nodo padre
## del esqueleto, por ejemplo el Armature girado y escalado de los .glb).
static func _global_rests(sk: Skeleton3D, node: Transform3D) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	out.resize(sk.get_bone_count())
	for bone in sk.get_bone_count():
		var parent: int = sk.get_bone_parent(bone)
		var parent_xf: Transform3D = node if parent == -1 else out[parent]
		out[bone] = parent_xf * sk.get_bone_rest(bone)
	return out


## Para cada hueso del modelo: el giro más corto que lleva su dirección de
## reposo (hacia su primer hijo) a la dirección de reposo del de Mixamo.
static func _direction_fixes(
	src_sk: Skeleton3D,
	dst_sk: Skeleton3D,
	src_rest: Array[Transform3D],
	dst_rest: Array[Transform3D]
) -> Array[Quaternion]:
	var out: Array[Quaternion] = []
	out.resize(dst_sk.get_bone_count())
	for bone in dst_sk.get_bone_count():
		out[bone] = Quaternion.IDENTITY
		var children: PackedInt32Array = dst_sk.get_bone_children(bone)
		var sb: int = src_sk.find_bone(dst_sk.get_bone_name(bone))
		if children.is_empty() or sb == -1:
			continue
		var sc: int = src_sk.find_bone(dst_sk.get_bone_name(children[0]))
		if sc == -1:
			continue
		var dir_d: Vector3 = dst_rest[children[0]].origin - dst_rest[bone].origin
		var dir_s: Vector3 = src_rest[sc].origin - src_rest[sb].origin
		if dir_d.length() < 0.0001 or dir_s.length() < 0.0001:
			continue
		out[bone] = Quaternion(dir_d.normalized(), dir_s.normalized())
	return out


## hueso -> [pista de rotación, pista de posición] en la animación de Mixamo.
static func _source_tracks(src: Animation, sk: Skeleton3D) -> Dictionary:
	var out: Dictionary = {}
	for t in src.get_track_count():
		var bone: int = sk.find_bone(str(src.track_get_path(t)).get_slice(":", 1))
		if bone == -1:
			continue
		if not out.has(bone):
			out[bone] = [-1, -1]
		if src.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			out[bone][0] = t
		elif src.track_get_type(t) == Animation.TYPE_POSITION_3D:
			out[bone][1] = t
	return out


## Rotación en mundo de cada hueso de Mixamo en el instante "time".
static func _source_world(
	src: Animation, sk: Skeleton3D, tracks: Dictionary, time: float
) -> Array[Quaternion]:
	var out: Array[Quaternion] = []
	out.resize(sk.get_bone_count())
	for bone in sk.get_bone_count():
		var local: Quaternion = sk.get_bone_rest(bone).basis.get_rotation_quaternion()
		if tracks.has(bone) and tracks[bone][0] != -1:
			local = src.rotation_track_interpolate(tracks[bone][0], time)
		var parent: int = sk.get_bone_parent(bone)
		out[bone] = local if parent == -1 else out[parent] * local
	return out


## Cadera de Mixamo sin el avance (x, z): la animación queda en el lugar.
static func _hips_position(
	src: Animation, tracks: Dictionary, time: float, start: float
) -> Vector3:
	var t: int = tracks[0][1] if tracks.has(0) else -1
	if t == -1:
		return Vector3.ZERO
	var first: Vector3 = src.position_track_interpolate(t, start)
	var last: Vector3 = src.position_track_interpolate(t, src.length)
	var span: float = maxf(src.length - start, 0.001)
	var drift: Vector3 = (last - first) * ((time - start) / span)
	var p: Vector3 = src.position_track_interpolate(t, time)
	return p - Vector3(first.x + drift.x, 0.0, first.z + drift.z)
