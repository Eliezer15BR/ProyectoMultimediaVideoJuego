# Respuestas: Docmasita

1. `Events.docmasita_collected` (`docmasita_pickup.gd`, línea 52). La escuchan:
   - `DocmasitaPower._on_collected()`, que pone `_available = true`.
   - `hud.gd`, conectada en la línea 152 con `set_docmasita_available.bind(true)`: el slot pasa a "LISTA".
2. En `data/player/player_stats.tres` → `docmasita_duration`, declarada en `features/player/player_stats.gd` línea 31 con valor 10.0. No está escrita en el código por la regla "sin números mágicos": los valores de balance viven en `.tres` y se cambian desde el Inspector. `player.gd` `_add_docmasita_power()` la copia en `power.duration` (línea 179).
3. `if _available and event.is_action_pressed("use_docmasita"):` en `docmasita_power.gd` línea 24. Como `_available` empieza en `false`, no entra.
4. `_activate()` pone `health.invulnerable = true` (línea 31). `take_damage()` en `core/health_component.gd` empieza con `if invulnerable or is_dead() or amount <= 0: return`, así que sale sin restar nada.
5. El `Timer` termina, pero nadie llama `_on_timer_timeout()`, así que `invulnerable` nunca vuelve a `false`: el jugador queda inmune todo el nivel. El HUD sí termina su cuenta atrás, porque tiene su propio contador.
6. Por la regla "señales hacia arriba": el pickup no necesita saber que existe un HUD ni cómo se llama su función. Así pueden escuchar varios a la vez (el jugador y el HUD), y si el HUD cambia, el pickup no se rompe. Además, recorrer todo el árbol es más lento y frágil.

## Práctica
1. `data/player/player_stats.tres` en el Inspector: `docmasita_duration = 5.0`. Jugar, recoger con E, pulsar F: la cuenta empieza en 5,0. Volver a 10.
2. En `features/player/docmasita_power.gd`:
   - Cambiar `var _available: bool = false` por `var _uses: int = 0`.
   - En `_on_collected()`: `_uses = 2`.
   - En `_unhandled_input()`: `if _uses > 0 and event.is_action_pressed("use_docmasita"):`.
   - En `_activate()`: cambiar `_available = false` por `_uses -= 1`.

   Comprobar jugando: F funciona dos veces y la tercera no. (El slot del HUD vuelve a "bloqueado" tras la primera; eso es solo visual.)
