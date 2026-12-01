class_name Chuchus
extends CharacterBody3D
## Jefe final General ChuChus: persigue, golpea cuerpo a cuerpo y delega
## lanzamientos a ChuchusThrower y la lógica de fases 2 y 3 a ChuchusPhases.

enum State { IDLE, CHASE, MELEE, THROW, RETREAT, PHASE2_HOLD, PHASE_ROAR, DEAD }

@export var stats: ChuchusStats

var _state: State = State.IDLE
var _melee_timer: float = 0.0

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
	_phases.retreat_arrived.connect(_transition_if.bind(State.RETREAT, State.PHASE2_HOLD))
	_phases.phase2_throw_requested.connect(_begin_throw)
	_phases.roar_finished.connect(_transition_if.bind(State.PHASE_ROAR, State.CHASE))
	if stats != null:
		_health.max_health = stats.phase1_health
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
	var dist: float = (
		ChuchusMotion.flat_distance(global_position, player.global_position)
		if player != null
		else INF
	)
	_run_state(player, dist, delta)
	move_and_slide()


func _run_state(player: Node3D, dist: float, delta: float) -> void:
	match _state:
		State.IDLE:
			velocity = Vector3(0.0, velocity.y, 0.0)
			ChuchusMotion.play_anim(_anim, "idle")
			if dist <= stats.detection_range:
				_state = State.CHASE
		State.CHASE:
			_process_chase(player, dist)
		State.MELEE:
			_process_melee(player, dist)
		State.THROW:
			_process_throw(player, delta)
		State.RETREAT:
			_phases.process_retreat()
		State.PHASE2_HOLD:
			_phases.process_phase2_hold(player, _thrower)
		State.PHASE_ROAR:
			velocity = Vector3(0.0, velocity.y, 0.0)
			_phases.process_roar(delta)


## Lanza un objeto. En Fase 3 sigue avanzando hacia el jugador mientras lanza.
func _process_throw(player: Node3D, delta: float) -> void:
	if _phases.phase == 3 and player != null:
		var speed: float = (
			stats.move_speed * _phases.get_speed_multiplier() * stats.phase3_throw_move_factor
		)
		ChuchusMotion.move_towards(self, player.global_position, speed)
	else:
		velocity = Vector3(0.0, velocity.y, 0.0)
	if not _thrower.is_released() and player != null:
		ChuchusMotion.look_at_flat(self, player.global_position)
	_thrower.process_throw(player, delta)


func _process_chase(player: Node3D, dist: float) -> void:
	if player == null or dist > stats.detection_range:
		_state = State.IDLE
		return
	if dist <= stats.melee_range:
		_state = State.MELEE
		return
	if _thrower.can_throw(dist):
		_begin_throw(player)
		return
	ChuchusMotion.play_anim(_anim, "run")
	var speed: float = stats.move_speed * _phases.get_speed_multiplier()
	ChuchusMotion.move_towards(self, player.global_position, speed)


func _begin_throw(player: Node3D) -> void:
	_state = State.THROW
	if _phases.phase != 3:
		velocity = Vector3(0.0, velocity.y, 0.0)
	_thrower.only_molotov = (_phases.phase == 3)
	ChuchusMotion.look_at_flat(self, player.global_position)
	_thrower.start()


func _process_melee(player: Node3D, dist: float) -> void:
	if player == null or dist > stats.melee_range:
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


func _transition_if(expected: State, next_state: State) -> void:
	if _state == expected:
		_state = next_state


func _on_throw_finished() -> void:
	if _state == State.THROW:
		_state = State.PHASE2_HOLD if _phases.phase == 2 else State.CHASE


func _on_phase_transition(new_phase: int) -> void:
	if _state != State.DEAD:
		_state = State.RETREAT if new_phase == 2 else State.PHASE_ROAR


func _on_health_changed(current: int, maximum: int) -> void:
	var busy: Array[State] = [State.DEAD, State.THROW, State.RETREAT, State.PHASE_ROAR]
	if _state not in busy and current > 0 and current < maximum:
		ChuchusMotion.play_anim(_anim, "hit", true)


func _on_died() -> void:
	if _phases.phase < 3 or _state == State.DEAD:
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
