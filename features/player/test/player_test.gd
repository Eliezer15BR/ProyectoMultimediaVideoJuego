extends Node3D
## Escena de prueba del jugador (solo para probar, no es un nivel).
## Con "pause" (Esc) se suelta o se vuelve a capturar el mouse.
## Muestra en pantalla la posición, la velocidad, la vida y el chaleco.
## También la munición. Todo se lee de Events, igual que lo hará el HUD.

var _health_text: String = ""
var _armor_text: String = ""
var _dead_text: String = ""
var _ammo_text: String = ""
## El jugador equipa el fusil antes de este _ready, por eso empieza así.
var _weapon_text: String = "   Arma: rifle"

@onready var _debug_label: Label = $DebugLayer/DebugLabel


func _ready() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	Events.player_vest_changed.connect(_on_vest_changed)
	Events.player_died.connect(_on_player_died)
	# El jugador ya emitió sus valores iniciales antes de este _ready
	# (los hijos están listos primero), así que se leen una vez a mano.
	var health: HealthComponent = $Player/HealthComponent
	_on_health_changed(health.health, health.max_health)
	_on_vest_changed(health.armor, health.max_armor)
	Events.player_ammo_changed.connect(_on_ammo_changed)
	var rifle: Rifle = $Player/CameraPivot/Rifle
	_on_ammo_changed(rifle.in_magazine, rifle.in_reserve)
	Events.player_weapon_changed.connect(_on_weapon_changed)


func _on_weapon_changed(weapon_name: String) -> void:
	_weapon_text = "   Arma: %s" % weapon_name


func _on_ammo_changed(in_magazine: int, in_reserve: int) -> void:
	_ammo_text = "   Munición: %d / %d" % [in_magazine, in_reserve]


func _process(_delta: float) -> void:
	var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var flat_speed: float = Vector2(player.velocity.x, player.velocity.z).length()
	var pos: Vector3 = player.global_position
	_debug_label.text = (
		"Posición: (%.1f, %.1f, %.1f)   Velocidad: %.1f m/s\n%s   %s%s%s   %s"
		% [
			pos.x,
			pos.y,
			pos.z,
			flat_speed,
			_health_text,
			_armor_text,
			_ammo_text,
			_weapon_text,
			_dead_text
		]
	)


func _on_health_changed(current: int, maximum: int) -> void:
	_health_text = "Vida: %d / %d" % [current, maximum]


func _on_vest_changed(current: int, maximum: int) -> void:
	_armor_text = "Chaleco: %d / %d" % [current, maximum]


func _on_player_died() -> void:
	_dead_text = "MUERTO"


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
