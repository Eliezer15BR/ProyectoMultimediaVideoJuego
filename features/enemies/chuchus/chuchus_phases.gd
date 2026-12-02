class_name ChuchusPhases
extends Node
## Controla las fases de General ChuChus: anuncios al HUD, lógica de Fase 2
## (escudo, retirada a reservas, espera lanzando y 8 refuerzos) y Fase 3 (rugido, vida
## llena y +20%). Las oleadas de apoyo las maneja chuchus_waves.gd.

signal phase_transition(new_phase: int)
signal retreat_arrived
signal phase2_throw_requested(player: Node3D)
signal roar_finished

const BOSS_NAME: String = "General ChuChus"
const REINFORCEMENT_GROUP: String = "chuchus_reinforcement"
const RETREAT_ARRIVE_DIST: float = 2.0
const ROAR_ANIM_SPEED: float = 2.5
const ROAR_FALLBACK_TIME: float = 2.0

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
var _waves: ChuchusWaves = null


## Recibe las referencias del jefe (llamada hacia abajo desde chuchus.gd).
func setup(
	boss: CharacterBody3D, stats: ChuchusStats, health: HealthComponent, anim: AnimationPlayer
) -> void:
	_boss = boss
	_stats = stats
	_health = health
	_anim = anim
	_spawn_pos = boss.global_position
	_waves = ChuchusWaves.new()
	add_child(_waves)
	_waves.setup(boss, stats)
	_health.health_changed.connect(_on_health_changed)
	Events.enemy_died.connect(_on_enemy_died)


## Anuncia fase y vida inicial en el HUD cuando la escena termina de cargar.
func announce_initial() -> void:
	if _health == null or _health.is_dead():
		return
	Events.boss_phase_changed.emit(BOSS_NAME, phase)
	Events.boss_health_changed.emit(BOSS_NAME, _health.health, _health.max_health)
	_waves.start_phase1()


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


## Al morir: quita el aura y detiene las oleadas.
func clear_visuals() -> void:
	_waves.stop()
	_show_aura(0)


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
	_waves.stop()
	_health.invulnerable = true
	_show_aura(2)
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
	_health.max_health = _stats.max_health
	_health.reset()
	_health.invulnerable = false
	_show_aura(3)
	Events.boss_phase_changed.emit(BOSS_NAME, 3)
	Events.boss_health_changed.emit(BOSS_NAME, _health.max_health, _health.max_health)
	_roar_elapsed = 0.0
	_roar_duration = ROAR_FALLBACK_TIME
	if _anim != null and _anim.has_animation("phase_change"):
		_anim.play("phase_change", -1.0, ROAR_ANIM_SPEED)
		_roar_duration = _anim.get_animation("phase_change").length / ROAR_ANIM_SPEED
	_waves.start_phase3()
	phase_transition.emit(3)


## Escudo en Fase 2 y aura roja en Fase 3 (nodos de chuchus.tscn); 0 apaga ambos.
func _show_aura(aura_phase: int) -> void:
	_boss.get_node("ShieldAura").visible = aura_phase == 2
	_boss.get_node("RageAura").visible = aura_phase == 3
