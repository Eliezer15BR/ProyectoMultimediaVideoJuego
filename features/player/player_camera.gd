extends Node3D
## Cámara en tercera persona estilo shooter. Va en el nodo CameraPivot.
## El mouse o el stick derecho giran al cuerpo del jugador a los lados
## (así W va hacia donde miras) y giran este pivote arriba/abajo, con límites.

@onready var _player: CharacterBody3D = get_parent()
@onready var _camera: Camera3D = $SpringArm3D/Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Mouse: gira según cuántos píxeles se movió.
func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseMotion:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var motion: InputEventMouseMotion = event
	# La del menú Configuraciones; si nunca se guardó, la de player_stats.tres.
	var sensitivity: float = SettingsStore.current_mouse_sensitivity(
		_player.stats.mouse_sensitivity
	)
	_look(motion.relative.x * sensitivity, motion.relative.y * sensitivity)


func _process(delta: float) -> void:
	_update_zoom(delta)
	_look_with_stick(delta)


## Mantener aim acerca la cámara (baja el FOV) poco a poco; al soltar, vuelve.
func _update_zoom(delta: float) -> void:
	var stats: PlayerStats = _player.stats
	var target: float = stats.aim_fov if Input.is_action_pressed("aim") else stats.normal_fov
	_camera.fov = lerpf(_camera.fov, target, minf(stats.aim_zoom_speed * delta, 1.0))


## Stick derecho: gira cada frame según cuánto está inclinado.
func _look_with_stick(delta: float) -> void:
	var stick: Vector2 = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if stick == Vector2.ZERO:
		return
	var speed: float = _player.stats.joystick_look_speed * delta
	_look(stick.x * speed, stick.y * speed)


## Gira el cuerpo a los lados (yaw) y el pivote arriba/abajo (pitch), en radianes.
func _look(yaw: float, pitch: float) -> void:
	var stats: PlayerStats = _player.stats
	_player.rotate_y(-yaw)
	rotation.x = clampf(
		rotation.x - pitch, deg_to_rad(stats.pitch_min_degrees), deg_to_rad(stats.pitch_max_degrees)
	)
