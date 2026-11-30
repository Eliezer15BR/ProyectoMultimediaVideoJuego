class_name Melee
extends Node3D
## Cuerpo a cuerpo del jugador: un golpe por clic, con espera entre golpes.
## El golpe es un rayo corto que sale del pecho hacia donde mira el cuerpo.
## El jugador le asigna "shooter" (llamada hacia abajo).

## Avisa que dio un golpe (lo escucha la animación del jugador).
signal swung

## Capas que detecta el golpe: 1 world y 3 enemies (docs/capas_colision.md).
const HIT_MASK: int = 0b101
## Altura del pecho desde los pies, de donde sale el golpe.
const CHEST_HEIGHT: float = 1.2
## Cuánto avanza el placeholder al golpear y cuánto tarda (solo visual).
const PUNCH_DISTANCE: float = 0.3
const PUNCH_TIME: float = 0.08

@export var stats: MeleeStats

## Cuerpo que golpea, para que el rayo no lo toque (lo asigna el jugador).
var shooter: CollisionObject3D

@onready var _cooldown_timer: Timer = $CooldownTimer
@onready var _visual: Node3D = $Visual


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		try_hit()


## Golpea si ya pasó la espera desde el golpe anterior.
func try_hit() -> void:
	if not _cooldown_timer.is_stopped():
		return
	_cooldown_timer.start(stats.cooldown)
	swung.emit()
	_play_punch()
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


## El placeholder va hacia adelante y vuelve, para que se note el golpe.
func _play_punch() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_visual, "position:z", -PUNCH_DISTANCE, PUNCH_TIME)
	tween.tween_property(_visual, "position:z", 0.0, PUNCH_TIME)
