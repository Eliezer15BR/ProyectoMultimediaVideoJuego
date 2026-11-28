extends Node3D
## Escena de prueba del jugador (solo para probar, no es un nivel).
## Con "pause" (Esc) se suelta o se vuelve a capturar el mouse.


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
