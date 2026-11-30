class_name Chuchus
extends CharacterBody3D
## Jefe final General ChuChus (Fase 1): persigue, golpea cuerpo a cuerpo
## y lanza molotov, caja o lata al azar con arco parabólico.
## Usa una máquina de estados simple (enum + match) y composición con HealthComponent.

enum State { IDLE, CHASE, MELEE, THROW, DEAD }

const BOSS_NAME: String = "General ChuChus"
const THROWN_OBJECT_PATH: String = "res://features/enemies/chuchus/thrown_object.tscn"
const THROW_ANIM_SPEED: float = 3.0
const THROW_RELEASE_RATIO: float = 0.5
const THROW_FALLBACK_TIME: float = 1.6
const TARGET_AIM_HEIGHT: float = 0.9

@export var stats: ChuchusStats

var _state: State = State.IDLE
var _phase: int = 1
var _melee_timer: float = 0.0
var _throw_timer: float = 0.0
var _throw_elapsed: float = 0.0
var _throw_duration: float = THROW_FALLBACK_TIME
var _throw_released: bool = false
var _thrown_scene: PackedScene = null

@onready var _health: HealthComponent = $HealthComponent
@onready var _anim: AnimationPlayer = get_node_or_null("Visual/AnimationPlayer")
@onready var _throw_origin: Marker3D = $ThrowOrigin


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("chuchus")
	if ResourceLoader.exists(THROWN_OBJECT_PATH):
		_thrown_scene = load(THROWN_OBJECT_PATH) as PackedScene
	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_died)
	if stats != null:
		_health.max_health = stats.max_health
		_health.reset()
	_announce_boss.call_deferred()


func _physics_process(delta: float) -> void:
	if _state == State.DEAD or stats == null:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	_melee_timer = maxf(_melee_timer - delta, 0.0)
	_throw_timer = maxf(_throw_timer - delta, 0.0)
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
	move_and_slide()


## Avisa al HUD el nombre, la fase y la vida inicial al terminar de cargar la escena.
func _announce_boss() -> void:
	if _state == State.DEAD:
		return
	Events.boss_phase_changed.emit(BOSS_NAME, _phase)
	Events.boss_health_changed.emit(BOSS_NAME, _health.health, _health.max_health)


func _process_idle(player: Node3D) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_play_anim("idle")
	if player != null and _flat_distance_to(player.global_position) <= stats.detection_range:
		_state = State.CHASE


func _process_chase(player: Node3D) -> void:
	if player == null:
		_state = State.IDLE
		return
	var distance: float = _flat_distance_to(player.global_position)
	if distance > stats.detection_range:
		_state = State.IDLE
		return
	if distance <= stats.melee_range:
		_state = State.MELEE
		return
	if distance <= stats.throw_range and _throw_timer <= 0.0 and _thrown_scene != null:
		_start_throw(player)
		return
	_play_anim("run")
	_move_towards(player.global_position, stats.move_speed)


func _start_throw(player: Node3D) -> void:
	_state = State.THROW
	_throw_elapsed = 0.0
	_throw_released = false
	_throw_timer = stats.throw_cooldown
	_throw_duration = THROW_FALLBACK_TIME
	velocity.x = 0.0
	velocity.z = 0.0
	_look_at_flat(player.global_position)
	if _anim != null and _anim.has_animation("throw"):
		_anim.play("throw", -1.0, THROW_ANIM_SPEED)
		_throw_duration = _anim.get_animation("throw").length / THROW_ANIM_SPEED


func _process_throw(player: Node3D, delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_throw_elapsed += delta
	if not _throw_released and player != null:
		_look_at_flat(player.global_position)
	if not _throw_released and _throw_elapsed >= _throw_duration * THROW_RELEASE_RATIO:
		_throw_released = true
		if player != null:
			var target: Vector3 = player.global_position + Vector3.UP * TARGET_AIM_HEIGHT
			ThrownObject.spawn_random(
				_thrown_scene,
				get_tree().current_scene,
				_throw_origin.global_position,
				target,
				stats
			)
	if _throw_elapsed >= _throw_duration:
		_state = State.CHASE


func _process_melee(player: Node3D) -> void:
	if player == null or _flat_distance_to(player.global_position) > stats.melee_range:
		_state = State.CHASE
		return
	velocity.x = 0.0
	velocity.z = 0.0
	_look_at_flat(player.global_position)
	if _melee_timer > 0.0:
		_play_anim("idle")
		return
	_play_anim("melee", true)
	var target_health: Node = player.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(stats.melee_damage)
	_melee_timer = stats.melee_cooldown


func _move_towards(target_pos: Vector3, speed: float) -> void:
	var direction: Vector3 = target_pos - global_position
	direction.y = 0.0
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
	var diff: Vector3 = target_pos - global_position
	diff.y = 0.0
	return diff.length()


func _play_anim(anim_name: String, force: bool = false) -> void:
	if _anim == null or not _anim.has_animation(anim_name):
		return
	if not force and _anim.is_playing() and _anim.current_animation in ["melee", "throw", "hit"]:
		return
	if force or _anim.current_animation != anim_name:
		_anim.play(anim_name)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit(BOSS_NAME, current, maximum)
	if _state not in [State.DEAD, State.THROW] and current > 0 and current < maximum:
		_play_anim("hit", true)


func _on_died() -> void:
	if _state == State.DEAD:
		return
	_state = State.DEAD
	collision_layer = 0
	set_physics_process(false)
	Events.enemy_died.emit(self)
	if _anim != null and _anim.has_animation("die"):
		_anim.play("die")
		await _anim.animation_finished
	queue_free()
