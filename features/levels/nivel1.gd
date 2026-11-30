extends "res://features/levels/level_builder.gd"
## Nivel 1: Infiltración en el Chapare.
## Las piezas (suelo, zonas, coberturas, marcadores, triggers y muros) las
## crea el constructor común (level_builder.gd) desde niveles.json.
## Este script solo añade lo propio del Nivel 1:
##   - Al empezar: pone un enemigo en cada marcador de enemigo y la Docmasita
##     en UNO de sus candidatos al azar (docs/decisiones.md).
##   N1_T_LEOJOBS → aparece Leojobs en N1_BOSS_LEOJOBS (una sola vez)
##   N1_T_FIN     → carga el Nivel 2, solo si Leojobs ya murió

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
## Monos que salen por los lados del mapa cada MONKEY_WAVE_INTERVAL segundos.
const MONKEY_WAVE_COUNT: int = 6
const MONKEY_WAVE_INTERVAL: float = 15.0

var _leojobs_defeated: bool = false
var _leojobs_spawned: bool = false
var _monkey_wave_timer: Timer = null


func _ready() -> void:
	super._ready()
	$N1_T_LEOJOBS.body_entered.connect(_on_leojobs_trigger_entered)
	$N1_T_FIN.body_entered.connect(_on_fin_trigger_entered)
	Events.enemy_died.connect(_on_enemy_died)
	_spawn_enemies()
	_spawn_docmasita()
	_start_monkey_waves()


## Inicia el timer que suelta 6 monos por los lados del mapa cada 30 s.
func _start_monkey_waves() -> void:
	_monkey_wave_timer = Timer.new()
	_monkey_wave_timer.name = "MonkeyWaveTimer"
	_monkey_wave_timer.wait_time = MONKEY_WAVE_INTERVAL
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


## Cuando el jugador cruza N1_T_FIN, pasa al Nivel 2 solo si Leojobs cayó.
func _on_fin_trigger_entered(body: Node3D) -> void:
	if body.is_in_group("player") and _leojobs_defeated:
		Events.level_completed.emit("nivel1")
		Game.change_level("nivel2")


## Escucha enemy_died para saber cuándo cae Leojobs.
func _on_enemy_died(enemy: Node) -> void:
	if enemy.is_in_group("leojobs"):
		_leojobs_defeated = true


## Suelta MONKEY_WAVE_COUNT (6) monos desde los bordes laterales del mapa
## cerca de la zona del jugador para que salgan de la selva y lo ataquen.
## Se llama cada MONKEY_WAVE_INTERVAL (15) segundos automáticamente.
func _spawn_ambient_monkeys() -> void:
	var packed: PackedScene = load(MONKEY_SCENE)
	if packed == null:
		return
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	var base_z: float = player.global_position.z if player != null else -150.0
	for i: int in MONKEY_WAVE_COUNT:
		var m: EnemyBase = packed.instantiate() as EnemyBase
		if m == null:
			continue
		var side_sign: float = -1.0 if i % 2 == 0 else 1.0
		var x: float = side_sign * randf_range(21.0, 26.0)
		var z: float = clampf(base_z + randf_range(-16.0, 16.0), -345.0, -8.0)
		add_child(m)
		m.global_position = Vector3(x, 0.1, z)
		if player != null:
			m._state = EnemyBase.State.CHASE
