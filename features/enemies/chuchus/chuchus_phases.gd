class_name ChuchusPhases
extends Node
## Controla las fases de General ChuChus: anuncios al HUD, lógica de Fase 2
## (escudo, retirada a reservas, espera lanzando y 8 refuerzos) y Fase 3 (rugido y +20%).

signal phase_transition(new_phase: int)
signal retreat_arrived
signal phase2_throw_requested(player: Node3D)
signal roar_finished

const BOSS_NAME: String = "General ChuChus"
const REINFORCEMENT_GROUP: String = "chuchus_reinforcement"
const RETREAT_ARRIVE_DIST: float = 2.0
const ROAR_ANIM_SPEED: float = 2.5
const ROAR_FALLBACK_TIME: float = 2.0
const CLUB_SCENE: String = "res://features/enemies/club/club.tscn"
const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
const PHASE1_CLUB_COUNT: int = 5
const PHASE1_CLUB_INTERVAL: float = 20.0
const PHASE3_MONKEY_COUNT: int = 5
const PHASE3_MONKEY_INTERVAL: float = 15.0

var phase: int = 1

var _boss: CharacterBody3D = null
var _stats: ChuchusStats = null
var _health: HealthComponent = null
var _anim: AnimationPlayer = null
var _spawn_pos: Vector3 = Vector3.ZERO
var _retreat_target: Vector3 = Vector3.ZERO
var _alive_reinforcements: int = 0
var _roar_elapsed: float = 0.0
var _roar_duration: float = ROAR_FALLBACK_TIME
var _club_timer: Timer = null
var _monkey_timer: Timer = null


## Recibe las referencias del jefe (llamada hacia abajo desde chuchus.gd).
func setup(
	boss: CharacterBody3D, stats: ChuchusStats, health: HealthComponent, anim: AnimationPlayer
) -> void:
	_boss = boss
	_stats = stats
	_health = health
	_anim = anim
	_spawn_pos = boss.global_position
	_health.health_changed.connect(_on_health_changed)
	Events.enemy_died.connect(_on_enemy_died)


## Anuncia fase y vida inicial en el HUD cuando la escena termina de cargar.
func announce_initial() -> void:
	if _health == null or _health.is_dead():
		return
	Events.boss_phase_changed.emit(BOSS_NAME, phase)
	Events.boss_health_changed.emit(BOSS_NAME, _health.health, _health.max_health)
	_spawn_phase1_clubs()


func get_speed_multiplier() -> float:
	return _stats.phase3_speed_multiplier if phase == 3 and _stats != null else 1.0


func get_damage_multiplier() -> float:
	return _stats.phase3_damage_multiplier if phase == 3 and _stats != null else 1.0


func get_throw_range_multiplier() -> float:
	return _stats.phase2_throw_range_multiplier if phase == 2 and _stats != null else 1.0


## Corre hacia la reserva de planta en Fase 2; emite retreat_arrived al llegar.
func process_retreat() -> void:
	if ChuchusMotion.flat_distance(_boss.global_position, _retreat_target) <= RETREAT_ARRIVE_DIST:
		_boss.velocity = Vector3(0.0, _boss.velocity.y, 0.0)
		retreat_arrived.emit()
		return
	ChuchusMotion.play_anim(_anim, "run")
	ChuchusMotion.move_towards(_boss, _retreat_target, _stats.move_speed)


## Mantiene a ChuChus en la reserva mirando al jugador y lanza objetos en rango ampliado.
func process_phase2_hold(player: Node3D, thrower: ChuchusThrower) -> void:
	_boss.velocity = Vector3(0.0, _boss.velocity.y, 0.0)
	if player == null:
		ChuchusMotion.play_anim(_anim, "idle")
		return
	ChuchusMotion.look_at_flat(_boss, player.global_position)
	var dist: float = ChuchusMotion.flat_distance(_boss.global_position, player.global_position)
	if thrower.can_throw(dist, get_throw_range_multiplier()):
		phase2_throw_requested.emit(player)
		return
	ChuchusMotion.play_anim(_anim, "idle")


## Avanza el temporizador del rugido de Fase 3 y avisa al terminar.
func process_roar(delta: float) -> void:
	_roar_elapsed += delta
	if _roar_elapsed >= _roar_duration:
		roar_finished.emit()


