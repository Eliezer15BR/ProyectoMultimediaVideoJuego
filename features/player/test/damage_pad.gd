extends Area3D
## Solo para la escena de prueba: al pisarla, el jugador recibe daño.
## Usa el contrato de daño (docs/contratos.md, sección 1).

## Daño por cada vez que se pisa.
@export var damage: int = 40


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	var health: Node = body.get_node_or_null("HealthComponent")
	if health != null:
		health.take_damage(damage)
