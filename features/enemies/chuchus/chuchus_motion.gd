class_name ChuchusMotion
extends RefCounted
## Utilidades simples de desplazamiento plano, rotación y animaciones para ChuChus.

const LOCKED_ANIMS: Array[String] = ["melee", "throw", "hit", "phase_change"]


static func flat_distance(from_pos: Vector3, to_pos: Vector3) -> float:
	return Vector2(to_pos.x - from_pos.x, to_pos.z - from_pos.z).length()


static func look_at_flat(body: Node3D, target_pos: Vector3) -> void:
	var look_pos: Vector3 = Vector3(target_pos.x, body.global_position.y, target_pos.z)
	if body.global_position.distance_squared_to(look_pos) > 0.001:
		body.look_at(look_pos, Vector3.UP)


static func move_towards(body: CharacterBody3D, target_pos: Vector3, speed: float) -> void:
	var dir: Vector3 = Vector3(
		target_pos.x - body.global_position.x, 0.0, target_pos.z - body.global_position.z
	)
	if dir.length_squared() > 0.001:
		dir = dir.normalized()
		look_at_flat(body, target_pos)
	body.velocity.x = dir.x * speed
	body.velocity.z = dir.z * speed


static func play_anim(anim: AnimationPlayer, anim_name: String, force: bool = false) -> void:
	if anim == null or not anim.has_animation(anim_name):
		return
	if not force and anim.is_playing() and anim.current_animation in LOCKED_ANIMS:
		return
	if force or anim.current_animation != anim_name:
		anim.play(anim_name)
