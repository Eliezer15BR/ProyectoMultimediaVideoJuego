extends "res://features/levels/level_builder.gd"
## Nivel 2: La hacienda de ChuChus.
## Las piezas base vienen del constructor común (level_builder.gd) y el decorado
## lo genera tools/build_nivel2.gd. Este script gestiona la lógica del nivel:
##   - Al empezar: instancia a General ChuChus en N2_BOSS_CHUCHUS y suma
##     las balas extra de data/levels/nivel2_stats.tres.
##   - Al morir ChuChus: emite Events.level_completed("nivel2").

const CHUCHUS_SCENE: String = "res://features/enemies/chuchus/chuchus.tscn"
const STATS: LevelStats = preload("res://data/levels/nivel2_stats.tres")

var _completed: bool = false


func _ready() -> void:
	super._ready()
	add_child(LevelAudio.new(STATS))
	Events.enemy_died.connect(_on_enemy_died)
	_spawn_chuchus()
	_grant_bonus_ammo.call_deferred()


## Suma las balas extra del Nivel 2 al jugador. El máximo del fusil no cambia.
func _grant_bonus_ammo() -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("add_ammo"):
		player.add_ammo(STATS.bonus_ammo)


## Instancia al jefe final sobre el marcador N2_BOSS_CHUCHUS.
func _spawn_chuchus() -> void:
	var marker: Marker3D = get_node_or_null("N2_BOSS_CHUCHUS") as Marker3D
	if marker == null or not ResourceLoader.exists(CHUCHUS_SCENE):
		return
	var scene: PackedScene = load(CHUCHUS_SCENE) as PackedScene
	if scene == null:
		return
	var boss: Node3D = scene.instantiate() as Node3D
	boss.position = marker.global_position
	add_child(boss)


## Escucha enemy_died para completar el nivel cuando cae General ChuChus.
func _on_enemy_died(enemy: Node) -> void:
	if not _completed and enemy.is_in_group("chuchus"):
		_completed = true
		Events.level_completed.emit("nivel2")
