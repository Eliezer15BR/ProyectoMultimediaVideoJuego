extends Node3D
## Escena de prueba para el enemigo armado.
## Coloca un blanco en el grupo "player" y registra los impactos y muerte.
## Presiona K para hacer 20 de daño al enemigo.

@onready var _target_health: HealthComponent = $DummyPlayer/HealthComponent
@onready var _enemy: EnemyBase = $Armed


func _ready() -> void:
	_target_health.health_changed.connect(_on_target_health_changed)
	Events.enemy_died.connect(_on_enemy_died)
	print("Prueba enemigo armado: acerca el blanco a 25 m y espera los disparos.")
	print("Presiona K para hacer 20 de daño al enemigo.")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K and is_instance_valid(_enemy):
			var enemy_health: Node = _enemy.get_node_or_null("HealthComponent")
			if enemy_health != null:
				enemy_health.take_damage(20)
				print("Daño al enemigo: vida = ", enemy_health.health)


func _on_target_health_changed(current: int, maximum: int) -> void:
	print("Blanco impactado -> vida: %d / %d" % [current, maximum])


func _on_enemy_died(enemy: Node) -> void:
	print("Events.enemy_died recibido: ", enemy.name)
