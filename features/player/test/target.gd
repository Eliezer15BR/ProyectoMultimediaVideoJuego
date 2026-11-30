extends StaticBody3D
## Blanco de prueba para el fusil (capa 3, enemies). Tiene HealthComponent:
## se pone más rojo con cada golpe y desaparece al morir. Al morir avisa
## Events.enemy_died como un enemigo de verdad (así suelta objetos).

@onready var _health: HealthComponent = $HealthComponent
@onready var _visual: MeshInstance3D = $Visual


func _ready() -> void:
	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_died)
	_on_health_changed(_health.max_health, _health.max_health)


## De blanco (vida llena) a rojo (sin vida).
func _on_health_changed(current: int, maximum: int) -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color.RED.lerp(Color.WHITE, float(current) / maximum)
	_visual.material_override = material


## Avisa antes de borrarse, para que lean su posición (docs/contratos.md).
func _on_died() -> void:
	Events.enemy_died.emit(self)
	queue_free()
