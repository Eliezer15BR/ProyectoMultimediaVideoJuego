# Respuestas: fusil

1. Sale de la cámara (`project_ray_origin`) en la dirección del centro de la pantalla (`project_ray_normal`), que es donde está la mira. Así la bala va exactamente a donde apuntas. Desde el cañón, que está a un lado, no coincidiría con la mira.
2. Capas 1 (`world`, vale 1) y 3 (`enemies`, vale 4): 1 + 4 = 5. Con `0b100` solo vería enemigos: las balas atravesarían muros y coberturas.
3. Porque la cámara está detrás del jugador: el rayo pasaría por su cuerpo y se golpearía a sí mismo. (El jugador está en la capa 2, pero excluirlo deja claro que nunca se dispara a sí mismo.)
4. `intersect_ray` devuelve el **primer** objeto que toca. El fusil busca un hijo `HealthComponent` en ese objeto: el muro no tiene, así que no pasa nada. No necesita saber el tipo porque todos los que reciben daño cumplen el mismo contrato (`take_damage`).
5. Faltan 30 - 7 = 23, pero solo hay 15: `mini(23, 15) = 15`. Queda 22 en el cargador y 0 en reserva.
6. El `FireTimer`: tras cada bala arranca con `1.0 / fire_rate` (0,166 s) y mientras no termine `try_fire` sale sin disparar.
7. Señales hacia arriba: el fusil no debe conocer al HUD y el HUD no debe depender de dónde está el fusil. Con `Events` cualquiera puede escuchar sin conocerse (y el HUD lo hace Edwin en otra carpeta).
8. Mezcla el FOV actual con el objetivo un poco cada frame, por eso el cambio es suave. Multiplicar por `delta` hace que la velocidad sea la misma a 30 o a 144 FPS.
9. Porque el disparo es un raycast: una comprobación instantánea e invisible, no un objeto que vuela. La línea es un efecto visual que dura 0,05 s. Si se quita, el daño sigue igual, porque lo hace `_hit_target` con el resultado del rayo.

Práctica: 1 y 2 en `data/weapons/rifle.tres`. 3 en `data/player/player_stats.tres` (`aim_fov`). 4: no llega, la caja está en la capa 1 (`world`) y el rayo se detiene en lo primero que toca.
