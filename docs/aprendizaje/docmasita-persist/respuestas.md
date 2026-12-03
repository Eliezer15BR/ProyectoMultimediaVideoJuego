# Respuestas: la Docmasita se conserva al pasar al Nivel 2

**No abras este archivo hasta terminar el examen.**

1. El estado vivía en `_available` de `DocmasitaPower`, hijo del jugador. Al cambiar de nivel se destruye toda la escena y el jugador nuevo empieza con `_available = false`. `Game` es un autoload: Godot lo crea una vez y no lo destruye al cambiar de escena, así que `has_docmasita` sobrevive.

2. `true`: `features/player/docmasita_power.gd`, en `_on_collected()`. `false`: en `_activate()` del mismo archivo (al usarla), y en `core/game.gd` dentro de `start_game()` y `restart_game()`.

3. En `DocmasitaPower._ready()`, si `Game.has_docmasita` es `true`, se emite `Events.docmasita_collected` (con `call_deferred()`). El HUD ya escuchaba esa señal (`hud.gd`, `Events.docmasita_collected.connect(...)`) y enciende su espacio igual que cuando la recoges. El propio `DocmasitaPower` también la recibe y pone `_available = true`.

4. La señal se emitiría durante la creación del nivel; si el HUD todavía no ejecutó su `_ready()` (donde se conecta), no la recibiría y no mostraría la Docmasita, aunque el jugador sí podría usarla con F. `call_deferred()` la emite al final del fotograma, cuando todos los nodos están listos.

5. Si la usas en el Nivel 1, `has_docmasita` queda en `true`, y al llegar al Nivel 2 la recuperas: podrías usarla otra vez gratis.

## Práctica
1. En `features/player/docmasita_power.gd`, función `_ready()`, borra (o comenta con `#`) las dos líneas:
   ```gdscript
   if Game.has_docmasita:
       Events.docmasita_collected.emit.call_deferred()
   ```
   Juega, recógela, F12: el HUD del Nivel 2 no la muestra y F no hace nada. Deshaz el cambio.

2. En `core/game.gd`, función `restart_level()`, añade como primera línea:
   ```gdscript
   has_docmasita = false
   ```
   Juega, recógela en el Nivel 1, pausa y "reiniciar nivel": el HUD ya no la muestra. Puedes volver a recogerla del mapa porque el nivel la vuelve a colocar.
