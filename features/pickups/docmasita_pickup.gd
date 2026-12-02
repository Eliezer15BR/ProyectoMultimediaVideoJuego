extends Pickup
## Pickup de la Docmasita. Flota, gira y se recoge con E igual que los demás
## objetos (pickup.gd); solo cambia qué pasa al recogerla: avisa por Events
## y el jugador la guarda en el slot F del HUD para usarla cuando quiera.

## Altura deseada en metros para el modelo 3D del pickup.
const TARGET_HEIGHT: float = 1.0


func _ready() -> void:
	super._ready()
	_normalize_visual_scale()


## Avisa por Events que se recogió (lo escuchan el jugador y el HUD).
func try_collect() -> void:
	Events.docmasita_collected.emit()
	queue_free()


## Ajusta la escala de Visual para que el modelo mida TARGET_HEIGHT metros.
func _normalize_visual_scale() -> void:
	var min_y: float = INF
	var max_y: float = -INF
	for child: Node in _visual.find_children("*", "MeshInstance3D", true, false):
		var aabb: AABB = (child as MeshInstance3D).mesh.get_aabb()
		min_y = minf(min_y, aabb.position.y)
		max_y = maxf(max_y, aabb.end.y)
	var height: float = max_y - min_y
	if height > 0.001 and is_finite(height):
		_visual.scale = Vector3.ONE * (TARGET_HEIGHT / height)
