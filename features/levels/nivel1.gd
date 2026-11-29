extends Node3D
## Nivel 1: Infiltración en el Chapare.
## Gestiona los triggers del nivel:
##   N1_T_START  → solo marca el inicio (ya está en la escena)
##   N1_T_LEOJOBS → activa a Leojobs cuando el jugador cruza el umbral
##   N1_T_FIN    → carga el Nivel 2 (con condición: Leojobs debe estar muerto)
## Los nodos del nivel se crean en el editor de Godot usando el constructor
## de niveles (features/levels/level_builder.gd) con data/levels/niveles.json.

## Escenas de los enemigos que este nivel puede instanciar.
const CLUB_SCENE: String = "res://features/enemies/club/club.tscn"
const ARMED_SCENE: String = "res://features/enemies/armed/armed.tscn"
const LEOJOBS_SCENE: String = "res://features/enemies/leojobs/leojobs.tscn"

var _leojobs_defeated: bool = false
var _leojobs_spawned: bool = false

@onready var _trigger_leojobs: Area3D = $N1_T_LEOJOBS
@onready var _trigger_fin: Area3D = $N1_T_FIN
# Punto de aparición de Leojobs (Marker3D con nombre N1_BOSS_LEOJOBS).
@onready var _leojobs_spawn: Marker3D = $N1_BOSS_LEOJOBS


func _ready() -> void:
	_trigger_leojobs.body_entered.connect(_on_leojobs_trigger_entered)
	_trigger_fin.body_entered.connect(_on_fin_trigger_entered)
	Events.enemy_died.connect(_on_enemy_died)


## Cuando el jugador cruza N1_T_LEOJOBS, aparece Leojobs (una sola vez).
func _on_leojobs_trigger_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not _leojobs_spawned:
		_leojobs_spawned = true
		_spawn_leojobs()


## Cuando el jugador cruza N1_T_FIN, pasa al Nivel 2 solo si Leojobs cayó.
## Mientras Leojobs no esté muerto, no hace nada.
func _on_fin_trigger_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if _leojobs_defeated:
		Game.change_level("nivel2")


## Instancia a Leojobs en su Marker3D y conecta su muerte.
func _spawn_leojobs() -> void:
	var scene: PackedScene = load(LEOJOBS_SCENE)
	if scene == null:
		return
	var leojobs: Node3D = scene.instantiate()
	add_child(leojobs)
	leojobs.global_position = _leojobs_spawn.global_position


## Escucha enemy_died para saber cuándo cae Leojobs.
func _on_enemy_died(enemy: Node) -> void:
	if enemy.is_in_group("leojobs"):
		_leojobs_defeated = true
