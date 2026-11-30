class_name Retarget
extends RefCounted
## HERRAMIENTA DEL EDITOR (no se usa en el juego). Adapta una animación de
## Mixamo (.fbx de assets/animations/) al esqueleto de un modelo (.glb).
## Mismos nombres de huesos, pero distinta pose de reposo y escala.
## - Rotaciones: se pasan "en mundo" usando las rotaciones de reposo
##   globales de ambos esqueletos (así la pose se ve igual).
## - Cadera: se queda en el lugar (sin avanzar), escalada al tamaño del
##   modelo. Los pies se ajustan a y=0 después (ver build_animation_library).


## Rotación global de reposo de cada hueso (incluye la rotación del nodo
## del esqueleto, por ejemplo el Armature girado de los .glb).
static func global_rest_rotations(sk: Skeleton3D, node_rot: Quaternion) -> Array[Quaternion]:
	var out: Array[Quaternion] = []
	out.resize(sk.get_bone_count())
	for bone in sk.get_bone_count():
		var parent: int = sk.get_bone_parent(bone)
		var parent_rot: Quaternion = node_rot if parent == -1 else out[parent]
		var local: Quaternion = sk.get_bone_rest(bone).basis.get_rotation_quaternion()
		out[bone] = parent_rot * local
	return out


## Devuelve la animación nueva con las pistas apuntando a "target_path"
## (ruta del Skeleton3D dentro del modelo, por ejemplo "Armature/Skeleton3D").
static func retarget(
	src: Animation,
	src_sk: Skeleton3D,
	dst_sk: Skeleton3D,
	dst_node: Transform3D,
	target_path: String,
	hips_scale: float
) -> Animation:
	var src_g: Array[Quaternion] = global_rest_rotations(src_sk, Quaternion.IDENTITY)
	var dst_rot: Quaternion = dst_node.basis.get_rotation_quaternion()
	var dst_g: Array[Quaternion] = global_rest_rotations(dst_sk, dst_rot)
	var out: Animation = Animation.new()
	out.length = src.length
	for t in src.get_track_count():
		var bone_name: String = str(src.track_get_path(t)).get_slice(":", 1)
		var sb: int = src_sk.find_bone(bone_name)
		var db: int = dst_sk.find_bone(bone_name)
		if sb == -1 or db == -1:
			continue
		var kind: int = src.track_get_type(t)
		if kind == Animation.TYPE_ROTATION_3D:
			_copy_rotation(
				src,
				t,
				out,
				"%s:%s" % [target_path, bone_name],
				[src_sk, sb, src_g],
				[dst_sk, db, dst_g, dst_rot]
			)
		elif kind == Animation.TYPE_POSITION_3D and dst_sk.get_bone_parent(db) == -1:
			_copy_hips(src, t, out, "%s:%s" % [target_path, bone_name], dst_node, hips_scale)
	return out


static func _parent_rot(
	sk: Skeleton3D, bone: int, g: Array[Quaternion], root: Quaternion
) -> Quaternion:
	var parent: int = sk.get_bone_parent(bone)
	return root if parent == -1 else g[parent]


## local_dst = Pd^-1 * Ps * local_src * Gs^-1 * Gd   (P = padre global, G = hueso global)
static func _copy_rotation(
	src: Animation, t: int, out: Animation, path: String, s: Array, d: Array
) -> void:
	var ps: Quaternion = _parent_rot(s[0], s[1], s[2], Quaternion.IDENTITY)
	var gs: Quaternion = s[2][s[1]]
	var pd: Quaternion = _parent_rot(d[0], d[1], d[2], d[3])
	var gd: Quaternion = d[2][d[1]]
	var nt: int = out.add_track(Animation.TYPE_ROTATION_3D)
	out.track_set_path(nt, path)
	for k in src.track_get_key_count(t):
		var q: Quaternion = src.track_get_key_value(t, k)
		var v: Quaternion = (pd.inverse() * ps * q * gs.inverse() * gd).normalized()
		out.rotation_track_insert_key(nt, src.track_get_key_time(t, k), v)


## La cadera: se quita el avance (x, z) para que la animación quede en el
## lugar, se escala y se pasa al espacio local del esqueleto del modelo.
static func _copy_hips(
	src: Animation, t: int, out: Animation, path: String, dst_node: Transform3D, scale: float
) -> void:
	var count: int = src.track_get_key_count(t)
	var first: Vector3 = src.track_get_key_value(t, 0)
	var last: Vector3 = src.track_get_key_value(t, count - 1)
	var nt: int = out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(nt, path)
	var inv: Transform3D = dst_node.affine_inverse()
	for k in count:
		var time: float = src.track_get_key_time(t, k)
		var p: Vector3 = src.track_get_key_value(t, k)
		var drift: Vector3 = (last - first) * (time / maxf(src.length, 0.001))
		p -= Vector3(first.x + drift.x, 0.0, first.z + drift.z)
		out.position_track_insert_key(nt, time, inv * (p * scale))
