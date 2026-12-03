# Explicación: la Docmasita se conserva al pasar al Nivel 2

## Qué hace
Antes, si recogías la Docmasita en el Nivel 1 y no la usabas, desaparecía al llegar al Nivel 2. Ahora se conserva: en el Nivel 2 el HUD la sigue mostrando y puedes activarla con F. Se pierde solo cuando la usas o cuando empiezas una partida nueva ("jugar" o "reiniciar juego").

## Por qué fallaba
El estado "tengo la Docmasita" vivía solo en la variable `_available` de `DocmasitaPower`, que es hijo del jugador. Al cambiar de nivel, Godot destruye la escena completa (jugador, `DocmasitaPower` y HUD) y crea una nueva, así que `_available` volvía a `false`.

## Mapa de archivos
- `core/game.gd` (autoload `Game`): nueva variable `has_docmasita`. Como `Game` es un autoload, **no se destruye al cambiar de escena**: sirve de "bolsillo" entre niveles. También la pone en `false` en `start_game()` y `restart_game()`.
- `features/player/docmasita_power.gd`: escribe en `Game.has_docmasita` cuando la recoges o la usas, y la lee en `_ready()` para recuperarla al empezar un nivel.

No se tocó el HUD: se reutiliza la señal que ya escuchaba.

## Cómo funciona, paso a paso
1. **Recoges la Docmasita (Nivel 1).** `docmasita_pickup.gd` emite `Events.docmasita_collected`.
   - `DocmasitaPower._on_collected()` pone `_available = true` y `Game.has_docmasita = true`.
   - El HUD (`hud.gd`) enciende el espacio de la Docmasita.
2. **Pasas al Nivel 2.** La escena vieja se destruye. `Game.has_docmasita` sigue en `true`.
3. **Aparece el jugador nuevo.** En `DocmasitaPower._ready()`:
   ```gdscript
   if Game.has_docmasita:
       Events.docmasita_collected.emit.call_deferred()
   ```
   Se vuelve a emitir **la misma señal** del paso 1, y el jugador y el HUD reaccionan como si la hubieras recogido otra vez.
4. **¿Por qué `call_deferred()`?** Cuando corre este `_ready()`, el HUD quizá todavía no se conectó a la señal. `call_deferred()` espera al final del fotograma, cuando todo el nivel ya está listo.
5. **La usas con F.** `_activate()` pone `_available = false` y `Game.has_docmasita = false`, así no reaparece en el siguiente nivel.
6. **Partida nueva.** `Game.start_game()` y `Game.restart_game()` ponen `has_docmasita = false`.

## Dónde viven los valores
Esta feature no añade números de balance. La duración sigue en `data/player/player_stats.tres` (`docmasita_duration`). El único dato nuevo es el booleano `Game.has_docmasita`.

## Cómo cambiar X
- **Que la Docmasita NO pase de nivel (como antes):** en `docmasita_power.gd`, borra el bloque `if Game.has_docmasita:` de `_ready()`.
- **Que "reiniciar juego" la conserve:** en `core/game.gd`, borra `has_docmasita = false` de `restart_game()`.
- **Empezar la partida ya con la Docmasita (para probar):** en `core/game.gd`, en `start_game()`, cambia `has_docmasita = false` por `true`.
- **Probar rápido:** recógela en el Nivel 1 y pulsa F12 (`skip_level`) para saltar al Nivel 2.
- **Que se pierda al morir y reiniciar nivel:** en `core/game.gd`, añade `has_docmasita = false` al inicio de `restart_level()`.

## Qué pasa si se borra o rompe cada pieza
- **Borrar `var has_docmasita` en `game.gd`:** error de script; `docmasita_power.gd` usa `Game.has_docmasita` y el juego no carga al jugador.
- **Borrar `Game.has_docmasita = true` en `_on_collected()`:** el bolsillo nunca se llena; vuelve el error original.
- **Borrar `Game.has_docmasita = false` en `_activate()`:** si la usas en el Nivel 1, reaparece en el Nivel 2 (uso gratis).
- **Quitar `.call_deferred()` y emitir directo:** el jugador la recupera, pero el HUD puede no enterarse (no la muestra) si aún no estaba conectado.
- **Borrar `has_docmasita = false` de `start_game()`:** al volver al menú y jugar de nuevo, la tendrías sin recogerla.

## Detalle a tener en cuenta
"Reiniciar nivel" (`restart_level()`) no toca `has_docmasita`: conserva lo que tengas en ese momento. Si la recoges en el Nivel 1 y reinicias el nivel, la mantienes y además el pickup vuelve a aparecer en el mapa.
