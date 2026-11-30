extends Node3D
## Bandada ligera de aves planeando en círculos sobre la selva del Nivel 1.
## No depende de assets externos: genera siluetas simples con alas animadas.

const BIRD_COUNT: int = 6
const CENTER_POINTS: Array[Vector3] = [
	Vector3(-12, 22, -65),
	Vector3(14, 25, -145),
	Vector3(-8, 24, -225),
	Vector3(10, 26, -300),
]

var _birds: Array[Dictionary] = []
var _time: float = 0.0


func _ready() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.14, 0.16)
	mat.roughness = 0.9
	for i: int in BIRD_COUNT:
		var bird := Node3D.new()
		var left_wing := _make_wing(mat, -1.0)
		var right_wing := _make_wing(mat, 1.0)
		bird.add_child(left_wing)
		bird.add_child(right_wing)
		add_child(bird)
		_birds.append({
			"node": bird,
			"left": left_wing,
			"right": right_wing,
			"center": CENTER_POINTS[i % CENTER_POINTS.size()],
			"radius": 14.0 + float(i % 3) * 5.0,
			"speed": 0.35 + float(i % 2) * 0.12,
			"phase": float(i) * 1.1,
		})


func _process(delta: float) -> void:
	_time += delta
	for b: Dictionary in _birds:
		var ang: float = _time * b["speed"] + b["phase"]
		var center: Vector3 = b["center"]
		var r: float = b["radius"]
		var pos := Vector3(
			center.x + cos(ang) * r,
			center.y + sin(_time * 0.8 + b["phase"]) * 1.2,
			center.z + sin(ang) * r
		)
		var bird: Node3D = b["node"]
		bird.position = pos
		bird.rotation.y = -ang
		var flap: float = sin(_time * 7.5 + b["phase"]) * 0.45
		(b["left"] as Node3D).rotation.z = flap
		(b["right"] as Node3D).rotation.z = -flap


func _make_wing(mat: StandardMaterial3D, side: float) -> MeshInstance3D:
	var wing := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.55, 0.04, 0.2)
	box.material = mat
	wing.mesh = box
	wing.position = Vector3(side * 0.28, 0.0, 0.0)
	return wing
