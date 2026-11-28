extends CharacterBody3D
## Jugador (Eliseo): caminar, correr, saltar y agacharse.
## Los valores vienen de "stats" (data/player/player_stats.tres).

@export var stats: PlayerStats

var _is_crouching: bool = false
## Distancia entre la cabeza y el pivote de la cámara (se calcula al iniciar).
var _camera_below_head: float = 0.0

@onready var _collision: CollisionShape3D = $CollisionShape3D
@onready var _visual: Node3D = $Visual
@onready var _camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
	add_to_group("player")
	_camera_below_head = stats.stand_height - _camera_pivot.position.y


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_update_crouch()
	_try_jump()
	_apply_movement()
	move_and_slide()


## Si está en el aire, la gravedad lo jala hacia abajo.
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


## Salta solo si está en el suelo y de pie (no hay doble salto).
func _try_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor() and not _is_crouching:
		velocity.y = stats.jump_velocity


## Lee WASD y mueve al jugador hacia donde mira su cuerpo.
func _apply_movement() -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	var speed: float = _current_speed()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed


## Elige la velocidad: agachado, corriendo o caminando.
func _current_speed() -> float:
	if _is_crouching:
		return stats.crouch_speed
	if Input.is_action_pressed("run"):
		return stats.run_speed
	return stats.walk_speed


## Mantener crouch agacha. Al soltar, solo se levanta si no hay techo encima.
func _update_crouch() -> void:
	var wants_crouch: bool = Input.is_action_pressed("crouch")
	if wants_crouch == _is_crouching:
		return
	if not wants_crouch and not _can_stand_up():
		return
	_is_crouching = wants_crouch
	_set_height(stats.crouch_height if _is_crouching else stats.stand_height)


## Prueba mover el cuerpo hacia arriba: si choca con algo, no cabe de pie.
func _can_stand_up() -> bool:
	var rise: Vector3 = Vector3.UP * (stats.stand_height - stats.crouch_height)
	return not test_move(global_transform, rise)


## Cambia la altura de la colisión, del placeholder y de la cámara.
func _set_height(height: float) -> void:
	var capsule: CapsuleShape3D = _collision.shape
	capsule.height = height
	_collision.position.y = height / 2.0
	_visual.scale.y = height / stats.stand_height
	_visual.position.y = height / 2.0
	_camera_pivot.position.y = height - _camera_below_head
