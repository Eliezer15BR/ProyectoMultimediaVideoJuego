extends Node3D
## Escena de prueba para General ChuChus (Fases 1, 2 y 3) con jugador y HUD reales.
## Atajos solo de depuración: K quita 200 de vida a ChuChus; L elimina un refuerzo vivo.

const DEBUG_DAMAGE: int = 200

@onready var _chuchus: Chuchus = $Chuchus


func _ready() -> void:
	Events.boss_health_changed.connect(_on_boss_health_changed)
	Events.boss_phase_changed.connect(_on_boss_phase_changed)
	Events.enemy_died.connect(_on_enemy_died)
	Events.player_died.connect(_on_player_died)
	print("[ChuchusTest] Listo. K = 200 de daño a ChuChus | L = eliminar 1 refuerzo.")


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_K and is_instance_valid(_chuchus):
		var boss_health: Node = _chuchus.get_node_or_null("HealthComponent")
		if boss_health != null:
			boss_health.take_damage(DEBUG_DAMAGE)
	elif event.keycode == KEY_L:
		_kill_one_reinforcement()


func _kill_one_reinforcement() -> void:
	var reinforcements: Array[Node] = get_tree().get_nodes_in_group("chuchus_reinforcement")
	for enemy: Node in reinforcements:
		var hc: Node = enemy.get_node_or_null("HealthComponent")
		if hc != null and not hc.is_dead():
			hc.take_damage(999)
			return


func _on_boss_health_changed(boss_name: String, current: int, maximum: int) -> void:
	print("[ChuchusTest] %s vida: %d / %d" % [boss_name, current, maximum])


func _on_boss_phase_changed(boss_name: String, phase: int) -> void:
	print("[ChuchusTest] %s fase: %d" % [boss_name, phase])


func _on_enemy_died(enemy: Node) -> void:
	print("[ChuchusTest] Events.enemy_died recibido: %s" % enemy.name)


func _on_player_died() -> void:
	print("[ChuchusTest] El jugador murió.")
