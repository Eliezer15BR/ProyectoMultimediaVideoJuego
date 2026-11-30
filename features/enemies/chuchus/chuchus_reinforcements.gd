class_name ChuchusReinforcements
extends RefCounted
## Busca las reservas de planta e instancia los guardias y monos de la Fase 2.

const GUARD_SCENE: String = "res://features/enemies/armed/armed.tscn"
const GUARD_STATS: String = "res://data/enemies/guard.tres"
const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
const MONKEY_STATS: String = "res://data/enemies/monkey.tres"


## Busca el marcador "cajas_planta" más cercano a boss_pos; si no existe, devuelve fallback.
static func find_reserve_position(scene: Node, boss_pos: Vector3, fallback: Vector3) -> Vector3:
	if scene == null:
		return fallback
	var best_pos: Vector3 = fallback
	var best_dist: float = INF
	for child: Node in scene.get_children():
		var marker: Marker3D = child as Marker3D
		if marker == null or marker.get_meta("tipo", "") != "cajas_planta":
			continue
		var dist: float = boss_pos.distance_squared_to(marker.global_position)
		if dist < best_dist:
			best_dist = dist
			best_pos = marker.global_position
	return best_pos


## Instancia los guardias y monos en los marcadores N2_R01..N2_R08 y devuelve cuántos creó.
static func spawn_all(scene: Node, stats: ChuchusStats, group_name: String) -> int:
	if scene == null:
		return 0
	var guard_packed: PackedScene = load(GUARD_SCENE) as PackedScene
	var guard_res: Resource = load(GUARD_STATS)
	var monkey_packed: PackedScene = load(MONKEY_SCENE) as PackedScene
	var monkey_res: Resource = load(MONKEY_STATS)
	var count: int = 0
	for child: Node in scene.get_children():
		var marker: Marker3D = child as Marker3D
		if marker == null:
			continue
		var kind: String = str(marker.get_meta("tipo", ""))
		if kind == "guardia":
			count += _spawn_one(
				scene, guard_packed, guard_res, marker.global_position, stats, group_name
			)
		elif kind == "mono":
			count += _spawn_one(
				scene, monkey_packed, monkey_res, marker.global_position, stats, group_name
			)
	return count


static func _spawn_one(
	scene: Node,
	packed: PackedScene,
	base_stats: Resource,
	pos: Vector3,
	boss_stats: ChuchusStats,
	group_name: String
) -> int:
	if packed == null:
		return 0
	var enemy: Node3D = packed.instantiate() as Node3D
	enemy.set("stats", _make_arena_stats(base_stats, boss_stats))
	enemy.position = pos
	enemy.add_to_group(group_name)
	scene.add_child(enemy)
	return 1


## Copia las stats del refuerzo en memoria para ajustar su radar en la arena.
static func _make_arena_stats(base_stats: Resource, boss_stats: ChuchusStats) -> Resource:
	if base_stats == null or boss_stats == null:
		return base_stats
	var copy: Resource = base_stats.duplicate()
	var is_ranged: bool = float(copy.get("projectile_speed")) > 0.0
	var radar: float = (
		boss_stats.guard_radar_range if is_ranged else boss_stats.reinforcement_detection_range
	)
	copy.set("detection_range", radar)
	copy.set("lose_target_range", radar + boss_stats.reinforcement_lose_target_margin)
	if is_ranged:
		copy.set("attack_range", radar)
	return copy
