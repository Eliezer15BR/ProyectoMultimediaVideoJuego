class_name Projectile
extends Area3D
## Proyectil disparado por un enemigo armado.
## Viaja en línea recta a 'speed' m/s. Al tocar a 'player' o 'world'
## aplica daño con HealthComponent y se destruye.
## Vive en la capa enemy_projectiles (4), detecta world (1) y player (2).

## Daño que hace al impactar.
var damage: int = 10
## Velocidad de vuelo en m/s.
var speed: float = 40.0
## Dirección de vuelo (se asigna al instanciar; debe estar normalizada).
var direction: Vector3 = Vector3.ZERO

@onready var _visual: MeshInstance3D = $Visual


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta


func _on_body_entered(body: Node3D) -> void:
	# Si golpea al jugador, le aplica daño.
	var target_health: Node = body.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(damage)
	queue_free()
