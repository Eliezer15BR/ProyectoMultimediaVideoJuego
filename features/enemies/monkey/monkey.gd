extends EnemyBase
## Mono: enemigo rápido con cuchillo.
## Más pequeño que los enemigos comunes (1,0 m) y más veloz (5,5 m/s).
## Toda la lógica base vive en EnemyBase; los valores en data/enemies/monkey.tres.
## El modelo 3D ya existe en assets/models/monkey.glb (Joel).

## Ruta del modelo real de Joel (se asigna en el Inspector de monkey.tscn).
@export var use_model: bool = false

@onready var _visual: Node3D = $Visual


func _ready() -> void:
	super._ready()
	# Si hay modelo real disponible, ocultar el placeholder.
	if use_model:
		_visual.visible = false
