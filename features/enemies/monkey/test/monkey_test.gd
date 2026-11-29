extends Node3D
## Escena de prueba para el mono.
## Presiona K para hacer 20 de daño al mono (3 golpes para derrotarlo).

@onready var _target_health: HealthComponent = $DummyPlayer/HealthComponent
@onready var _monkey: EnemyBase = $Monkey


func _ready() -> void:
	_target_health.health_changed.connect(_on_target_health_changed)
	Events.enemy_died.connect(_on_enemy_died)
	print("Prueba mono: acerca el blanco para que lo persiga a 5,5 m/s.")
	print("K = hacer 20 de daño al mono (3 golpes para derrotarlo).")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K and is_instance_valid(_monkey):
			var monkey_health: Node = _monkey.get_node_or_null("HealthComponent")
			if monkey_health != null:
				monkey_health.take_damage(20)
				print("Daño al mono: vida = ", monkey_health.health)


func _on_target_health_changed(current: int, maximum: int) -> void:
	print("Blanco cortado por el mono -> vida: %d / %d" % [current, maximum])


func _on_enemy_died(enemy: Node) -> void:
	print("Events.enemy_died: ", enemy.name)
