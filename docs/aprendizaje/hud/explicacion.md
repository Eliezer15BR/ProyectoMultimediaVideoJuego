# Feature: HUD conectado al juego

## Qué hace
El HUD (`features/ui/hud/`, hecho por Edwin) tiene todo el dibujo en `hud.tscn`: barras de vida y chaleco, panel del arma, barra de recarga, mira, slot de Docmasita y barra del jefe. Esta feature lo **conecta al juego real**: muestra los valores iniciales del jugador, cambia el panel al pasar del fusil al cuchillo (Q) y muestra la barra de recarga. El HUD no conoce al jugador: solo escucha señales del autoload `Events`.

## Mapa de archivos
- `core/events.gd`: nueva señal `player_reload_started(duration: float)`.
- `features/weapons/rifle.gd`: avisa la munición inicial con `call_deferred` y emite `player_reload_started` al empezar a recargar.
- `features/player/player.gd`: nueva función `_announce_state()`, que repite vida, chaleco y arma al iniciar.
- `features/ui/hud/hud.tscn`: todos los nodos del HUD. Los que usan los scripts tienen nombre único (`%VitalBars`, `%WeaponPanel`, `%HealthBar`, `%MagLabel`...).
- `features/ui/hud/hud.gd`: en `_ready()` conecta cada señal de `Events` con su componente; guarda la última munición en `_ammo`.
- `hud_vital_bars.gd`, `hud_weapon_panel.gd`, `hud_boss_bar.gd`, `components/hud_docmasita_slot.gd`: cada componente solo actualiza sus nodos (textos, barras, animaciones).

## Cómo funciona, paso a paso

### El problema de los valores iniciales
En `nivel1.tscn` el nodo `GameHud` está **debajo** del `Player`. Godot ejecuta `_ready()` en orden, así que el jugador y el fusil avisaban sus valores cuando el HUD todavía no estaba conectado a `Events`, y esos avisos se perdían. La solución es `call_deferred`: deja la llamada para el final del frame, cuando todos los nodos ya hicieron su `_ready()`.

1. `rifle.gd` `_ready()` llama `_emit_ammo.call_deferred()`.
2. `player.gd` `_ready()` llama `_announce_state.call_deferred()`.
3. `hud.gd` `_ready()` se conecta a `Events`.
4. Al final del frame se ejecutan las llamadas diferidas: llegan munición, vida, chaleco y arma, y el HUD ya los escucha.

### Cambiar de arma (Q)
1. `player.gd` `_equip()` emite `Events.player_weapon_changed("rifle")` o `("melee")`.
2. `hud.gd` `_on_weapon_changed()` llama `_weapon_panel.set_weapon("FUSIL", true)` o `set_weapon("CUCHILLO", false)`.
3. Al volver al fusil, `set_weapon` deja la reserva en "/ 0", así que el HUD vuelve a llamar `_weapon_panel.set_ammo(_ammo.x, _ammo.y)` con la última munición que guardó.

### Recargar (R)
1. `rifle.gd` `start_reload()` arranca el `ReloadTimer` y emite `Events.player_reload_started(stats.reload_time)`.
2. `hud.gd` lo conecta directo a `_weapon_panel.start_reload(duration)`, que muestra la barra durante esos segundos.
3. Si se cambia al cuchillo, `set_weapon(..., false)` cancela la barra.

## Dónde viven los valores
- Duración de la recarga: `data/weapons/rifle.tres` → `reload_time` (la barra usa el mismo valor).
- Texto del arma: `"FUSIL"` y `"CUCHILLO"` en `hud.gd` `_on_weapon_changed()`.
- Íconos: `ICON_RIFLE` e `ICON_MELEE` en `hud_weapon_panel.gd`.
- Aviso de pocas balas: `LOW_AMMO_THRESHOLD` (6) en `hud_weapon_panel.gd`.

## Cómo cambiar X
1. **Cambiar el nombre que sale del cuchillo**: `hud.gd`, `_on_weapon_changed()`, el texto `"CUCHILLO"`.
2. **Cambiar el ícono de un arma**: `hud_weapon_panel.gd`, constantes `ICON_RIFLE` o `ICON_MELEE`.
3. **Que la recarga sea más lenta (y la barra también)**: `data/weapons/rifle.tres`, `reload_time`.
4. **Que parpadee antes por pocas balas**: `hud_weapon_panel.gd`, `LOW_AMMO_THRESHOLD`.
5. **Que el HUD escuche una señal nueva**: añadir una línea `Events.<señal>.connect(...)` en `hud.gd` `_ready()`.
6. **Mover o cambiar el aspecto de un panel (tamaño, color, fuente)**: abrir `hud.tscn` y editar el nodo en el Inspector (por ejemplo `VitalBars` o `WeaponPanel`).
7. **Probar el HUD sin jugar**: escena `features/ui/test/ui_sandbox_test.tscn`.

## Qué pasa si se borra o rompe cada pieza
- **Quitar `call_deferred` en `rifle.gd` o `player.gd`**: al empezar el HUD muestra sus valores de ejemplo (30 / 90, vida y chaleco por defecto) hasta el primer cambio.
- **Borrar `_announce_state()`**: el juego no compila porque `_ready()` la llama.
- **Borrar la línea `player_weapon_changed.connect`**: el panel siempre dice FUSIL aunque tengas el cuchillo.
- **Borrar `set_ammo(_ammo.x, _ammo.y)`**: al volver al fusil la reserva sale "/ 0" hasta disparar.
- **Borrar la emisión `player_reload_started`**: la recarga funciona, pero no aparece la barra.
- **Borrar la señal en `events.gd`**: no compila, porque `rifle.gd` y `hud.gd` la usan.
