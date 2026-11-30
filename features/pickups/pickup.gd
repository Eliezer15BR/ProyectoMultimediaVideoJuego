extends Area3D
## Objeto recogible (botiquín, balas o escudo). Capa 5 (pickups), detecta
## al jugador (capa 2). Con el jugador cerca muestra "E: recoger"; con E
## (interact) le pide al jugador que lo recoja. Si ya tiene el máximo, el
## objeto se queda en el suelo.

## Color del placeholder según el tipo.
const COLORS: Dictionary = {
	PickupStats.Kind.HEALTH: Color(0.2, 0.85, 0.3),
	PickupStats.Kind.AMMO: Color(0.95, 0.8, 0.2),
	PickupStats.Kind.ARMOR: Color(0.25, 0.5, 1.0),
}
## Vueltas por segundo del placeholder (solo para que se note).
const SPIN_SPEED: float = 1.5

@export var stats: PickupStats

## El jugador mientras está dentro del área (null si no hay nadie).
var _player: Node3D = null

@onready var _visual: MeshInstance3D = $Visual
@onready var _prompt: Label3D = $Prompt


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_prompt.visible = false
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = COLORS[stats.kind]
	_visual.material_override = material


func _process(delta: float) -> void:
	_visual.rotate_y(SPIN_SPEED * delta)


func _unhandled_input(event: InputEvent) -> void:
	if _player != null and event.is_action_pressed("interact"):
		try_collect()


## El jugador decide si le sirve: si devuelve true, el objeto desaparece.
func try_collect() -> void:
	if _player != null and _player.collect(stats):
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player = body
		_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
		_prompt.visible = false
