class_name TacticalButton
extends Button
## Botón de los menús. El estilo (colores, fuente, tamaño) está en la escena;
## este script solo agrega el sonido de clic y, si grow_on_hover es true,
## un pequeño crecimiento al pasar el mouse o tener el foco.

const CLICK_SOUND: SoundSet = preload("res://data/audio/ui_click.tres")
const HOVER_SCALE: Vector2 = Vector2(1.04, 1.04)

@export var grow_on_hover: bool = false


func _ready() -> void:
	pressed.connect(func() -> void: Sfx.play_2d(CLICK_SOUND, self))
	if not grow_on_hover:
		return
	pivot_offset = custom_minimum_size * 0.5
	mouse_entered.connect(_grow.bind(HOVER_SCALE))
	mouse_exited.connect(_grow.bind(Vector2.ONE))
	focus_entered.connect(_grow.bind(HOVER_SCALE))
	focus_exited.connect(_grow.bind(Vector2.ONE))


func _grow(target: Vector2) -> void:
	create_tween().tween_property(self, "scale", target, 0.12).set_trans(Tween.TRANS_QUAD)
