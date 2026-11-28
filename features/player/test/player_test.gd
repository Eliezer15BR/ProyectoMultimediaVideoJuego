extends Node3D
## Escena de prueba del jugador (solo para probar, no es un nivel).
## Con "pause" (Esc) se suelta o se vuelve a capturar el mouse.
## Muestra en pantalla la posición y la velocidad del jugador.

@onready var _debug_label: Label = $DebugLayer/DebugLabel


func _process(_delta: float) -> void:
	var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var flat_speed: float = Vector2(player.velocity.x, player.velocity.z).length()
	var pos: Vector3 = player.global_position
	_debug_label.text = (
		"Posición: (%.1f, %.1f, %.1f)   Velocidad: %.1f m/s" % [pos.x, pos.y, pos.z, flat_speed]
	)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
