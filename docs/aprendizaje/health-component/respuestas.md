# Respuestas: HealthComponent

**No abrir hasta terminar el examen.**

## 1. Chaleco 30, vida 100, daño 50
- `absorbed = mini(30, 50) = 30` → chaleco **0**, se emite `armor_changed(0, max_armor)`.
- `rest = 50 - 30 = 20` → vida **80**, se emite `health_changed(80, 100)`.
- Orden: primero `armor_changed`, después `health_changed` (`core/health_component.gd`, `take_damage`, líneas ~33-41). No se emite `died`.

## 2. `died` una sola vez
Primera línea de `take_damage` (línea ~31): `if invulnerable or is_dead() or amount <= 0: return`. Después de morir, `is_dead()` es `true` y la función sale antes de llegar a `died.emit()`.

## 3. Sin `reset()` en `_ready()`
`health` y `armor` se quedan en su valor inicial de la variable: **0**. `is_dead()` da `true` desde el principio, así que `take_damage` no hace nada (nunca muere, nunca se emite `died`) y el HUD no recibe los valores iniciales. En la escena de prueba fallan casi todos los casos.

## 4. Enemigo con 200 de vida
En la escena del enemigo, nodo `HealthComponent` → Inspector → `max_health` = 200 (o en su `.tres` de stats si el dueño lo copia de ahí). El componente es el mismo para todos; solo cambian los `@export`.

## 5. Renombrar a `Vida`
El contrato busca el nodo por nombre: `body.get_node_or_null("HealthComponent")` devuelve `null`, el `if health != null` es falso y **el enemigo no recibe daño** (balas y golpes lo atraviesan sin efecto). No hay error en rojo, por eso es difícil de notar.

## Práctica 1
1. Abrir `core/test/health_component_test.tscn` → nodo `HealthComponent` → Inspector → `Start Armor` = 100.
2. F6. Fallan 4: "40 de daño: chaleco 50 -> 10" (queda en 60), "40 más: chaleco 0, vida 70" (queda chaleco 20, vida 100), "invulnerable: no baja nada" (la vida es 100, no 70) y "reset: vuelve a 100 / 50" (vuelve a 100/100).
3. Motivo: los casos están escritos para empezar con 50 de chaleco.
4. Volver `Start Armor` a 50.

## Práctica 2
En `core/health_component.gd`, función `heal`:
```gdscript
health = mini(health + mini(amount, 25), max_health)
```
(Mejor aún: una constante `const MAX_HEAL_PER_USE: int = 25` arriba, sin número mágico.)
En `core/test/health_component_test.gd`, al final de `_test_heal_and_armor_limits`:
```gdscript
	_health.reset()
	_health.take_damage(100)  # chaleco 50 -> 0, vida 100 -> 50
	_health.heal(100)
	_check("heal suma como máximo 25", _health.health == 75)
```
F6: la línea nueva imprime OK.

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
