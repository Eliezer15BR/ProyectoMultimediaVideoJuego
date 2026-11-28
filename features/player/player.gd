extends CharacterBody3D
## Jugador (Eliseo): caminar, correr y saltar.
## Los valores vienen de "stats" (data/player/player_stats.tres).

@export var stats: PlayerStats


func _ready() -> void:
	add_to_group("player")


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_try_jump()
	_apply_movement()
	move_and_slide()


## Si está en el aire, la gravedad lo jala hacia abajo.
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


## Salta solo si está en el suelo (no hay doble salto).
func _try_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = stats.jump_velocity


## Lee WASD y mueve al jugador hacia donde mira su cuerpo.
func _apply_movement() -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	var speed: float = _current_speed()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed


## Elige la velocidad según si corre o camina.
func _current_speed() -> float:
	if Input.is_action_pressed("run"):
		return stats.run_speed
	return stats.walk_speed
