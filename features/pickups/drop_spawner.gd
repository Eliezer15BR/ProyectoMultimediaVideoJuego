extends Node
## Suelta objetos cuando muere un enemigo (escucha Events.enemy_died).
## Va UNA vez en cada nivel, como hijo directo de la raíz del nivel.
## Suelta como mucho un objeto por enemigo:
## un solo número al azar (randf, de 0 a 1) decide cuál.
## Con 0,40 y 0,25: [0 - 0,40) balas, [0,40 - 0,65) escudo, resto nada.

const PICKUP_SCENE: PackedScene = preload("res://features/pickups/pickup.tscn")

## Probabilidad de soltar balas (0,40 = 40 %).
@export var ammo_chance: float = 0.40
## Probabilidad de soltar escudo (0,25 = 25 %).
@export var armor_chance: float = 0.25
@export var ammo_stats: PickupStats
@export var armor_stats: PickupStats


func _ready() -> void:
	Events.enemy_died.connect(_on_enemy_died)


## Qué objeto toca según el número al azar (null si no toca ninguno).
func choose_drop(roll: float) -> PickupStats:
	if roll < ammo_chance:
		return ammo_stats
	if roll < ammo_chance + armor_chance:
		return armor_stats
	return null


func _on_enemy_died(enemy: Node) -> void:
	var drop: PickupStats = choose_drop(randf())
	if drop == null:
		return
	var pickup: Area3D = PICKUP_SCENE.instantiate()
	pickup.stats = drop
	pickup.position = (enemy as Node3D).global_position
	# Va al nivel (el padre de este nodo). Se agrega al final del frame:
	# añadir áreas en medio de una señal de física puede dar error.
	get_parent().add_child.call_deferred(pickup)
