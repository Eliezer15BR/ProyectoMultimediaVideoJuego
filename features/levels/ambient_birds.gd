extends Node3D
## Bandada ligera de aves planeando en círculos sobre la selva del Nivel 1.
## Cada ave es un hijo de este nodo (ambient_bird.tscn, con LeftWing y
## RightWing). Este script solo las mueve: vuelo en círculo y aleteo.

## Puntos sobre los que dan vueltas las aves (se reparten entre ellos).
const CENTER_POINTS: Array[Vector3] = [
	Vector3(-12, 22, -65),
	Vector3(14, 25, -145),
	Vector3(-8, 24, -225),
	Vector3(10, 26, -300),
]
## Radio del círculo: base + paso según el ave (en metros).
const ORBIT_RADIUS: float = 14.0
const ORBIT_RADIUS_STEP: float = 5.0
## Velocidad de giro: base + paso según el ave (en radianes por segundo).
const ORBIT_SPEED: float = 0.35
const ORBIT_SPEED_STEP: float = 0.12
## Desfase entre aves para que no se muevan todas igual.
const PHASE_STEP: float = 1.1
## Subida y bajada suave mientras vuelan.
const BOB_SPEED: float = 0.8
const BOB_HEIGHT: float = 1.2
## Aleteo: velocidad y ángulo máximo de las alas.
const FLAP_SPEED: float = 7.5
const FLAP_ANGLE: float = 0.45

var _birds: Array[AmbientBird] = []
var _time: float = 0.0


## Datos de una ave: su nodo, sus alas y su forma de volar.
class AmbientBird:
	var node: Node3D
	var left_wing: Node3D
	var right_wing: Node3D
	var center: Vector3
	var radius: float
	var speed: float
	var phase: float


func _ready() -> void:
	var children: Array[Node] = get_children()
	for i: int in children.size():
		var bird: AmbientBird = AmbientBird.new()
		bird.node = children[i]
		bird.left_wing = bird.node.get_node("LeftWing")
		bird.right_wing = bird.node.get_node("RightWing")
		bird.center = CENTER_POINTS[i % CENTER_POINTS.size()]
		bird.radius = ORBIT_RADIUS + float(i % 3) * ORBIT_RADIUS_STEP
		bird.speed = ORBIT_SPEED + float(i % 2) * ORBIT_SPEED_STEP
		bird.phase = float(i) * PHASE_STEP
		_birds.append(bird)


func _process(delta: float) -> void:
	_time += delta
	for bird: AmbientBird in _birds:
		var angle: float = _time * bird.speed + bird.phase
		var bob: float = sin(_time * BOB_SPEED + bird.phase) * BOB_HEIGHT
		var offset: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * bird.radius
		bird.node.position = bird.center + offset + Vector3.UP * bob
		bird.node.rotation.y = -angle
		var flap: float = sin(_time * FLAP_SPEED + bird.phase) * FLAP_ANGLE
		bird.left_wing.rotation.z = flap
		bird.right_wing.rotation.z = -flap
