class_name Pickup
extends Area3D
## Objeto recogible (botiquín, balas o escudo). Capa 5 (pickups), detecta
## al jugador (capa 2). Usa modelos 3D reales para botiquín y chaleco, más un
## brillo suave del color correspondiente para distinguirlos en el mapa.

## Color de la luz según el tipo. Los modelos y aros de cada tipo están
## en pickup.tscn (Visual/<Tipo> y Halos/<Tipo>): aquí solo se elige cuál se ve.
const COLORS: Dictionary = {
	PickupStats.Kind.HEALTH: Color(0.2, 1.0, 0.35),
	PickupStats.Kind.AMMO: Color(0.95, 0.8, 0.2),
	PickupStats.Kind.ARMOR: Color(0.25, 0.55, 1.0),
}
## Nombre del nodo de cada tipo dentro de Visual y de Halos.
const NODE_NAMES: Dictionary = {
	PickupStats.Kind.HEALTH: "Health",
	PickupStats.Kind.AMMO: "Ammo",
	PickupStats.Kind.ARMOR: "Armor",
}
const COLLECT_SOUND: SoundSet = preload("res://data/audio/pickup.tres")
## Vueltas por segundo y subida/bajada suave del modelo.
const SPIN_SPEED: float = 1.5
const BOB_AMPLITUDE: float = 0.08
const BOB_SPEED: float = 2.4

@export var stats: PickupStats

var _player: Node3D = null
var _time: float = 0.0
var _base_y: float = 0.0

@onready var _visual: Node3D = $Visual
@onready var _glow: OmniLight3D = get_node_or_null("GlowLight")
@onready var _prompt: Label3D = $Prompt


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_prompt.visible = false
	_base_y = _visual.position.y
	if stats != null:
		_setup_visual()


func _process(delta: float) -> void:
	_time += delta
	_visual.rotate_y(SPIN_SPEED * delta)
	_visual.position.y = _base_y + sin(_time * BOB_SPEED) * BOB_AMPLITUDE


func _unhandled_input(event: InputEvent) -> void:
	if _player != null and event.is_action_pressed("interact"):
		try_collect()


## El jugador decide si le sirve: si devuelve true, el objeto desaparece.
## La Docmasita (docmasita_pickup.gd) cambia solo esta función.
func try_collect() -> void:
	if _player != null and _player.collect(stats):
		Sfx.play_3d(COLLECT_SOUND, global_position, self)
		queue_free()


## Pone el color de la luz y muestra solo el modelo y el aro de este tipo.
func _setup_visual() -> void:
	_glow.light_color = COLORS.get(stats.kind, Color.WHITE)
	var shown: String = NODE_NAMES.get(stats.kind, "")
	for model: Node3D in _visual.get_children():
		model.visible = model.name == shown
	for halo: Node3D in $Halos.get_children():
		halo.visible = halo.name == shown


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player = body
		_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null
		_prompt.visible = false
