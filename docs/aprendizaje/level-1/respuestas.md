# Respuestas: Nivel 1

**No abrir hasta terminar el examen.**

## 1. `Events.enemy_died` no se emite
`_leojobs_defeated` nunca pasa a `true`. Al cruzar `N1_T_FIN`, el `if _leojobs_defeated` siempre es `false` y `Game.change_level("nivel2")` nunca se llama. El jugador queda atrapado en el Nivel 1 aunque haya derrotado a Leojobs visualmente.

## 2. Dónde se registra la derrota de Leojobs
En `features/levels/nivel1.gd`, función `_on_enemy_died(enemy)`: cuando `enemy.is_in_group("leojobs")` es `true`, la variable `_leojobs_defeated` se pone en `true`. La condición que verifica `N1_T_FIN` es `if _leojobs_defeated` dentro de `_on_fin_trigger_entered`.

## 3. Sin el Marker3D `N1_BOSS_LEOJOBS`
El `@onready var _leojobs_spawn` falla en tiempo de ejecución con un error en el panel de Godot porque intenta resolver `$N1_BOSS_LEOJOBS` y el nodo no existe. La escena puede no iniciar correctamente.

## 4. Coordenadas de los enemigos
Están en `data/levels/niveles.json`, dentro de la clave `"enemigos"` del nivel `"nivel1"` (entradas `N1_E01` a `N1_E14` y `N1_BOSS_LEOJOBS`), cada una con `"pos": [x, y, z]`. El constructor de niveles (`features/levels/level_builder.gd`, de Edwin) lee el JSON y coloca un `Marker3D` con el ID del JSON como nombre en esas coordenadas; los enemigos se instancian y se posicionan en esos markers.

## Práctica 1
En `features/levels/nivel1.gd`, función `_on_fin_trigger_entered`:
```gdscript
func _on_fin_trigger_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	# if _leojobs_defeated:   ← comentar o eliminar esta línea
	Game.change_level("nivel2")
```
Al jugar y cruzar `N1_T_FIN` el Nivel 2 carga sin condición. Para restaurar, descomentar el `if`.

## Práctica 2
```gdscript
func _spawn_leojobs() -> void:
	var scene: PackedScene = load(LEOJOBS_SCENE)
	if scene == null:
		return
	var leojobs: Node3D = scene.instantiate()
	add_child(leojobs)
	leojobs.global_position = _leojobs_spawn.global_position
	print("Leojobs ha aparecido")

func _on_enemy_died(enemy: Node) -> void:
	if enemy.is_in_group("leojobs"):
		_leojobs_defeated = true
		print("Leojobs derrotado: puerta abierta")
```

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
