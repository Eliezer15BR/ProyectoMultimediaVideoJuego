class_name PlayerSounds
extends Node
## Sonidos del jugador: pasos (según la distancia recorrida en el suelo),
## salto, daño recibido y la Docmasita. Lo crea player.gd en _ready() como
## hijo directo, con el nombre "PlayerSounds".

## Metros que recorre el jugador entre un paso y el siguiente.
const STEP_DISTANCE: float = 1.8
const JUMP_SOUND: SoundSet = preload("res://data/audio/player_jump.tres")
const HURT_SOUND: SoundSet = preload("res://data/audio/player_hurt.tres")
const DOCMASITA_SOUND: SoundSet = preload("res://data/audio/docmasita.tres")

## Pasos que suenan (hierba por defecto; cada nivel puede cambiarlos).
var footstep_sound: SoundSet = preload("res://data/audio/footsteps_grass.tres")

var _player: CharacterBody3D
var _last_health: int = 0
var _was_on_floor: bool = true
var _walked: float = 0.0


func _init() -> void:
	name = "PlayerSounds"


func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	var health: HealthComponent = _player.get_node("HealthComponent")
	_last_health = health.health
	health.health_changed.connect(_on_health_changed)
	Events.docmasita_activated.connect(_on_docmasita_activated)


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	var on_floor: bool = _player.is_on_floor()
	if _was_on_floor and not on_floor and _player.velocity.y > 0.0:
		Sfx.play_2d(JUMP_SOUND, self)
	_was_on_floor = on_floor
	if on_floor:
		_count_steps(delta)


## Suma la distancia caminada; cada STEP_DISTANCE metros suena un paso.
func _count_steps(delta: float) -> void:
	var flat_speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	_walked += flat_speed * delta
	if _walked >= STEP_DISTANCE:
		_walked = 0.0
		Sfx.play_2d(footstep_sound, self)


func _on_health_changed(current: int, _maximum: int) -> void:
	if current < _last_health and current > 0:
		Sfx.play_2d(HURT_SOUND, self)
	_last_health = current


func _on_docmasita_activated(_duration: float) -> void:
	Sfx.play_2d(DOCMASITA_SOUND, self)
