# Respuestas: Nivel 2 (La hacienda de ChuChus)

**No abrir hasta terminar el examen.**

## 1. Dónde se configuran el cielo, la luz y la niebla del Nivel 2
En `features/levels/nivel2.tscn`: el nodo `Sun` (`DirectionalLight3D`: color y energía del sol) y el nodo `WorldEnvironment` (su `Environment` tiene el cielo y la niebla). Se cambian en el Inspector.

## 2. Dónde aparece ChuChus y se emite `level_completed`
Archivo: `features/levels/nivel2.gd`:
- `_spawn_chuchus()` instancia `chuchus.tscn` sobre `N2_BOSS_CHUCHUS`.
- `_on_enemy_died(enemy: Node)` comprueba `enemy.is_in_group("chuchus")` y emite `Events.level_completed.emit("nivel2")`.

## 3. Por qué la posición va antes de `add_child()`
`chuchus.gd` guarda su punto de inicio en `_ready()` (ChuchusPhases lo usa como lugar de retirada de respaldo). `_ready()` se ejecuta al hacer `add_child()`. Si la posición se pusiera después, ChuChus guardaría `(0, 0, 0)` como su inicio.

## 4. Para qué sirve `_completed`
Es una protección para emitir `level_completed` **una sola vez**. Hoy ChuChus avisa su muerte una sola vez, pero si algún día llegara un segundo aviso del grupo `chuchus`, sin `_completed` la victoria se anunciaría dos veces.

## 5. Si se borran `N2_PLANTA_1` y `N2_PLANTA_2` (o su `metadata/tipo`)
En Fase 2, `ChuchusReinforcements.find_reserve_position()` busca `Marker3D` con `get_meta("tipo", "") == "cajas_planta"`. Si no hay, usa la posición de respaldo (el punto de inicio de ChuChus) y deja de retirarse a las cajas de planta del fondo.

## 6. `bonus_ammo = 1000`
No. `nivel2.gd` llama `player.add_ammo(1000)`, que llama `rifle.add_ammo()`, y ahí `in_reserve = mini(in_reserve + amount, stats.max_reserve)`: la reserva nunca pasa de `max_reserve` (`data/weapons/rifle.tres`). Para tener más balas también hay que subir `max_reserve`.

## Práctica 1
1. Abrir `features/levels/nivel2.tscn`.
2. Nodo `Sun` → Inspector: `Light Energy = 0.5`, `Light Color` azulado (por ejemplo `0.55, 0.65, 0.95`).
3. Nodo `WorldEnvironment` → `Environment` → `Sky` → `Sky Material`: oscurecer `Sky Top Color` y `Sky Horizon Color`.
4. `F6` para comprobar.

## Práctica 2
1. En `nivel2.tscn`, desplegar `ChapareHorizon` y seleccionar los nodos `FarPeak*` (con Shift se seleccionan varios).
2. Inspector → `Transform` → `Scale`: subir la Y (por ejemplo de `1` a `1.5`).
3. `F6` para comprobar.

## Práctica 3
1. En `features/levels/nivel2.gd`, función `_on_enemy_died()`, añadir el `print`:
   ```gdscript
   func _on_enemy_died(enemy: Node) -> void:
       if not _completed and enemy.is_in_group("chuchus"):
           _completed = true
           print("[Nivel2] ¡General ChuChus derrotado! Nivel completado.")
           Events.level_completed.emit("nivel2")
   ```
2. Probar en `nivel2.tscn` (`F6`) derrotando a ChuChus y verificar el mensaje en Output.
3. Al terminar el examen, descartar los cambios en la rama temporal (`docs/flujo/examen.md`).
