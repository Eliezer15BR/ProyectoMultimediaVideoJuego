class_name HealthComponent
extends Node
## Vida y chaleco reutilizables (jugador, enemigos y jefes).
## Se agrega como nodo hijo llamado exactamente "HealthComponent".
## Contrato completo en docs/contratos.md, sección 1.
## "armor" es el chaleco: absorbe el daño antes que la vida.

signal health_changed(current: int, maximum: int)
signal armor_changed(current: int, maximum: int)
signal died

## Vida máxima (y con la que empieza).
@export var max_health: int = 100
## Chaleco máximo. 0 si la entidad no usa chaleco.
@export var max_armor: int = 0
## Chaleco con el que empieza (el jugador: 50 de 100).
@export var start_armor: int = 0
## Si es true, take_damage no hace nada (Docmasita, fase 2 de ChuChus).
@export var invulnerable: bool = false

var health: int = 0
var armor: int = 0


func _ready() -> void:
	reset()


## Recibe daño: primero lo absorbe el chaleco y el resto baja la vida.
func take_damage(amount: int) -> void:
	if invulnerable or is_dead() or amount <= 0:
		return
	var absorbed: int = mini(armor, amount)
	if absorbed > 0:
		armor -= absorbed
		armor_changed.emit(armor, max_armor)
	var rest: int = amount - absorbed
	if rest <= 0:
		return
	health = maxi(health - rest, 0)
	health_changed.emit(health, max_health)
	if health == 0:
		died.emit()


## Suma vida sin pasar de max_health. No revive a un muerto.
func heal(amount: int) -> void:
	if is_dead() or amount <= 0:
		return
	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health)


## Suma chaleco sin pasar de max_armor.
func add_armor(amount: int) -> void:
	if amount <= 0:
		return
	armor = mini(armor + amount, max_armor)
	armor_changed.emit(armor, max_armor)


func is_dead() -> bool:
	return health <= 0


## Vuelve a los valores iniciales (al empezar o reiniciar un nivel).
func reset() -> void:
	health = max_health
	armor = clampi(start_armor, 0, max_armor)
	health_changed.emit(health, max_health)
	armor_changed.emit(armor, max_armor)
