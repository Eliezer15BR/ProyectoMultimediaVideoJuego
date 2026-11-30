# Objetos recogibles y drops: explicación

## Qué hace
Hay 3 objetos: **botiquín** (verde, +40 de vida), **balas** (amarillo, +15 a la reserva) y **escudo** (azul, +25 de chaleco). Te acercas, aparece "E: recoger" y con **E** (`interact`) lo recoges. Si ya tienes el máximo, no se recoge y se queda en el suelo. Cuando muere un enemigo, puede soltar balas (40 %) o escudo (25 %), **como mucho uno**.

## Archivos
| Archivo | Para qué |
|---|---|
| `features/pickups/pickup_stats.gd` | `PickupStats`: `kind` (HEALTH, AMMO, ARMOR) y `amount`. |
| `data/pickups/medkit.tres`, `ammo.tres`, `armor.tres` | Un recurso por tipo, con su valor. |
| `features/pickups/pickup.gd` / `pickup.tscn` | El objeto: `Area3D` > `CollisionShape3D`, `Visual`, `Prompt` (Label3D). |
| `features/pickups/drop_spawner.gd` / `.tscn` | Escucha `enemy_died` y suelta objetos. Va una vez por nivel. |
| `features/player/player.gd` | `collect(item)`: suma el valor o dice que está lleno. |

## Las ideas clave
1. **Un solo `pickup.tscn` para los 3 tipos.** Lo que cambia es el `.tres` en `stats`. El color sale de `COLORS[stats.kind]`. Para crear un objeto nuevo basta un `.tres` nuevo, sin escena nueva.
2. **`Area3D` con capa y máscara.** El objeto está en la capa 5 (`pickups`) y su máscara es la 2 (`player`): solo "siente" al jugador. `body_entered` guarda al jugador y muestra el letrero; `body_exited` lo borra y lo oculta.
3. **El jugador decide (`collect`).** El objeto no sabe dónde están la vida o las balas del jugador: solo llama `_player.collect(stats)`. El jugador, con un `match`, mira el tipo, revisa si está lleno y usa lo que ya existía: `heal()` y `add_armor()` del `HealthComponent`, y `add_ammo()` del fusil. Devuelve `true` si lo usó, y entonces el objeto hace `queue_free()`.
4. **Un solo número al azar.** `randf()` da un número entre 0 y 1. `choose_drop`: si es menor que 0,40 son balas; si es menor que 0,40 + 0,25 = 0,65, escudo; si no, nada. Como es **un** número, nunca salen dos objetos.
5. **`Events.enemy_died`.** Todo enemigo la emite al morir, **antes** de borrarse. El `DropSpawner` la escucha y pone el objeto en `enemy.global_position`. Los enemigos no saben nada de los objetos.
6. **`call_deferred`.** La muerte suele pasar en medio de la física (un golpe o una bala). Agregar un `Area3D` justo ahí puede dar error, así que `add_child.call_deferred(pickup)` lo agrega al final del frame.
7. **El blanco de prueba** ahora emite `enemy_died` al morir, igual que un enemigo, por eso a veces suelta objetos.

## Cómo probar
En `player_test.tscn`, con F6: a la derecha del inicio hay un botiquín, balas y un escudo. Si la vida está llena, el botiquín no se recoge: pisa primero la trampa roja. Dispara a un blanco hasta que caiga y a veces queda un objeto donde estaba.
