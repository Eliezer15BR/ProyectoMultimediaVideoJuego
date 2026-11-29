# Respuestas: objetos recogibles y drops

1. Porque los 3 hacen lo mismo (detectar al jugador y recogerse con E). Solo cambia el tipo y el valor, que están en el `.tres`. Para +80: un `.tres` nuevo con `kind = HEALTH` y `amount = 80`, asignado a `stats`.
2. Capa 5 (`pickups`): donde **está** el objeto. Máscara 2 (`player`): lo que **detecta**. Con máscara 3 (`enemies`) detectaría a los enemigos y no al jugador, así que nunca aparecería el letrero.
3. Porque el jugador sabe qué tiene (`HealthComponent`, fusil) y si está lleno. Así el objeto no depende de cómo está armado el jugador por dentro.
4. `_unhandled_input` ve `interact` y llama `try_collect()`, que llama `collect(medkit)`. En el `match`, HEALTH: `health >= max_health` es verdadero y devuelve `false`. Como es `false`, no hay `queue_free()` y el botiquín se queda.
5. 0,52: no es menor que 0,40, pero sí que 0,65, así que cae un escudo. 0,70: no cae nada. Es un solo número y cada `return` termina la función, así que solo puede salir una opción.
6. Porque el `DropSpawner` lee `enemy.global_position` para poner el objeto. Si ya se borró, no hay posición (y daría error).
7. Para agregar el objeto al final del frame. La muerte pasa en medio de la física y agregar un `Area3D` en ese momento puede dar error.
8. Instanciar una vez `features/pickups/drop_spawner.tscn` como hijo de la raíz del nivel, y que sus enemigos emitan `enemy_died(self)` al morir (ya está en el contrato).

Práctica: 1 en `drop_spawner.tscn` (Inspector del nodo `DropSpawner` en la escena de prueba). 2 en `data/pickups/medkit.tres`. 3: instanciar `pickup.tscn` y asignarle `armor.tres` en `stats`.