func clear_visuals() -> void:
	if _club_timer != null:
		_club_timer.stop()
	if _monkey_timer != null:
		_monkey_timer.stop()
	ChuchusPhaseVisuals.set_phase_aura(_boss, 0)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit(BOSS_NAME, current, maximum)
	if phase == 1 and _stats != null and current <= _stats.phase2_health_threshold:
		_enter_phase2()


func _on_enemy_died(enemy: Node) -> void:
	if phase != 2 or not enemy.is_in_group(REINFORCEMENT_GROUP):
		return
	_alive_reinforcements = maxi(_alive_reinforcements - 1, 0)
	if _alive_reinforcements == 0:
		_enter_phase3()


func _enter_phase2() -> void:
	phase = 2
	if _club_timer != null:
		_club_timer.stop()
	_health.invulnerable = true
	ChuchusPhaseVisuals.set_phase_aura(_boss, 2)
	Events.boss_phase_changed.emit(BOSS_NAME, 2)
	_spawn_reinforcements.call_deferred()
	_retreat_target = ChuchusReinforcements.find_reserve_position(
		get_tree().current_scene, _boss.global_position, _spawn_pos
	)
	phase_transition.emit(2)


func _spawn_reinforcements() -> void:
	_alive_reinforcements = ChuchusReinforcements.spawn_all(
		get_tree().current_scene, _stats, REINFORCEMENT_GROUP
	)
	if _alive_reinforcements == 0 and phase == 2:
		_enter_phase3()


func _enter_phase3() -> void:
	phase = 3
	_health.reset()
	_health.invulnerable = false
	ChuchusPhaseVisuals.set_phase_aura(_boss, 3)
	Events.boss_phase_changed.emit(BOSS_NAME, 3)
	Events.boss_health_changed.emit(BOSS_NAME, _health.max_health, _health.max_health)
	_roar_elapsed = 0.0
	_roar_duration = ROAR_FALLBACK_TIME
	if _anim != null and _anim.has_animation("phase_change"):
		_anim.play("phase_change", -1.0, ROAR_ANIM_SPEED)
		_roar_duration = _anim.get_animation("phase_change").length / ROAR_ANIM_SPEED
	_start_phase3_monkeys()
	phase_transition.emit(3)


func _spawn_phase1_clubs() -> void:
	_spawn_ring(CLUB_SCENE, PHASE1_CLUB_COUNT, 6.0)
	_club_timer = Timer.new()
	_club_timer.name = "Phase1ClubTimer"
	_club_timer.wait_time = PHASE1_CLUB_INTERVAL
	_club_timer.autostart = true
	_club_timer.timeout.connect(_on_phase1_club_timeout)
	add_child(_club_timer)


func _on_phase1_club_timeout() -> void:
	if phase == 1 and _boss != null and not _health.is_dead():
		_spawn_ring(CLUB_SCENE, PHASE1_CLUB_COUNT, 6.0)


func _start_phase3_monkeys() -> void:
	_spawn_ring(MONKEY_SCENE, PHASE3_MONKEY_COUNT, 7.5)
	_monkey_timer = Timer.new()
	_monkey_timer.name = "Phase3MonkeyTimer"
	_monkey_timer.wait_time = PHASE3_MONKEY_INTERVAL
	_monkey_timer.autostart = true
	_monkey_timer.timeout.connect(_on_phase3_monkey_timeout)
	add_child(_monkey_timer)


func _on_phase3_monkey_timeout() -> void:
	if phase == 3 and _boss != null and not _health.is_dead():
		_spawn_ring(MONKEY_SCENE, PHASE3_MONKEY_COUNT, 7.5)


func _spawn_ring(scene_path: String, count: int, radius: float) -> void:
	if _boss == null or not ResourceLoader.exists(scene_path):
		return
	var packed: PackedScene = load(scene_path) as PackedScene
	var level_root: Node = get_tree().current_scene
	if packed == null or level_root == null:
		return
	for i: int in count:
		var ang: float = (float(i) / float(count)) * TAU + randf_range(-0.2, 0.2)
		var inst: Node3D = packed.instantiate() as Node3D
		if inst == null:
			continue
		level_root.add_child(inst)
		inst.global_position = _boss.global_position + Vector3(cos(ang) * radius, 0.1, sin(ang) * radius)
