# Respuestas: Base de enemigo y hombre con palo

**No abrir hasta terminar el examen.**

## 1. Subir el daño a 25
Archivo `data/enemies/club.tres`, campo `attack_damage` (cambiar `15` por `25` desde el Inspector o el `.tres`). No se toca `enemy_base.gd`.

## 2. `queue_free()` antes de `Events.enemy_died.emit(self)`
- Si borras el `emit`: los sistemas que escuchan `Events.enemy_died` (como los drops de balas/escudos) nunca se enteran de que el enemigo murió.
- Si llamas `queue_free()` antes: rompe el contrato de `docs/contratos.md` sección 3, que exige emitir `enemy_died(self)` antes de borrarse para que otros puedan leer `enemy.global_position` de forma segura.

## 3. Cómo encuentra al jugador
En `features/enemies/enemy_base.gd`, dentro de `_physics_process(delta)` (línea ~34):
`var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D`.
Usa el grupo `"player"`.

## 4. `lose_target_range = 10.0` con `detection_range = 20.0`
El enemigo entra en un bucle entre `PATROL` y `CHASE` cada frame de física:
- En `PATROL`, como `15 <= 20`, cambia a `CHASE`.
- En el siguiente frame en `CHASE`, como `15 > 10`, vuelve a `PATROL`.
Por eso `lose_target_range` siempre debe ser mayor que `detection_range`.

## 5. Quitar `HealthComponent` de `club.tscn`
En `enemy_base.gd`, `@onready var _health: HealthComponent = $HealthComponent` queda en `null`. Al iniciar `_ready()` falla con error en tiempo de ejecución al intentar acceder a `_health.max_health`. Además, las balas/golpes del jugador buscan el nodo hijo `HealthComponent` y no podrían hacerle daño.

## Práctica 1
1. Abrir `data/enemies/club.tres` en el Inspector de Godot.
2. Cambiar `Chase Speed` de `4.5` a `6.0` y `Attack Cooldown` de `1.0` a `2.0`.
3. Guardar y ejecutar `club_test.tscn` (F6): el enemigo persigue más rápido y los mensajes de `"Blanco golpeado"` salen cada 2 segundos.
4. Devolver los valores a `4.5` y `1.0`.

## Práctica 2
En `features/enemies/enemy_base.gd`, dentro de `_process_patrol(player: Node3D)` cuando entra a `CHASE`:
```gdscript
	if player != null and _flat_distance_to(player.global_position) <= stats.detection_range:
		_state = State.CHASE
		print("Enemigo detectó al jugador")
		return
```
Al ejecutar `club_test.tscn` (F6) con el blanco dentro de 20 m, imprime `"Enemigo detectó al jugador"` una sola vez al pasar de `PATROL` a `CHASE`.

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
