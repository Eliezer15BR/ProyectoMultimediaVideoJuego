# Respuestas: Leojobs

**No abrir hasta terminar el examen.**

## 1. Sin `add_to_group("leojobs")`
Leojobs muere correctamente y `Events.enemy_died` se emite. Pero en `nivel1.gd`, `_on_enemy_died` comprueba `enemy.is_in_group("leojobs")`, que da `false`. Por lo tanto `_leojobs_defeated` nunca pasa a `true` y el jugador **no puede pasar al Nivel 2** aunque haya derrotado a Leojobs.

## 2. Dónde se detecta la derrota
En `features/levels/nivel1.gd`, función `_on_enemy_died(enemy: Node)`. Cuando `enemy.is_in_group("leojobs")` es `true`, pone `_leojobs_defeated = true`.

## 3. Sin `super._ready()`
No se ejecuta el `_ready` de `EnemyBase`: Leojobs no se agrega al grupo `"enemies"`, `HealthComponent` no se configura (no recibe `max_health` de `stats` ni llama `reset()`), y la señal `died` no queda conectada a `_on_died`. El enemigo aparece con 0 de vida y está "muerto" desde el inicio, o simplemente no funciona.

## 4. Cambiar el cooldown de ataque
`data/enemies/leojobs.tres` → campo `attack_cooldown` = `0.8`.

## Práctica 1
1. Abrir `data/enemies/leojobs.tres` en el Inspector de Godot.
2. Cambiar `Max Health` de `500` a `250`.
3. F6 en `leojobs_test.tscn`: cada K hace 50 de daño y con 5 pulsos (250 de daño total) Leojobs muere.
4. Devolver `Max Health` a `500`.

## Práctica 2
En `features/enemies/leojobs/leojobs.gd`, sobrescribir `_process_patrol`:
```gdscript
func _process_patrol(player: Node3D) -> void:
	if player != null and _flat_distance_to(player.global_position) <= stats.detection_range:
		_state = State.CHASE
		print("¡Leojobs ha entrado en combate!")
		return
	if _flat_distance_to(_patrol_target) <= 0.4:
		_pick_patrol_point()
	_move_towards(_patrol_target, stats.patrol_speed)
```
Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
