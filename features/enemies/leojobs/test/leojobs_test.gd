extends Node3D
## Escena de prueba para Leojobs.
## Coloca un blanco en el grupo "player" y registra golpes y muerte.
## Presiona K para hacer 50 de daño a Leojobs (lo derrotas con 10 golpes).

@onready var _target_health: HealthComponent = $DummyPlayer/HealthComponent
@onready var _leojobs: EnemyBase = $Leojobs


func _ready() -> void:
	_target_health.health_changed.connect(_on_target_health_changed)
	Events.enemy_died.connect(_on_enemy_died)
	print("Prueba Leojobs: acerca el blanco a 20 m para que lo persiga.")
	print("K = hacer 50 de daño a Leojobs (lo derrota en 10 golpes).")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K and is_instance_valid(_leojobs):
			var lj_health: Node = _leojobs.get_node_or_null("HealthComponent")
			if lj_health != null:
				lj_health.take_damage(50)
				print("Daño a Leojobs: vida = ", lj_health.health)


func _on_target_health_changed(current: int, maximum: int) -> void:
	print("Blanco golpeado por Leojobs -> vida: %d / %d" % [current, maximum])


func _on_enemy_died(enemy: Node) -> void:
	var grupo: String = "leojobs" if enemy.is_in_group("leojobs") else "enemies"
	print("Events.enemy_died: %s (grupo: %s)" % [enemy.name, grupo])
