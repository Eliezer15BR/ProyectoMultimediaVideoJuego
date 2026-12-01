class_name EnemyBase
extends CharacterBody3D
## Base común para enemigos: patrulla, persecución, ataque y muerte.
## Usa una máquina de estados simple con enum y match.

enum State { PATROL, CHASE, ATTACK, DEAD }
## NON_FOLLOWER (no seguidor): patrulla y solo persigue si te detecta.
## FOLLOWER (seguidor): sabe dónde estás y te persigue siempre, a cualquier distancia.
enum FollowMode { NON_FOLLOWER, FOLLOWER }

@export var stats: EnemyStats
## Se elige en el Inspector o lo pone quien genera al enemigo.
@export var follow_mode: FollowMode = FollowMode.NON_FOLLOWER

var _state: State = State.PATROL
var _spawn_position: Vector3 = Vector3.ZERO
var _patrol_target: Vector3 = Vector3.ZERO
var _attack_timer: float = 0.0
## Punto alrededor del jugador al que corre este enemigo (ver flank_radius).
var _flank_offset: Vector3 = Vector3.ZERO

@onready var _health: HealthComponent = $HealthComponent
@onready var _anim: AnimationPlayer = get_node_or_null("Visual/AnimationPlayer")


func _ready() -> void:
	add_to_group("enemies")
	_spawn_position = global_position
	_pick_patrol_point()
	if stats != null:
		_health.max_health = stats.max_health
		_health.reset()
		var angle: float = randf() * TAU
		_flank_offset = Vector3(cos(angle), 0.0, sin(angle)) * stats.flank_radius
	_health.died.connect(_on_died)
	_health.health_changed.connect(_on_health_changed)


func _physics_process(delta: float) -> void:
	if _state == State.DEAD or stats == null:
		return
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if _is_asleep(player):
		return
	_apply_gravity(delta)
	_attack_timer = maxf(_attack_timer - delta, 0.0)
	match _state:
		State.PATROL:
			_play_anim("walk")
			_process_patrol(player)
		State.CHASE:
			_play_anim("run")
			_process_chase(player)
		State.ATTACK:
			_process_attack(player)
	move_and_slide()


## Si un enemigo que patrulla está a más de sleep_distance del jugador, "duerme":
## no se mueve ni se anima (ahorra CPU; tan lejos no se ve). Al acercarse el
## jugador, despierta solo. Los que ya persiguen o son seguidores nunca duermen.
func _is_asleep(player: Node3D) -> bool:
	var far: bool = (
		player != null
		and _state == State.PATROL
		and follow_mode == FollowMode.NON_FOLLOWER
		and _flat_distance_to(player.global_position) > stats.sleep_distance
	)
	if _anim != null:
		_anim.active = not far
	return far


## Hace que el enemigo empiece persiguiendo al jugador (lo usan las oleadas).
func start_chase() -> void:
	if _state != State.DEAD:
		_state = State.CHASE


func _play_anim(anim_name: String, force: bool = false) -> void:
	if _anim == null or not _anim.has_animation(anim_name):
		return
	if not force and _anim.is_playing() and _anim.current_animation in ["melee", "hit"]:
		return
	if force or _anim.current_animation != anim_name:
		_anim.play(anim_name)


func _on_health_changed(current: int, maximum: int) -> void:
	if _state != State.DEAD and current > 0 and current < maximum:
		_play_anim("hit", true)
		_play_sound(stats.hit_sound)


## Aplica gravedad cuando el enemigo está en el aire.
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


## Camina entre puntos aleatorios cerca del origen hasta detectar al jugador.
func _process_patrol(player: Node3D) -> void:
	if player != null and _in_range(player, stats.detection_range):
		_state = State.CHASE
		return
	if _flat_distance_to(_patrol_target) <= 0.4:
		_pick_patrol_point()
	_move_towards(_patrol_target, stats.patrol_speed)


## true si el jugador está a menos de max_distance metros. Un seguidor siempre lo tiene en rango.
func _in_range(player: Node3D, max_distance: float) -> bool:
	if follow_mode == FollowMode.FOLLOWER:
		return true
	return _flat_distance_to(player.global_position) <= max_distance


## Persigue al jugador hasta alcanzarlo o perderlo por distancia.
func _process_chase(player: Node3D) -> void:
	if player == null:
		_state = State.PATROL
		return
	if not _in_range(player, stats.lose_target_range):
		_state = State.PATROL
		return
	var distance: float = _flat_distance_to(player.global_position)
	if distance <= stats.attack_range:
		_state = State.ATTACK
		_stop_horizontal()
		return
	_move_towards(player.global_position + _flank_offset, stats.chase_speed)


## Se detiene frente al jugador y golpea cada attack_cooldown segundos.
func _process_attack(player: Node3D) -> void:
	if player == null or _flat_distance_to(player.global_position) > stats.attack_range:
		_state = State.CHASE
		return
	_stop_horizontal()
	_look_at_flat(player.global_position)
	if _attack_timer <= 0.0:
		_play_anim("melee", true)
		_perform_attack(player)
		_attack_timer = stats.attack_cooldown


## Ataque cuerpo a cuerpo por defecto; otros enemigos pueden sobrescribirlo.
func _perform_attack(target: Node3D) -> void:
	_play_sound(stats.attack_sound)
	var target_health: Node = target.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(stats.attack_damage)


## Mueve al enemigo en el plano XZ hacia el destino indicado.
func _move_towards(target_pos: Vector3, speed: float) -> void:
	var direction: Vector3 = target_pos - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		_look_at_flat(target_pos)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed


func _stop_horizontal() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


func _look_at_flat(target_pos: Vector3) -> void:
	var look_pos: Vector3 = Vector3(target_pos.x, global_position.y, target_pos.z)
	if global_position.distance_squared_to(look_pos) > 0.001:
		look_at(look_pos, Vector3.UP)


func _flat_distance_to(target_pos: Vector3) -> float:
	var diff: Vector3 = target_pos - global_position
	diff.y = 0.0
	return diff.length()


func _pick_patrol_point() -> void:
	var radius: float = stats.patrol_radius if stats != null else 5.0
	var angle: float = randf() * TAU
	var distance: float = randf_range(1.0, radius)
	_patrol_target = _spawn_position + Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)


## Avisa a Events y reproduce animación de muerte antes de borrarse.
func _on_died() -> void:
	if _state == State.DEAD:
		return
	_state = State.DEAD
	remove_from_group(SpawnLimit.GROUP)
	collision_layer = 0
	set_physics_process(false)
	Events.enemy_died.emit(self)
	_play_sound(stats.death_sound)
	if _anim != null and _anim.has_animation("die"):
		_anim.play("die")
		await _anim.animation_finished
	queue_free()


## Suena en la posición del enemigo (se oye más fuerte de cerca).
func _play_sound(sound: SoundSet) -> void:
	Sfx.play_3d(sound, global_position, self)
