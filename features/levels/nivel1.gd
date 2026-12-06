extends Node3D
## Nivel 1: Infiltración en el Chapare.
## Las piezas (suelo, zonas, coberturas, marcadores, triggers y muros) ya están
## guardadas en nivel1.tscn, con los IDs de niveles.json como nombre.
## Este script solo añade la lógica del Nivel 1:
##   - Al empezar: pone un enemigo en cada marcador de enemigo y la Docmasita
##     en UNO de sus candidatos al azar (docs/decisiones.md).
##   N1_T_LEOJOBS → aparece Leojobs en N1_BOSS_LEOJOBS (una sola vez)
##   N1_T_FIN     → carga el Nivel 2, solo si Leojobs ya murió
##   Cada cierto tiempo salen monos por los lados (data/levels/nivel1_stats.tres).

## Escena de enemigo según el "tipo" del marcador (metadato del JSON).
## Leojobs no está aquí: aparece con su trigger.
const ENEMY_SCENES: Dictionary = {
	"palo": "res://features/enemies/club/club.tscn",
	"armado": "res://features/enemies/armed/armed.tscn",
}
const LEOJOBS_SCENE: String = "res://features/enemies/leojobs/leojobs.tscn"
const DOCMASITA_SCENE: String = "res://features/pickups/docmasita_pickup.tscn"
const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
## Prefijo de los marcadores candidatos a Docmasita en niveles.json.
const DOCMASITA_PREFIX: String = "N1_D"
const STATS: LevelStats = preload("res://data/levels/nivel1_stats.tres")
## Distancia al centro del camino (eje X) desde la que salen los monos, en metros.
const MONKEY_SIDE_MIN_X: float = 21.0
const MONKEY_SIDE_MAX_X: float = 26.0
## Cuánto se separan los monos del jugador a lo largo del camino (eje Z).
const MONKEY_Z_SPREAD: float = 16.0
## Límites del camino en Z para no aparecer fuera del mapa.
const LEVEL_MIN_Z: float = -345.0
const LEVEL_MAX_Z: float = -8.0
## Z por defecto si no se encuentra al jugador (mitad del nivel).
const LEVEL_MID_Z: float = -150.0
## Altura de aparición para que no se hundan en el suelo.
const SPAWN_HEIGHT: float = 0.1

var _leojobs_defeated: bool = false
var _leojobs_spawned: bool = false
var _completed: bool = false
var _monkey_wave_timer: Timer = null


func _ready() -> void:
	add_child(LevelAudio.new(STATS))
	add_child(LevelCollisions.new($Landscape, $Scenery))
	$N1_T_LEOJOBS.body_entered.connect(_on_leojobs_trigger_entered)
	$N1_T_FIN.body_entered.connect(_on_fin_trigger_entered)
	Events.enemy_died.connect(_on_enemy_died)
	_spawn_enemies()
	_spawn_docmasita()
	_start_monkey_waves()


## Inicia el timer de oleadas de monos (cantidad e intervalo en nivel1_stats.tres).
func _start_monkey_waves() -> void:
	if STATS.monkey_wave_count <= 0:
		return
	_monkey_wave_timer = Timer.new()
	_monkey_wave_timer.name = "MonkeyWaveTimer"
	_monkey_wave_timer.wait_time = STATS.monkey_wave_interval
	_monkey_wave_timer.autostart = true
	_monkey_wave_timer.timeout.connect(_spawn_ambient_monkeys)
	add_child(_monkey_wave_timer)


## Pone un enemigo encima de cada marcador cuyo "tipo" esté en ENEMY_SCENES.
func _spawn_enemies() -> void:
	for child: Node in get_children():
		var marker: Marker3D = child as Marker3D
		if marker == null:
			continue
		var type: String = marker.get_meta("tipo", "")
		if ENEMY_SCENES.has(type):
			_spawn_at(ENEMY_SCENES[type], marker)


## Elige uno de los candidatos N1_Dxx al azar y pone ahí la Docmasita.
func _spawn_docmasita() -> void:
	var candidates: Array[Marker3D] = []
	for child: Node in get_children():
		if child is Marker3D and child.name.begins_with(DOCMASITA_PREFIX):
			candidates.append(child)
	if not candidates.is_empty():
		_spawn_at(DOCMASITA_SCENE, candidates.pick_random())


## Instancia la escena en la posición del marcador y la agrega al nivel.
func _spawn_at(scene_path: String, marker: Marker3D) -> void:
	var scene: PackedScene = load(scene_path)
	if scene == null:
		return
	var node: Node3D = scene.instantiate()
	add_child(node)
	node.global_position = marker.global_position


## Cuando el jugador cruza N1_T_LEOJOBS, aparece Leojobs (una sola vez).
func _on_leojobs_trigger_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not _leojobs_spawned:
		_leojobs_spawned = true
		_spawn_at(LEOJOBS_SCENE, $N1_BOSS_LEOJOBS)


## Cuando el jugador cruza N1_T_FIN, pasa a la cinemática 2 solo si Leojobs cayó.
func _on_fin_trigger_entered(body: Node3D) -> void:
	if _completed or not body.is_in_group("player") or not _leojobs_defeated:
		return
	_completed = true
	if _monkey_wave_timer != null:
		_monkey_wave_timer.stop()
	var health: HealthComponent = body.get_node_or_null("HealthComponent") as HealthComponent
	if health != null:
		health.invulnerable = true
	Events.level_completed.emit("nivel1")
	Game.cutscenes.change_level_with_cutscene("nivel2", "nivel2_intro", "level1_pre_cutscene_delay")


## Escucha enemy_died para saber cuándo cae Leojobs.
func _on_enemy_died(enemy: Node) -> void:
	if enemy.is_in_group("leojobs"):
		_leojobs_defeated = true


## Suelta una oleada de monos por los dos lados del camino, cerca del
## jugador, y los pone a perseguirlo.
func _spawn_ambient_monkeys() -> void:
	var packed: PackedScene = load(MONKEY_SCENE)
	if packed == null:
		return
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	var base_z: float = player.global_position.z if player != null else LEVEL_MID_Z
	for i: int in STATS.monkey_wave_count:
		if not SpawnLimit.can_spawn(get_tree()):
			break
		var monkey: EnemyBase = packed.instantiate() as EnemyBase
		if monkey == null:
			continue
		var side_sign: float = -1.0 if i % 2 == 0 else 1.0
		var x: float = side_sign * randf_range(MONKEY_SIDE_MIN_X, MONKEY_SIDE_MAX_X)
		var z_offset: float = randf_range(-MONKEY_Z_SPREAD, MONKEY_Z_SPREAD)
		var z: float = clampf(base_z + z_offset, LEVEL_MIN_Z, LEVEL_MAX_Z)
		SpawnLimit.register(monkey)
		add_child(monkey)
		monkey.global_position = Vector3(x, SPAWN_HEIGHT, z)
		if player != null:
			monkey.start_chase()
