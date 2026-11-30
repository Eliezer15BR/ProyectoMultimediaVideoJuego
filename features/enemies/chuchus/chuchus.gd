class_name Chuchus
extends CharacterBody3D
## Jefe final General ChuChus: persigue, golpea cuerpo a cuerpo y delega
## lanzamientos a ChuchusThrower y transiciones de fase a ChuchusPhases.

enum State { IDLE, CHASE, MELEE, THROW, RETREAT, PHASE2_HOLD, DEAD }

const RETREAT_ARRIVE_DIST: float = 2.0

@export var stats: ChuchusStats

var _state: State = State.IDLE
var _melee_timer: float = 0.0
var _retreat_target: Vector3 = Vector3.ZERO

@onready var _health: HealthComponent = $HealthComponent
@onready var _thrower: ChuchusThrower = $ChuchusThrower
@onready var _phases: ChuchusPhases = $ChuchusPhases
@onready var _anim: AnimationPlayer = get_node_or_null("Visual/AnimationPlayer")
@onready var _throw_origin: Marker3D = $ThrowOrigin


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("chuchus")
	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_died)
	_thrower.throw_finished.connect(_on_throw_finished)
	_phases.phase2_started.connect(_on_phase2_started)
	if stats != null:
		_health.max_health = stats.max_health
		_health.reset()
		_thrower.setup(stats, _anim, _throw_origin)
		_phases.setup(self, stats, _health)
	_phases.announce_initial.call_deferred()


func _physics_process(delta: float) -> void:
	if _state == State.DEAD or stats == null:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	_melee_timer = maxf(_melee_timer - delta, 0.0)
	_thrower.tick_cooldown(delta)
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	match _state:
		State.IDLE:
			_process_idle(player)
		State.CHASE:
			_process_chase(player)
		State.MELEE:
			_process_melee(player)
		State.THROW:
			_process_throw(player, delta)
		State.RETREAT:
			_process_retreat()
		State.PHASE2_HOLD:
			_process_phase2_hold(player)
	move_and_slide()


func _process_idle(player: Node3D) -> void:
	velocity = Vector3(0.0, velocity.y, 0.0)
	_play_anim("idle")
	if player != null and _flat_distance_to(player.global_position) <= stats.detection_range:
		_state = State.CHASE


func _process_chase(player: Node3D) -> void:
	if player == null or _flat_distance_to(player.global_position) > stats.detection_range:
		_state = State.IDLE
		return
	var distance: float = _flat_distance_to(player.global_position)
	if distance <= stats.melee_range:
		_state = State.MELEE
		return
	if _thrower.can_throw(distance):
		_begin_throw(player)
		return
	_play_anim("run")
	_move_towards(player.global_position, stats.move_speed * _phases.get_speed_multiplier())


func _process_retreat() -> void:
	if _flat_distance_to(_retreat_target) <= RETREAT_ARRIVE_DIST:
		velocity = Vector3(0.0, velocity.y, 0.0)
		_state = State.PHASE2_HOLD
		return
	_play_anim("run")
	_move_towards(_retreat_target, stats.move_speed)


func _process_phase2_hold(player: Node3D) -> void:
	velocity = Vector3(0.0, velocity.y, 0.0)
	if player == null:
		_play_anim("idle")
		return
	_look_at_flat(player.global_position)
	var dist: float = _flat_distance_to(player.global_position)
	if _thrower.can_throw(dist, _phases.get_throw_range_multiplier()):
		_begin_throw(player)
		return
	_play_anim("idle")


func _begin_throw(player: Node3D) -> void:
	_state = State.THROW
	velocity = Vector3(0.0, velocity.y, 0.0)
	_look_at_flat(player.global_position)
	_thrower.start()


func _process_throw(player: Node3D, delta: float) -> void:
	velocity = Vector3(0.0, velocity.y, 0.0)
	if not _thrower.is_released() and player != null:
		_look_at_flat(player.global_position)
	_thrower.process_throw(player, delta)


func _process_melee(player: Node3D) -> void:
	if player == null or _flat_distance_to(player.global_position) > stats.melee_range:
		_state = State.CHASE
		return
	velocity = Vector3(0.0, velocity.y, 0.0)
	_look_at_flat(player.global_position)
	if _melee_timer > 0.0:
		_play_anim("idle")
		return
	_play_anim("melee", true)
	var target_health: Node = player.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(roundi(stats.melee_damage * _phases.get_damage_multiplier()))
	_melee_timer = stats.melee_cooldown


func _move_towards(target_pos: Vector3, speed: float) -> void:
	var direction: Vector3 = Vector3(
		target_pos.x - global_position.x, 0.0, target_pos.z - global_position.z
	)
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		_look_at_flat(target_pos)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed


func _look_at_flat(target_pos: Vector3) -> void:
	var look_pos: Vector3 = Vector3(target_pos.x, global_position.y, target_pos.z)
	if global_position.distance_squared_to(look_pos) > 0.001:
		look_at(look_pos, Vector3.UP)


func _flat_distance_to(target_pos: Vector3) -> float:
	return Vector2(target_pos.x - global_position.x, target_pos.z - global_position.z).length()


func _play_anim(anim_name: String, force: bool = false) -> void:
	if _anim == null or not _anim.has_animation(anim_name):
		return
	if not force and _anim.is_playing() and _anim.current_animation in ["melee", "throw", "hit"]:
		return
	if force or _anim.current_animation != anim_name:
		_anim.play(anim_name)


func _on_throw_finished() -> void:
	if _state == State.THROW:
		_state = State.PHASE2_HOLD if _phases.phase == 2 else State.CHASE


func _on_phase2_started(retreat_pos: Vector3) -> void:
	_retreat_target = retreat_pos
	_state = State.RETREAT


func _on_health_changed(current: int, maximum: int) -> void:
	if _state not in [State.DEAD, State.THROW, State.RETREAT] and current > 0 and current < maximum:
		_play_anim("hit", true)


func _on_died() -> void:
	if _state == State.DEAD:
		return
	_state = State.DEAD
	collision_layer = 0
	set_physics_process(false)
	_phases.clear_visuals()
	Events.enemy_died.emit(self)
	if _anim != null and _anim.has_animation("die"):
		_anim.play("die")
		await _anim.animation_finished
	queue_free()
