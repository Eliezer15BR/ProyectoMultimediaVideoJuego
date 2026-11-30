class_name ChuchusPhases
extends Node
## Controla las fases de General ChuChus: anuncios al HUD, Fase 2 (invulnerable,
## retirada a reservas y 8 refuerzos) y multiplicadores de Fase 3.

signal phase2_started(retreat_pos: Vector3)

const BOSS_NAME: String = "General ChuChus"
const REINFORCEMENT_GROUP: String = "chuchus_reinforcement"
const GUARD_SCENE: String = "res://features/enemies/armed/armed.tscn"
const GUARD_STATS: String = "res://data/enemies/guard.tres"
const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
const MONKEY_STATS: String = "res://data/enemies/monkey.tres"

var phase: int = 1

var _boss: Node3D = null
var _stats: ChuchusStats = null
var _health: HealthComponent = null
var _spawn_pos: Vector3 = Vector3.ZERO
var _alive_reinforcements: int = 0


## Recibe las referencias del jefe (llamada hacia abajo desde chuchus.gd).
func setup(boss: Node3D, stats: ChuchusStats, health: HealthComponent) -> void:
	_boss = boss
	_stats = stats
	_health = health
	_spawn_pos = boss.global_position
	_health.health_changed.connect(_on_health_changed)


## Anuncia fase y vida inicial en el HUD cuando la escena termina de cargar.
func announce_initial() -> void:
	if _health == null or _health.is_dead():
		return
	Events.boss_phase_changed.emit(BOSS_NAME, phase)
	Events.boss_health_changed.emit(BOSS_NAME, _health.health, _health.max_health)


func get_speed_multiplier() -> float:
	if phase == 3 and _stats != null:
		return _stats.phase3_speed_multiplier
	return 1.0


func get_damage_multiplier() -> float:
	if phase == 3 and _stats != null:
		return _stats.phase3_damage_multiplier
	return 1.0


func get_throw_range_multiplier() -> float:
	if phase == 2 and _stats != null:
		return _stats.phase2_throw_range_multiplier
	return 1.0


func clear_visuals() -> void:
	ChuchusPhaseVisuals.set_phase_aura(_boss, 0)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit(BOSS_NAME, current, maximum)
	if phase == 1 and _stats != null and current > 0 and current <= _stats.phase2_health_threshold:
		_enter_phase2()


func _enter_phase2() -> void:
	phase = 2
	_health.invulnerable = true
	ChuchusPhaseVisuals.set_phase_aura(_boss, 2)
	Events.boss_phase_changed.emit(BOSS_NAME, 2)
	_spawn_reinforcements.call_deferred()
	phase2_started.emit(_find_reserve_position())


## Busca el marcador de reserva ("cajas_planta") más cercano; si no hay, usa el inicio.
func _find_reserve_position() -> Vector3:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return _spawn_pos
	var best_pos: Vector3 = _spawn_pos
	var best_dist: float = INF
	for child: Node in scene.get_children():
		var marker: Marker3D = child as Marker3D
		if marker == null or marker.get_meta("tipo", "") != "cajas_planta":
			continue
		var dist: float = _boss.global_position.distance_squared_to(marker.global_position)
		if dist < best_dist:
			best_dist = dist
			best_pos = marker.global_position
	return best_pos


## Instancia los guardias y monos en los marcadores N2_R01..N2_R08 del nivel.
func _spawn_reinforcements() -> void:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	var guard_packed: PackedScene = load(GUARD_SCENE) as PackedScene
	var guard_res: Resource = load(GUARD_STATS)
	var monkey_packed: PackedScene = load(MONKEY_SCENE) as PackedScene
	var monkey_res: Resource = load(MONKEY_STATS)
	for child: Node in scene.get_children():
		var marker: Marker3D = child as Marker3D
		if marker == null:
			continue
		var kind: String = str(marker.get_meta("tipo", ""))
		if kind == "guardia":
			_spawn_enemy(scene, guard_packed, guard_res, marker.global_position)
		elif kind == "mono":
			_spawn_enemy(scene, monkey_packed, monkey_res, marker.global_position)


func _spawn_enemy(scene: Node, packed: PackedScene, stats_res: Resource, pos: Vector3) -> void:
	if packed == null:
		return
	var enemy: Node3D = packed.instantiate() as Node3D
	enemy.set("stats", _make_arena_stats(stats_res))
	enemy.position = pos
	enemy.add_to_group(REINFORCEMENT_GROUP)
	scene.add_child(enemy)
	_alive_reinforcements += 1


## Copia las stats del refuerzo en memoria para que detecte al jugador en toda la arena.
func _make_arena_stats(base_stats: Resource) -> Resource:
	if base_stats == null or _stats == null:
		return base_stats
	var copy: Resource = base_stats.duplicate()
	var radar: float = _stats.reinforcement_detection_range
	copy.set("detection_range", radar)
	copy.set("lose_target_range", radar + 10.0)
	if float(copy.get("projectile_speed")) > 0.0:
		copy.set("attack_range", radar)
	return copy
