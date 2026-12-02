# Feature: Docmasita

## Qué hace
La Docmasita es una estatua coleccionable que aparece una vez en el Nivel 1, en uno de los puntos candidatos elegido al azar. El jugador la recoge con E y queda **guardada**: el slot del HUD se pone en "LISTA". Cuando el jugador pulsa F, se vuelve **inmune durante 10 segundos**: no pierde vida ni chaleco. El HUD muestra un efecto en pantalla y una cuenta atrás. Solo se usa una vez.

## Mapa de archivos
- `core/events.gd`: señales `docmasita_collected` y `docmasita_activated(duration: float)`.
- `features/pickups/docmasita_pickup.gd` / `.tscn`: la estatua en el mundo. Hereda de `Pickup` (`pickup.gd`), que ya hace girar, flotar, mostrar "E: recoger" y detectar la tecla E; solo cambia `try_collect()` para emitir `docmasita_collected`.
- `features/player/docmasita_power.gd` (`class_name DocmasitaPower`): guarda la Docmasita, escucha F y controla la inmunidad con un `Timer`.
- `features/player/player.gd`: `_add_docmasita_power()` crea el componente en `_ready()`.
- `features/player/player_stats.gd`: `docmasita_duration` (10 s).
- `features/ui/hud/hud.gd`: escucha las dos señales y actualiza el slot y el efecto.
- `features/levels/nivel1.gd`: `_spawn_docmasita()` pone la estatua en un `Marker3D` candidato al azar (de Leonel).

## Cómo funciona, paso a paso

### Recogerla (E)
1. `_on_body_entered()` (heredada de `pickup.gd`) detecta al jugador (grupo `player`) y muestra el letrero.
2. `_unhandled_input()` (también de `pickup.gd`) ve la acción `interact` y llama `try_collect()`.
3. `try_collect()` de `docmasita_pickup.gd` emite `Events.docmasita_collected` y borra la estatua con `queue_free()`.
4. Dos nodos escuchan esa señal:
   - `DocmasitaPower._on_collected()` pone `_available = true`.
   - `hud.gd` llama `_docmasita_slot.set_available(true)` (con `bind(true)`) y el slot dice "LISTA".

### Usarla (F)
1. `DocmasitaPower._unhandled_input()` ve `use_docmasita`. Solo hace algo si `_available` es `true`.
2. `_activate()` pone `_available = false` y `health.invulnerable = true`, arranca `_timer` con `duration` y emite `Events.docmasita_activated(duration)`.
3. `hud.gd` llama `trigger_docmasita(duration)`: cuenta atrás en el slot y efecto en pantalla.
4. Mientras dura, `HealthComponent.take_damage()` sale al principio porque `invulnerable` es `true`.
5. Cuando el `Timer` termina, `_on_timer_timeout()` pone `invulnerable = false`.

## Dónde viven los valores
- Duración de la inmunidad: `data/player/player_stats.tres` → `docmasita_duration` (por defecto 10.0 en `player_stats.gd`). Viene de `docs/decisiones.md`.
- Tecla: acción `use_docmasita` del Input Map (F y botón 10 del mando).
- Puntos donde puede aparecer: `data/levels/niveles.json` → `docmasita_candidatos` del Nivel 1.
- Giro y flotación de la estatua: constantes `SPIN_SPEED`, `BOB_AMPLITUDE` y `BOB_SPEED` en `pickup.gd` (las comparte con los botiquines). Altura: `TARGET_HEIGHT` en `docmasita_pickup.gd`.

## Cómo cambiar X
1. **Inmunidad más larga o más corta**: `data/player/player_stats.tres`, `docmasita_duration` (la cuenta del HUD cambia sola).
2. **Cambiar la tecla**: Proyecto > Configuración del proyecto > Mapa de entradas > `use_docmasita`.
3. **Que la estatua gire más rápido**: `pickup.gd`, `SPIN_SPEED` (también cambia los demás pickups).
4. **Que la estatua sea más grande**: `docmasita_pickup.gd`, `TARGET_HEIGHT`.
5. **Añadir un lugar donde puede aparecer**: un nuevo candidato en `docmasita_candidatos` de `niveles.json` (y regenerar la escena).
6. **Que se pueda usar varias veces**: en `docmasita_power.gd` `_activate()`, quitar `_available = false`.

## Qué pasa si se borra o rompe cada pieza
- **Borrar `Events.docmasita_collected.emit()`** en el pickup: la estatua desaparece, pero ni el jugador ni el HUD se enteran. F no hace nada.
- **Borrar `_add_docmasita_power()`** en `player.gd`: el HUD dice "LISTA", pero F no hace nada.
- **Borrar `health.invulnerable = true`**: sale el efecto y la cuenta, pero el jugador sigue recibiendo daño.
- **Borrar `_on_timer_timeout()` o su `connect`**: el jugador queda inmune para siempre.
- **Borrar `_available = false`**: se puede usar infinitas veces.
- **Borrar el `if _available`**: F funciona sin haberla recogido.
- **Borrar las señales de `events.gd`**: no compila.
