extends Area3D
## Pickup del Doctor Masita: el modelo 3D flota y gira en vertical (eje Y)
## con un bobbing suave. Cuando el jugador presiona E cerca, se habilita la
## Docmasita en el HUD (slot F) para que el jugador la active cuando quiera.
##
## Nodos esperados en la escena:
##   Visual (Node3D)       → instancia de doctormasita.glb
##   CollisionShape3D      → SphereShape3D de radio 1.5
##   Prompt (Label3D)      → muestra "E: recoger Docmasita"

## Radianes por segundo del giro sobre el eje Y (una vuelta ~2.5 s).
const SPIN_SPEED: float = TAU * 0.4
## Altura deseada en metros para el modelo 3D del pickup.
const TARGET_HEIGHT: float = 1.0
## Amplitud del bobbing (sube y baja suavemente, en metros).
const BOB_AMPLITUDE: float = 0.12
## Velocidad del ciclo de bobbing.
const BOB_SPEED: float = 2.2

var _time: float = 0.0
var _base_y: float = 0.0
var _player: Node3D = null

@onready var _visual: Node3D = $Visual
@onready var _prompt: Label3D = $Prompt


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_normalize_visual_scale()
	_base_y = _visual.position.y
	_prompt.visible = false


func _process(delta: float) -> void:
	_time += delta
	# Giro continuo sobre el eje Y (efecto "carrusel").
	_visual.rotate_y(SPIN_SPEED * delta)
	# Bobbing sinusoidal en el eje Y.
	_visual.position.y = _base_y + sin(_time * BOB_SPEED) * BOB_AMPLITUDE


func _unhandled_input(event: InputEvent) -> void:
	if _player != null and event.is_action_pressed("interact"):
		_collect()


## Habilita la Docmasita en el HUD (slot F) y destruye el pickup del mundo.
func _collect() -> void:
	for node: Node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if node.has_method("set_docmasita_available"):
			node.set_docmasita_available(true)
			break
	queue_free()


## Ajusta la escala de Visual para que el modelo mida TARGET_HEIGHT metros.
func _normalize_visual_scale() -> void:
	var min_y: float = INF
	var max_y: float = -INF
	for child: Node in _visual.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = child as MeshInstance3D
		if mi.mesh != null:
			var aabb: AABB = mi.mesh.get_aabb()
			min_y = minf(min_y, aabb.position.y)
			max_y = maxf(max_y, aabb.end.y)
	var height: float = max_y - min_y
	if height > 0.001 and is_finite(height):
		var factor: float = TARGET_HEIGHT / height
		_visual.scale = Vector3.ONE * factor


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player = body
		_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
		_prompt.visible = false
