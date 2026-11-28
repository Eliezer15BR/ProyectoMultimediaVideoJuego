extends Node
## Prueba del HealthComponent: corre los casos del contrato al iniciar
## e imprime OK o FALLA en el panel Salida. No es parte del juego.
## El HealthComponent hijo tiene: vida 100, chaleco máx 100, empieza en 50.

var _died_count: int = 0
var _failures: int = 0

@onready var _health: HealthComponent = $HealthComponent


func _ready() -> void:
	_health.died.connect(func() -> void: _died_count += 1)
	_test_armor_absorbs_first()
	_test_invulnerable()
	_test_dies_once()
	_test_heal_and_armor_limits()
	print("=== Resultado: %s ===" % ("TODO OK" if _failures == 0 else "%d FALLAS" % _failures))


func _test_armor_absorbs_first() -> void:
	_health.take_damage(40)
	_check(
		"40 de daño: chaleco 50 -> 10, vida intacta", _health.armor == 10 and _health.health == 100
	)
	_health.take_damage(40)
	_check("40 más: chaleco 0, vida 70", _health.armor == 0 and _health.health == 70)


func _test_invulnerable() -> void:
	_health.invulnerable = true
	_health.take_damage(50)
	_check("invulnerable: no baja nada", _health.health == 70)
	_health.invulnerable = false


func _test_dies_once() -> void:
	_health.take_damage(1000)
	_health.take_damage(1000)
	_check("vida en 0 y está muerto", _health.health == 0 and _health.is_dead())
	_check("died se emite una sola vez", _died_count == 1)


func _test_heal_and_armor_limits() -> void:
	_health.reset()
	_check("reset: vuelve a 100 / 50", _health.health == 100 and _health.armor == 50)
	_health.take_damage(80)
	_health.heal(500)
	_check("heal no pasa de max_health", _health.health == 100)
	_health.add_armor(500)
	_check("add_armor no pasa de max_armor", _health.armor == 100)


func _check(description: String, passed: bool) -> void:
	if passed:
		print("OK    ", description)
	else:
		_failures += 1
		print("FALLA ", description)
