extends Node3D
## Escena de prueba para General ChuChus (Fase 1) con jugador y HUD reales.
## Atajo solo de depuración: tecla K hace 200 de daño a ChuChus para probar su muerte.

const DEBUG_DAMAGE: int = 200

@onready var _chuchus: Chuchus = $Chuchus


func _ready() -> void:
	Events.boss_health_changed.connect(_on_boss_health_changed)
	Events.boss_phase_changed.connect(_on_boss_phase_changed)
	Events.enemy_died.connect(_on_enemy_died)
	Events.player_died.connect(_on_player_died)
	print("[ChuchusTest] Jugador y HUD listos. Pulsa K para aplicar 200 de daño de prueba.")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K and is_instance_valid(_chuchus):
			var boss_health: Node = _chuchus.get_node_or_null("HealthComponent")
			if boss_health != null:
				boss_health.take_damage(DEBUG_DAMAGE)


func _on_boss_health_changed(boss_name: String, current: int, maximum: int) -> void:
	print("[ChuchusTest] %s vida: %d / %d" % [boss_name, current, maximum])


func _on_boss_phase_changed(boss_name: String, phase: int) -> void:
	print("[ChuchusTest] %s fase: %d" % [boss_name, phase])


func _on_enemy_died(enemy: Node) -> void:
	print("[ChuchusTest] Events.enemy_died recibido: %s" % enemy.name)


func _on_player_died() -> void:
	print("[ChuchusTest] El jugador murió.")
