# Respuestas: HUD conectado al juego

1. `GameHud` está debajo de `Player` en `nivel1.tscn`, y Godot ejecuta `_ready()` en ese orden. El jugador y el fusil avisaban su vida, chaleco, arma y munición en su `_ready()`, antes de que el HUD se conectara a `Events` en `_connect_events()`. Nadie escuchaba esos avisos y se perdían.
2. Deja la llamada para el final del frame, cuando todos los nodos ya terminaron su `_ready()`. Se usa en `features/weapons/rifle.gd` (`_emit_ammo.call_deferred()`, línea 34) y en `features/player/player.gd` (`_announce_state.call_deferred()`, línea 33).
3. `rifle.gd` `_process()` ve la acción `reload` y llama `start_reload()` (línea 65). Esta función arranca `_reload_timer` y emite `Events.player_reload_started.emit(stats.reload_time)` (línea 69). `hud.gd` la tiene conectada a `start_reload(duration)` (línea 151), que llama `_weapon_panel.start_reload(duration)` y aparece la barra.
4. Para recordar la última munición (`set_ammo`, línea 43). Al volver al fusil, `set_weapon` deja la reserva en "/ 0". Sin `_ammo`, el HUD mostraría "/ 0" hasta el siguiente disparo, porque el fusil no vuelve a avisar su munición al cambiar de arma.
5. El panel nunca cambia: siempre dice FUSIL y muestra balas, aunque tengas el cuchillo en la mano.
6. Por la regla "señales hacia arriba" y para que estén desacoplados: el HUD funciona sin saber cómo está armado el jugador (se puede probar en `ui_sandbox_test.tscn` sin jugador), y el jugador no sabe que existe un HUD.

## Práctica
1. `features/ui/hud/hud.gd`, función `_on_weapon_changed()` (línea 157): cambiar `"CUCHILLO"` por `"CUCHILLO DE COMBATE"`. Jugar el Nivel 1 y pulsar Q.
2. `data/weapons/rifle.tres` en el Inspector: `reload_time = 4.0`. La barra usa el mismo valor porque llega en la señal `player_reload_started(stats.reload_time)`. Después volver al valor original.
