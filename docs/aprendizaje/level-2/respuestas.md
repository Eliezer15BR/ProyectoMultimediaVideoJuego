# Respuestas: Nivel 2 (La hacienda de ChuChus)

**No abrir hasta terminar el examen.**

## 1. Dónde se configuran el cielo, la luz y la niebla del Nivel 2
Archivo: `tools/nivel2_decor.gd`, función `add_environment(root: Node3D)` (líneas 37–63).

## 2. Dónde aparece ChuChus y se emite `level_completed`
Archivo: `features/levels/nivel2.gd`:
- `_spawn_chuchus()` (líneas 20–29) instancia `chuchus.tscn` sobre `N2_BOSS_CHUCHUS`.
- `_on_enemy_died(enemy: Node)` (líneas 33–36) comprueba `enemy.is_in_group("chuchus")` y emite `Events.level_completed.emit("nivel2")`.

## 3. Si no se oculta `N2_Z1/Visual` en `skin_level()`
En `tools/nivel2_decor.gd` (líneas 69–70), `N2_Z1/Visual` es un plano verde liso creado por `level_builder.gd` justo encima del suelo base (`Ground`, que está `2 cm` más abajo). Si queda visible, tapa la textura del suelo y genera parpadeo visual (z-fighting) al moverse la cámara.

## 4. Por qué `_set_owner()` comprueba `child.scene_file_path == ""`
En `tools/build_nivel2.gd` (líneas 86–90), los nodos que provienen de una escena externa instanciada (`Player`, `GameHud`, `DropSpawner`, botiquines, árboles `.gltf`, helicóptero `.glb`) tienen `scene_file_path != ""`. Si se cambiara el `owner` de sus hijos internos al nodo raíz `Nivel2`, Godot copiaría toda su jerarquía interna dentro de `nivel2.tscn` en vez de guardar una instancia enlazada, inflando la escena y desconectándola de futuros cambios en `player.tscn` o `hud.tscn`.

## 5. Si se borran `N2_PLANTA_1` y `N2_PLANTA_2` (o su `metadata/tipo`)
En Fase 2, `ChuchusReinforcements.find_reserve_position()` busca `Marker3D` con `get_meta("tipo", "") == "cajas_planta"`. Si se eliminan, usa la posición de respaldo (`_spawn_pos`, en el centro norte `(0, 0, -12)`) y ChuChus deja de retirarse a las pilas de cajas de planta del fondo.

## 6. Por qué `level_builder.gd` no duplica el nivel al jugar `nivel2.tscn`
En `features/levels/level_builder.gd` (`_ready()`, líneas 33–34), antes de llamar a `build()` comprueba `if has_node("PlayerStart"): return`. Como `nivel2.tscn` ya fue generada y guardada con `PlayerStart` y todas las piezas, **la escena manda** y `build()` no vuelve a ejecutarse.

## Práctica 1
1. En `tools/nivel2_decor.gd`, función `add_environment()` (líneas 37–63), cambiar por ejemplo:
   - `sun.light_energy = 0.5`
   - `sun.light_color = Color(0.55, 0.65, 0.95)`
   - `sky_mat.sky_top_color = Color(0.05, 0.08, 0.20)`
   - `sky_mat.sky_horizon_color = Color(0.15, 0.22, 0.40)`
2. Abrir `tools/build_nivel2.gd` en Godot y pulsar `Ctrl + Shift + X`.
3. Abrir `features/levels/nivel2.tscn` y pulsar `F6` para comprobar el ambiente nocturno.

## Práctica 2
1. En `tools/nivel2_horizon.gd`, función `add_all()` (líneas 30–38), en la llamada de `"FarPeak"` cambiar:
   - `min_h` de `30.0` a `45.0`
   - `max_h` de `52.0` a `75.0`
   - color de `Color(0.24, 0.30, 0.26)` a `Color(0.32, 0.22, 0.36)`
2. Ejecutar `tools/build_nivel2.gd` (`Ctrl + Shift + X`) y probar `nivel2.tscn` con `F6`.

## Práctica 3
1. En `features/levels/nivel2.gd`, función `_on_enemy_died()` (líneas 33–36), añadir el `print`:
   ```gdscript
   func _on_enemy_died(enemy: Node) -> void:
       if not _completed and enemy.is_in_group("chuchus"):
           _completed = true
           print("[Nivel2] ¡General ChuChus derrotado! Nivel completado.")
           Events.level_completed.emit("nivel2")
   ```
2. Probar en `nivel2.tscn` (`F6`) derrotando a ChuChus y verificar el mensaje en Output.
3. Al terminar el examen, descartar los cambios en la rama temporal (`docs/flujo/examen.md`).
