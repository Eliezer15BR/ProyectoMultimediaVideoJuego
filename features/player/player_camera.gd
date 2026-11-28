extends Node3D
## Cámara en tercera persona estilo shooter. Va en el nodo CameraPivot.
## El mouse gira al cuerpo del jugador a los lados (así W va hacia donde
## miras) y gira este pivote arriba/abajo, con límites.

@onready var _player: CharacterBody3D = get_parent()


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseMotion:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var motion: InputEventMouseMotion = event
	var stats: PlayerStats = _player.stats
	_player.rotate_y(-motion.relative.x * stats.mouse_sensitivity)
	rotation.x = clampf(
		rotation.x - motion.relative.y * stats.mouse_sensitivity,
		deg_to_rad(stats.pitch_min_degrees),
		deg_to_rad(stats.pitch_max_degrees)
	)
