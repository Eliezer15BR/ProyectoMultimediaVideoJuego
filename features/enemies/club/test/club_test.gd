extends Node3D
## Escena de prueba para el hombre con palo.
## Coloca un blanco en el grupo "player" y registra golpes y muerte en Salida.

@onready var _target_health: HealthComponent = $DummyPlayer/HealthComponent
@onready var _enemy: EnemyBase = $Club


func _ready() -> void:
	_target_health.health_changed.connect(_on_target_health_changed)
	Events.enemy_died.connect(_on_enemy_died)
	print("Prueba iniciada: acerca o deja que el enemigo persiga al blanco.")
	print("Presiona K para hacer 30 de daño al enemigo de prueba.")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K and is_instance_valid(_enemy):
			var enemy_health: Node = _enemy.get_node_or_null("HealthComponent")
			if enemy_health != null:
				enemy_health.take_damage(30)
				print("Daño al enemigo: vida restante = ", enemy_health.health)


func _on_target_health_changed(current: int, maximum: int) -> void:
	print("Blanco golpeado -> vida: %d / %d" % [current, maximum])


func _on_enemy_died(enemy: Node) -> void:
	print("Señal Events.enemy_died recibida para: ", enemy.name)
