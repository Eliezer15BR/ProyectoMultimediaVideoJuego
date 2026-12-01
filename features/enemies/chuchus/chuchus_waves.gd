class_name ChuchusWaves
extends Node
## Oleadas de apoyo de General ChuChus: enemigos con palo en Fase 1 y monos en
## Fase 3. Cantidades e intervalos en data/bosses/chuchus.tres.
## Lo crea y controla chuchus_phases.gd (llamadas hacia abajo).

const CLUB_SCENE: String = "res://features/enemies/club/club.tscn"
const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
## Radio del círculo alrededor de ChuChus donde aparecen los enemigos con palo, en m.
const CLUB_RING_RADIUS: float = 6.0
## Radio del círculo donde aparecen los monos, en m.
const MONKEY_RING_RADIUS: float = 7.5
## Variación al azar del ángulo de cada enemigo dentro del círculo, en radianes.
const RING_ANGLE_JITTER: float = 0.2
## Altura de aparición para que no se hundan en el suelo.
const SPAWN_HEIGHT: float = 0.1

var _boss: Node3D = null
var _stats: ChuchusStats = null
var _scene_path: String = ""
var _count: int = 0
var _radius: float = 0.0
var _timer: Timer = null


func setup(boss: Node3D, stats: ChuchusStats) -> void:
	_boss = boss
	_stats = stats
	_timer = Timer.new()
	_timer.timeout.connect(_spawn_wave)
	add_child(_timer)


## Fase 1: suelta enemigos con palo ahora y luego cada phase1_club_interval s.
func start_phase1() -> void:
	_start(CLUB_SCENE, _stats.phase1_club_count, _stats.phase1_club_interval, CLUB_RING_RADIUS)


## Fase 3: suelta monos ahora y luego cada phase3_monkey_interval s.
func start_phase3() -> void:
	_start(
		MONKEY_SCENE, _stats.phase3_monkey_count, _stats.phase3_monkey_interval, MONKEY_RING_RADIUS
	)


## Detiene las oleadas (al pasar a Fase 2 o al morir).
func stop() -> void:
	if _timer != null:
		_timer.stop()


func _start(scene_path: String, count: int, interval: float, radius: float) -> void:
	stop()
	if count <= 0:
		return
	_scene_path = scene_path
	_count = count
	_radius = radius
	_spawn_wave()
	_timer.start(interval)


## Coloca _count enemigos en círculo alrededor de ChuChus.
func _spawn_wave() -> void:
	var packed: PackedScene = load(_scene_path) as PackedScene
	var level_root: Node = get_tree().current_scene
	if packed == null or level_root == null or _boss == null:
		return
	for i: int in _count:
		if not SpawnLimit.can_spawn(get_tree()):
			break
		var angle: float = float(i) / float(_count) * TAU
		angle += randf_range(-RING_ANGLE_JITTER, RING_ANGLE_JITTER)
		var enemy: Node3D = packed.instantiate() as Node3D
		SpawnLimit.register(enemy)
		enemy.set("follow_mode", EnemyBase.FollowMode.FOLLOWER)
		level_root.add_child(enemy)
		var offset: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * _radius
		enemy.global_position = _boss.global_position + offset + Vector3.UP * SPAWN_HEIGHT
