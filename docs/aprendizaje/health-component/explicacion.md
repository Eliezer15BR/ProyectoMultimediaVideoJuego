# HealthComponent: explicación

## Qué hace la feature
`HealthComponent` es un nodo que guarda la **vida** y el **chaleco** (`armor`) de cualquier cosa que reciba daño: el jugador, los enemigos y los jefes. Se pone como hijo con el nombre exacto `HealthComponent`. Cuando algo hace daño, llama a `take_damage()`: el chaleco absorbe primero y el resto baja la vida. Al llegar a 0 avisa con la señal `died` una sola vez. No sabe nada de quién es dueño: solo cuenta números y emite señales (composición: el mismo componente sirve para todos).

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `core/health_component.gd` | El componente (`class_name HealthComponent`). |
| `core/test/health_component_test.tscn` + `.gd` | Escena de prueba: corre 8 casos e imprime OK / FALLA en el panel Salida. |
| `docs/contratos.md` sección 1 | El contrato que todos usan para hacer daño. |

## Cómo funciona, paso a paso
**Al iniciar:** `_ready()` llama a `reset()`: `health = max_health`, `armor = start_armor` (limitado entre 0 y `max_armor` con `clampi`) y emite `health_changed` y `armor_changed` para que quien escuche (el HUD, a través del jugador) muestre los valores iniciales.

**Recibir daño** (`take_damage(amount)`), por ejemplo chaleco 10, vida 100 y 40 de daño:
1. Si es `invulnerable`, ya está muerto o `amount <= 0`: `return`, no pasa nada.
2. `absorbed = mini(armor, amount)` = 10: el chaleco absorbe lo que puede. `armor` baja a 0 y se emite `armor_changed`.
3. `rest = amount - absorbed` = 30: lo que sobra va a la vida. Si no sobra nada, termina aquí.
4. `health = maxi(health - rest, 0)` = 70: nunca baja de 0. Se emite `health_changed`.
5. Si `health == 0`, se emite `died`. Como el paso 1 corta si `is_dead()`, **`died` no puede emitirse dos veces**.

**Curar** (`heal`): suma sin pasar de `max_health` (`mini`). Un muerto no se cura.
**Chaleco** (`add_armor`): suma sin pasar de `max_armor`.

**Cómo lo usan los demás** (`docs/contratos.md`):
```gdscript
var health: Node = body.get_node_or_null("HealthComponent")
if health != null:
	health.take_damage(amount)
```
El componente **no** emite señales de `Events`. Su dueño escucha sus señales y avisa al resto: por ejemplo, el jugador conectará `health_changed` y emitirá `Events.player_health_changed` (feature `player-health`); un enemigo conectará `died` y emitirá `Events.enemy_died(self)`.

## Dónde viven los valores
En el **Inspector** del nodo `HealthComponent` de cada escena (son `@export`):
| Campo | Qué es | Jugador | Enemigo común |
|---|---|---|---|
| `max_health` | Vida máxima e inicial | 100 | 60 |
| `max_armor` | Chaleco máximo (0 = sin chaleco) | 100 | 0 |
| `start_armor` | Chaleco al empezar | 50 | 0 |
| `invulnerable` | Ignora el daño | false | false |

Cada dueño puede rellenarlos desde su `.tres` de stats al iniciar, para que el balance siga viviendo en `data/`.

## Cómo cambiar X
1. **Que algo tenga más vida:** su nodo `HealthComponent` → `max_health` (o el campo de su `.tres`).
2. **Que el jugador empiece con chaleco lleno:** `start_armor` = 100.
3. **Que un enemigo use chaleco:** `max_armor` y `start_armor` mayores que 0.
4. **Hacer inmune algo un rato:** poner `invulnerable = true` desde su script y luego `false` (así lo hará la Docmasita).
5. **Que el chaleco solo absorba la mitad del daño:** en `take_damage`, cambiar `mini(armor, amount)` por `mini(armor, amount / 2)`.
6. **Ver los casos de prueba:** abrir `core/test/health_component_test.tscn` y F6; mirar el panel Salida.

## Qué pasa si se borra o rompe cada pieza
- **El `if ... is_dead()` del principio de `take_damage`**: al pegarle a un muerto se emite `died` otra vez (un enemigo soltaría dos objetos, el Game Over saldría dos veces).
- **`maxi(..., 0)`**: la vida puede quedar negativa (el HUD mostraría -30).
- **`reset()` en `_ready()`**: todo empieza con 0 de vida y está "muerto" desde el inicio; no recibe daño.
- **Los `.emit(...)`**: los números cambian, pero nadie se entera (el HUD no se actualiza, el enemigo no muere).
- **Cambiar el nombre del nodo** a algo distinto de `HealthComponent`: `get_node_or_null("HealthComponent")` da `null` y ese cuerpo ya no recibe daño.
