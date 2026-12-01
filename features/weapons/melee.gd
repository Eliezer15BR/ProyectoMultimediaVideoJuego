class_name Melee
extends Node3D
## Cuerpo a cuerpo del jugador: un golpe por clic, con espera entre golpes.
## El golpe es un rayo corto que sale del pecho hacia donde mira el cuerpo.
## El jugador le asigna "shooter" (llamada hacia abajo).
## No tiene modelo propio: el golpe se ve con la animación "melee" del personaje.

## Avisa que dio un golpe (lo escucha la animación del jugador).
signal swung

## Capas que detecta el golpe: 1 world y 3 enemies (docs/capas_colision.md).
const HIT_MASK: int = 0b101
## Altura del pecho desde los pies, de donde sale el golpe.
const CHEST_HEIGHT: float = 1.2
const SWING_SOUND: SoundSet = preload("res://data/audio/knife_swing.tres")

@export var stats: MeleeStats

## Cuerpo que golpea, para que el rayo no lo toque (lo asigna el jugador).
var shooter: CollisionObject3D

@onready var _cooldown_timer: Timer = $CooldownTimer


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		try_hit()


## Golpea si ya pasó la espera desde el golpe anterior.
func try_hit() -> void:
	if not _cooldown_timer.is_stopped():
		return
	_cooldown_timer.start(stats.cooldown)
	swung.emit()
	Sfx.play_2d(SWING_SOUND, self)
	var hit: Dictionary = _cast_ray()
	if hit.is_empty():
		return
	var health: HealthComponent = hit.collider.get_node_or_null("HealthComponent")
	if health != null:
		health.take_damage(stats.damage)


## Rayo corto desde el pecho hacia adelante del cuerpo del jugador.
func _cast_ray() -> Dictionary:
	var from: Vector3 = shooter.global_position + Vector3.UP * CHEST_HEIGHT
	var to: Vector3 = from - shooter.global_basis.z * stats.max_range
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, HIT_MASK)
	query.exclude = [shooter.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)
