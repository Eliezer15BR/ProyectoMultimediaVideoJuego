# Vida, chaleco y muerte del jugador: explicación

## Qué hace la feature
El jugador ahora tiene un nodo hijo `HealthComponent` (el mismo componente que usarán los enemigos). Empieza cada nivel con **100 de vida** y **50 de chaleco** (máximo 100). Cuando recibe daño, el chaleco absorbe primero. Cada cambio se avisa a todo el juego por `Events` (`player_health_changed`, `player_vest_changed`), para que el HUD de Edwin solo tenga que escuchar. Al llegar a 0 de vida emite `player_died` y deja de moverse; la pantalla de Game Over es de la interfaz, no del jugador.

## Mapa de archivos
| Archivo | Qué cambió |
|---|---|
| `features/player/player_stats.gd` | Grupo nuevo "Vida": `max_health`, `max_armor`, `start_armor`. |
| `data/player/player_stats.tres` | Usa esos valores (100 / 100 / 50). |
| `features/player/player.tscn` | Nodo hijo nuevo `HealthComponent` (script `core/health_component.gd`). |
| `features/player/player.gd` | `_setup_health()` y `_on_died()`. |
| `features/player/test/damage_pad.gd` | Placa roja de prueba: al pisarla hace `take_damage(40)`. |
| `features/player/test/player_test.gd` | El texto muestra vida, chaleco y "MUERTO", escuchando `Events`. |

## Cómo funciona, paso a paso
**Al iniciar** (`player.gd`, `_ready` → `_setup_health()`):
1. Copia `stats.max_health`, `stats.max_armor` y `stats.start_armor` al `HealthComponent`. Así el balance sigue en el `.tres`, no en la escena.
2. Conecta las señales del componente:
   - `health_changed` → `Events.player_health_changed.emit` (se conecta **directamente** al `emit` de la señal global: cuando el componente avisa "vida 70 / 100", Events reenvía lo mismo a todos).
   - `armor_changed` → `Events.player_vest_changed.emit` (en `Events` se llama "vest", chaleco).
   - `died` → `_on_died`.
3. Llama `_health.reset()` para empezar con los valores del `.tres` y avisar los iniciales.

**Al recibir daño** (ejemplo, la placa roja): `damage_pad.gd` → `body.get_node_or_null("HealthComponent").take_damage(40)` → el componente baja chaleco/vida y emite sus señales → `Events` las reenvía → quien escuche (la escena de prueba, después el HUD) actualiza el texto.

**Al morir:** `_on_died()` emite `Events.player_died` y llama `set_physics_process(false)`: `_physics_process` deja de correr, así que ya no hay gravedad, ni movimiento, ni salto.

**Orden de `_ready`:** Godot ejecuta primero el `_ready` de los hijos y luego el del padre. Por eso la escena de prueba se conecta a `Events` **después** de que el jugador ya avisó sus valores iniciales, y los lee una vez a mano en su `_ready`. El HUD tendrá que hacer lo mismo (o recibirlos en el siguiente cambio).

## Dónde viven los valores
| Valor | Dónde |
|---|---|
| Vida máxima (100) | `data/player/player_stats.tres` → `max_health` |
| Chaleco máximo (100) | `data/player/player_stats.tres` → `max_armor` |
| Chaleco inicial (50) | `data/player/player_stats.tres` → `start_armor` |
| Daño de la placa de prueba (40) | `player_test.tscn` → nodo `DamagePad` → `damage` |

## Cómo cambiar X
1. **Más vida:** `player_stats.tres` → `max_health`.
2. **Empezar con el chaleco lleno:** `player_stats.tres` → `start_armor` = 100.
3. **Que la placa haga más daño:** `player_test.tscn` → `DamagePad` → `damage`.
4. **Que al morir el jugador siga pudiendo mirar con la cámara:** ya pasa (la cámara está en `player_camera.gd`, que no se desactiva). Para que no pueda: en `_on_died()`, desactivar también `$CameraPivot` con `set_process(false)` y `set_process_unhandled_input(false)`.
5. **Hacer al jugador invulnerable** (como la Docmasita): `$HealthComponent.invulnerable = true`.
6. **Saber si el jugador está muerto desde otro script:** `player.get_node("HealthComponent").is_dead()`.

## Qué pasa si se borra o rompe cada pieza
- **El nodo `HealthComponent` de `player.tscn`**: error al iniciar (`$HealthComponent` es `null`) y nada puede dañar al jugador.
- **Las líneas que copian `stats` al componente**: el componente usa sus valores por defecto (100 de vida, 0 de chaleco): el jugador empieza sin chaleco.
- **`_health.reset()` al final de `_setup_health()`**: se copian los valores nuevos, pero vida y chaleco siguen con los del primer `reset` (100 y 0), así que el chaleco inicial no se aplica.
- **Los `connect` a `Events`**: la vida baja de verdad, pero el HUD nunca se entera.
- **`set_physics_process(false)`**: el jugador muerto sigue caminando y saltando.
- **`Events.player_died.emit()`**: el jugador se queda quieto, pero no sale el Game Over.
