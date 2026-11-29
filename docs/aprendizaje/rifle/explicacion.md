# Fusil: explicación

## Qué hace
Mientras mantienes **shoot** (clic izquierdo), el fusil dispara 6 balas por segundo. Cada bala es un **rayo invisible** (raycast) que sale del centro de la pantalla y llega hasta 60 m. Si toca algo que tiene un nodo `HealthComponent`, le quita 25. Hay un cargador de 30 y una reserva de 90 (máximo 180). Con **R** recargas (tarda 2 s); si el cargador se vacía, recarga solo al intentar disparar. Mantener **aim** (clic derecho) acerca la cámara y te hace caminar.

## Archivos
| Archivo | Para qué |
|---|---|
| `features/weapons/rifle_stats.gd` | La clase `RifleStats`: los valores del fusil. |
| `data/weapons/rifle.tres` | Los valores reales (se editan en el Inspector). |
| `features/weapons/rifle.gd` | Toda la lógica del fusil. |
| `features/weapons/rifle.tscn` | `Rifle` > `FireTimer`, `ReloadTimer`, `Visual` (caja gris), `Muzzle` (punta del cañón). |
| `features/weapons/bullet_tracer.gd` | Efecto visual del disparo (línea e impacto). |
| `features/player/player.tscn` | El fusil va dentro de `CameraPivot`, así sube y baja con la mirada. |
| `features/player/player.gd` | Le da al fusil la cámara y el cuerpo del jugador; al apuntar usa `walk_speed`. |
| `features/player/player_camera.gd` | `_update_zoom`: cambia el FOV de la cámara. |

## Las ideas clave
1. **Raycast desde la cámara.** `camera.project_ray_origin(centro)` y `project_ray_normal(centro)` dan el punto de partida y la dirección del rayo que pasa por el centro de la pantalla (donde está la mira `+`). El final es `origen + dirección * 60`. `intersect_ray` devuelve un diccionario con lo que tocó (`collider`, `position`...) o uno vacío.
2. **Máscara `HIT_MASK = 0b101`.** Son las capas 1 (`world`) y 3 (`enemies`) en binario: el bit 1 vale 1 y el bit 3 vale 4, y 1 + 4 = 5 = `0b101`. Así la bala choca con paredes (no atraviesa coberturas) y con enemigos, pero no con objetos recogibles ni disparadores. Además se **excluye al jugador** (`query.exclude`), porque la cámara está detrás de él.
3. **El daño va por `HealthComponent`.** El fusil no sabe si golpeó a un enemigo con palo, al jefe o a un blanco: solo busca un hijo llamado `HealthComponent` y llama `take_damage(25)`. Es el contrato de `docs/contratos.md`. Si no lo tiene (una pared), no pasa nada.
4. **Dos `Timer`.** `FireTimer` marca el tiempo entre balas: `1.0 / 6 = 0,166 s`. Mientras corre, `try_fire` no dispara. `ReloadTimer` dura 2 s; mientras corre, `is_reloading()` es verdadero, y al terminar (`timeout`) se ejecuta `_on_reload_finished`. `cancel_reload()` lo detiene con `stop()` (sin `timeout`): lo usa el jugador al guardar el fusil.
5. **La recarga con `mini`.** `mini(30 - in_magazine, in_reserve)`: se pasan **las balas que faltan**, pero nunca más de las que hay en reserva. Con 10 en el cargador y 90 en reserva pasan 20; con 0 y 12 en reserva, pasan 12.
6. **`add_ammo` con tope.** `mini(in_reserve + amount, max_reserve)` nunca deja pasar de 180. Lo usará el objeto de balas (+15).
7. **Señal de munición.** Cada cambio llama `Events.player_ammo_changed.emit(cargador, reserva)`. El HUD de Edwin solo escucha esa señal; no conoce al fusil.
8. **Apuntar.** Cada frame el FOV se acerca al objetivo (50 si apuntas, 75 si no) con `lerpf(actual, objetivo, peso)`. Como el peso es pequeño (`10 * delta`), el cambio es suave.

9. **La bala no se ve (y es normal).** El raycast es invisible y llega al instante; no hay ningún objeto que viaje. Para que se note el disparo, `bullet_tracer.gd` dibuja una línea amarilla del cañón (`Muzzle`) al punto de impacto y una bolita donde pegó, y se borra sola a los 0,05 s. Es **solo un efecto**: si lo quitas, el daño funciona igual.

## Cómo probar
Abre `features/player/test/player_test.tscn` y pulsa **F6**. Hay 3 blancos blancos delante: cada disparo los pone más rojos y al 4.º desaparecen (100 / 25 = 4). Abajo a la izquierda ves `Munición: cargador / reserva`.
