class_name Chuchus
extends CharacterBody3D
## Jefe final General ChuChus: persigue, golpea cuerpo a cuerpo y delega
## lanzamientos a ChuchusThrower y transiciones de fase a ChuchusPhases.

enum State { IDLE, CHASE, MELEE, THROW, RETREAT, PHASE2_HOLD, PHASE_ROAR, DEAD }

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
	_phases.phase_transition.connect(_on_phase_transition)
	_phases.roar_finished.connect(_on_roar_finished)
	if stats != null:
		_health.max_health = stats.max_health
		_health.reset()
		_thrower.setup(stats, _anim, _throw_origin)
		_phases.setup(self, stats, _health, _anim)
	_phases.announce_initial.call_deferred()


func _physics_process(delta: float) -> void:
	if _state == State.DEAD or stats == null:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	_melee_timer = maxf(_melee_timer - delta, 0.0)
	_thrower.tick_cooldown(delta)
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	_run_state(player, delta)
	move_and_slide()


func _run_state(player: Node3D, delta: float) -> void:
	match _state:
		State.IDLE:
			velocity = Vector3(0.0, velocity.y, 0.0)
			ChuchusMotion.play_anim(_anim, "idle")
			if (
				player != null
				and (
					ChuchusMotion.flat_distance(global_position, player.global_position)
					<= stats.detection_range
				)
			):
				_state = State.CHASE
		State.CHASE:
			_process_chase(player)
		State.MELEE:
			_process_melee(player)
		State.THROW:
			velocity = Vector3(0.0, velocity.y, 0.0)
			if not _thrower.is_released() and player != null:
				ChuchusMotion.look_at_flat(self, player.global_position)
			_thrower.process_throw(player, delta)
		State.RETREAT:
			_process_retreat()
		State.PHASE2_HOLD:
			_process_phase2_hold(player)
		State.PHASE_ROAR:
			velocity = Vector3(0.0, velocity.y, 0.0)
			_phases.process_roar(delta)


func _process_chase(player: Node3D) -> void:
	if player == null:
		_state = State.IDLE
		return
	var dist: float = ChuchusMotion.flat_distance(global_position, player.global_position)
	if dist > stats.detection_range:
		_state = State.IDLE
		return
	if dist <= stats.melee_range:
		_state = State.MELEE
		return
	if _thrower.can_throw(dist):
		_begin_throw(player)
		return
	ChuchusMotion.play_anim(_anim, "run")
	ChuchusMotion.move_towards(
		self, player.global_position, stats.move_speed * _phases.get_speed_multiplier()
	)


func _process_retreat() -> void:
	if ChuchusMotion.flat_distance(global_position, _retreat_target) <= RETREAT_ARRIVE_DIST:
		velocity = Vector3(0.0, velocity.y, 0.0)
		_state = State.PHASE2_HOLD
		return
	ChuchusMotion.play_anim(_anim, "run")
	ChuchusMotion.move_towards(self, _retreat_target, stats.move_speed)


func _process_phase2_hold(player: Node3D) -> void:
	velocity = Vector3(0.0, velocity.y, 0.0)
	if player == null:
		ChuchusMotion.play_anim(_anim, "idle")
		return
	ChuchusMotion.look_at_flat(self, player.global_position)
	var dist: float = ChuchusMotion.flat_distance(global_position, player.global_position)
	if _thrower.can_throw(dist, _phases.get_throw_range_multiplier()):
		_begin_throw(player)
		return
	ChuchusMotion.play_anim(_anim, "idle")


func _begin_throw(player: Node3D) -> void:
	_state = State.THROW
	velocity = Vector3(0.0, velocity.y, 0.0)
	ChuchusMotion.look_at_flat(self, player.global_position)
	_thrower.start()


func _process_melee(player: Node3D) -> void:
	if (
		player == null
		or ChuchusMotion.flat_distance(global_position, player.global_position) > stats.melee_range
	):
		_state = State.CHASE
		return
	velocity = Vector3(0.0, velocity.y, 0.0)
	ChuchusMotion.look_at_flat(self, player.global_position)
	if _melee_timer > 0.0:
		ChuchusMotion.play_anim(_anim, "idle")
		return
	ChuchusMotion.play_anim(_anim, "melee", true)
	var target_health: Node = player.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(roundi(stats.melee_damage * _phases.get_damage_multiplier()))
	_melee_timer = stats.melee_cooldown


func _on_throw_finished() -> void:
	if _state == State.THROW:
		_state = State.PHASE2_HOLD if _phases.phase == 2 else State.CHASE


func _on_phase_transition(new_phase: int, retreat_pos: Vector3) -> void:
	if _state == State.DEAD:
		return
	if new_phase == 2:
		_retreat_target = retreat_pos
		_state = State.RETREAT
	elif new_phase == 3:
		_state = State.PHASE_ROAR


func _on_roar_finished() -> void:
	if _state == State.PHASE_ROAR:
		_state = State.CHASE


func _on_health_changed(current: int, maximum: int) -> void:
	var busy: Array[State] = [State.DEAD, State.THROW, State.RETREAT, State.PHASE_ROAR]
	if _state not in busy and current > 0 and current < maximum:
		ChuchusMotion.play_anim(_anim, "hit", true)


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
