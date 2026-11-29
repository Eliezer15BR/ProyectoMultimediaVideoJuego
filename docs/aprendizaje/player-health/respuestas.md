# Respuestas: vida, chaleco y muerte del jugador

**No abrir hasta terminar el examen.**

## 1. Empezar con 75 de chaleco
`data/player/player_stats.tres` → Inspector → grupo "Vida" → `Start Armor` = 75. (`player.gd` lo copia al `HealthComponent` en `_setup_health()`.) No se cambia en el nodo `HealthComponent` de la escena: `_setup_health()` lo sobrescribe con el valor del `.tres`.

## 2. Pisar la placa 2 veces
- 1ª: 40 de daño, chaleco 50 → **10**, vida 100. Se emite `player_vest_changed(10, 100)`.
- 2ª: chaleco absorbe 10 → **0**, los otros 30 van a la vida → **70**. Se emiten `player_vest_changed(0, 100)` y `player_health_changed(70, 100)`.
Resultado: **vida 70, chaleco 0**.

## 3. Sin `set_physics_process(false)`
`Events.player_died` se emite igual, pero el jugador muerto sigue moviéndose, saltando y agachándose, porque `_physics_process` sigue corriendo cada frame.

## 4. Sin el `connect` de `health_changed`
La vida **sí baja** (el `HealthComponent` funciona solo), pero `Events.player_health_changed` nunca se emite: el HUD (y el texto de la escena de prueba) se queda mostrando el valor viejo. El chaleco sí se actualiza, porque su `connect` es otra línea. Si la vida llega a 0, `player_died` se emite igual (es otra señal).

## Práctica 1
1. `data/player/player_stats.tres` → `Max Health` = 150.
2. `features/player/test/player_test.tscn` → nodo `DamagePad` → Inspector → `Damage` = 20.
3. F6: al iniciar dice `Vida: 150 / 150`; cada pisada baja 20 (primero el chaleco).

## Práctica 2
1. Copiar `features/player/test/damage_pad.gd` como `heal_pad.gd` y cambiar:
```gdscript
@export var amount: int = 30

func _on_body_entered(body: Node3D) -> void:
	var health: Node = body.get_node_or_null("HealthComponent")
	if health != null:
		health.heal(amount)
```
2. En `player_test.tscn`: duplicar `DamagePad` (Ctrl+D), renombrar a `HealPad`, moverlo (por ejemplo x = -10), cambiarle el script a `heal_pad.gd` y el color del material de `Visual` a verde (ojo: el material es compartido con el original; usar "Make Unique" en el Mesh y en el Material antes de cambiar el color).
3. F6: roja 3 veces (vida 70 → 30), verde 1 vez (vida 60). Pisar la verde varias veces no pasa de `max_health`.

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
