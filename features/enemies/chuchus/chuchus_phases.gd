class_name ChuchusPhases
extends Node
## Controla las fases de General ChuChus: anuncios al HUD, Fase 2 (invulnerable,
## retirada a reservas y 8 refuerzos) y Fase 3 (rugido, +20% velocidad y daño melee).

signal phase_transition(new_phase: int, retreat_pos: Vector3)
signal roar_finished

const BOSS_NAME: String = "General ChuChus"
const REINFORCEMENT_GROUP: String = "chuchus_reinforcement"
const ROAR_ANIM_SPEED: float = 2.5
const ROAR_FALLBACK_TIME: float = 2.0

var phase: int = 1

var _boss: Node3D = null
var _stats: ChuchusStats = null
var _health: HealthComponent = null
var _anim: AnimationPlayer = null
var _spawn_pos: Vector3 = Vector3.ZERO
var _alive_reinforcements: int = 0
var _roar_elapsed: float = 0.0
var _roar_duration: float = ROAR_FALLBACK_TIME


## Recibe las referencias del jefe (llamada hacia abajo desde chuchus.gd).
func setup(
	boss: Node3D, stats: ChuchusStats, health: HealthComponent, anim: AnimationPlayer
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


func get_speed_multiplier() -> float:
	return _stats.phase3_speed_multiplier if phase == 3 and _stats != null else 1.0


func get_damage_multiplier() -> float:
	return _stats.phase3_damage_multiplier if phase == 3 and _stats != null else 1.0


func get_throw_range_multiplier() -> float:
	return _stats.phase2_throw_range_multiplier if phase == 2 and _stats != null else 1.0


## Avanza el temporizador del rugido de Fase 3 y avisa al terminar.
func process_roar(delta: float) -> void:
	_roar_elapsed += delta
	if _roar_elapsed >= _roar_duration:
		roar_finished.emit()


func clear_visuals() -> void:
	ChuchusPhaseVisuals.set_phase_aura(_boss, 0)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit(BOSS_NAME, current, maximum)
	if phase == 1 and _stats != null and current > 0 and current <= _stats.phase2_health_threshold:
		_enter_phase2()


func _on_enemy_died(enemy: Node) -> void:
	if phase != 2 or not enemy.is_in_group(REINFORCEMENT_GROUP):
		return
	_alive_reinforcements = maxi(_alive_reinforcements - 1, 0)
	if _alive_reinforcements == 0:
		_enter_phase3()


func _enter_phase2() -> void:
	phase = 2
	_health.invulnerable = true
	ChuchusPhaseVisuals.set_phase_aura(_boss, 2)
	Events.boss_phase_changed.emit(BOSS_NAME, 2)
	_spawn_reinforcements.call_deferred()
	var retreat: Vector3 = ChuchusReinforcements.find_reserve_position(
		get_tree().current_scene, _boss.global_position, _spawn_pos
	)
	phase_transition.emit(2, retreat)


func _spawn_reinforcements() -> void:
	_alive_reinforcements = ChuchusReinforcements.spawn_all(
		get_tree().current_scene, _stats, REINFORCEMENT_GROUP
	)
	if _alive_reinforcements == 0 and phase == 2:
		_enter_phase3()


func _enter_phase3() -> void:
	phase = 3
	_health.invulnerable = false
	ChuchusPhaseVisuals.set_phase_aura(_boss, 3)
	Events.boss_phase_changed.emit(BOSS_NAME, 3)
	_roar_elapsed = 0.0
	_roar_duration = ROAR_FALLBACK_TIME
	if _anim != null and _anim.has_animation("phase_change"):
		_anim.play("phase_change", -1.0, ROAR_ANIM_SPEED)
		_roar_duration = _anim.get_animation("phase_change").length / ROAR_ANIM_SPEED
	phase_transition.emit(3, Vector3.ZERO)
