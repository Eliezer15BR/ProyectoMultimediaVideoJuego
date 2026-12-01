# Cuerpo a cuerpo y cambio de arma: explicación

## Qué hace
Con **Q** (`switch_weapon`) cambias entre el fusil y el cuerpo a cuerpo. Con el cuerpo a cuerpo, cada **clic** es un golpe de 20, con alcance de 1,8 m y una espera de 0,6 s entre golpes. El HUD se entera del arma con la señal `Events.player_weapon_changed`.

## Archivos
| Archivo | Para qué |
|---|---|
| `features/weapons/melee_stats.gd` / `data/weapons/melee.tres` | Valores: `damage`, `cooldown`, `max_range`. |
| `features/weapons/melee.gd` / `melee.tscn` | `Melee` > `CooldownTimer`, `Visual` (cuchillo `Combat_Knife`). |
| `features/player/player_animator.gd` | Une el cuchillo a `mixamorig_RightHand` con un `BoneAttachment3D`. |
| `features/player/player.gd` | `_unhandled_input` (Q) y `_equip()`. |
| `core/events.gd` | Señal nueva `player_weapon_changed(weapon_name)`. |

## Las ideas clave
1. **Rayo corto desde el cuerpo, no desde la cámara.** El fusil dispara desde la cámara porque apuntas con la mira. El golpe sale del **pecho** (`global_position + UP * 1.2`) hacia **donde mira el cuerpo** (`-shooter.global_basis.z`, en Godot "adelante" es -Z), y llega solo a 1,8 m. Si la cámara está 3 m atrás, no sirve para medir un golpe de 1,8 m.
2. **Mismo contrato de daño.** Igual que el fusil: si lo que toca tiene `HealthComponent`, `take_damage(20)`. Por eso sirve contra cualquier enemigo o jefe sin cambiar nada.
3. **`is_action_just_pressed` y no `is_action_pressed`.** El fusil es automático (mantener = ráfaga), el golpe es **uno por clic**. `just_pressed` solo es verdadero el frame en que se presiona.
4. **`CooldownTimer`.** Al golpear arranca 0,6 s; mientras corre, `try_hit()` sale sin hacer nada.
5. **`set_process(false)` para "apagar" un arma.** Cada arma lee el clic en su `_process`. `_equip()` deja `visible` y `set_process(true)` solo en el arma elegida, así un clic no dispara y golpea a la vez. Si cambias de arma durante una recarga, **se cancela**: `_equip()` llama `_rifle.cancel_reload()`, que hace `ReloadTimer.stop()`. Hace falta porque el `ReloadTimer` es un nodo aparte y seguiría contando aunque el fusil no procese. `stop()` no emite `timeout`, así que no se mueven balas.
6. **El nombre del arma.** `weapon.name.to_lower()` convierte el nombre del nodo (`Rifle`, `Melee`) en `"rifle"` o `"melee"`, que es lo que recibe el HUD.
7. **Cómo se ve el golpe.** El cuchillo va en la mano y el golpe se ve con la animación `melee` del personaje (`melee.gd` emite `swung` y `player_animator.gd` la reproduce). Es solo visual; el alcance real sigue siendo el rayo de 1,8 m.

## Cómo probar
En `player_test.tscn`, con F6: abajo verás `Arma: rifle`. Pulsa Q (cambia a `melee` y aparece el cuchillo), acércate a un blanco a menos de 1,8 m y haz clic. Cada golpe lo pone un poco más rojo y desaparece al 5.º (100 / 20 = 5).
