# Respuestas: ChuChus (Fase 1)

**No abrir hasta terminar el examen.**

## 1. Cambiar daño y radio de la molotov sin código
Archivo: `data/bosses/chuchus.tres` (o en el Inspector del recurso `ChuchusStats`).
- `molotov_damage = 50` (línea 16)
- `molotov_radius = 6.0` (línea 17)

## 2. Dónde se calcula la velocidad del arco parabólico
Archivo: `features/enemies/chuchus/thrown_object.gd`, función `_compute_arc_velocity(from: Vector3, to: Vector3, speed: float) -> Vector3` (líneas 78–83).

## 3. Si borras `_announce_boss.call_deferred()` y `Events.boss_health_changed.emit(...)`
- Si solo borras `_announce_boss.call_deferred()` (`chuchus.gd`, línea 42): al iniciar la escena la barra del jefe **no aparece** de inmediato (ni se actualiza el texto de `FASE 1`), sino recién cuando le haces el primer disparo (porque `HudBossBar.set_health()` la muestra automáticamente al recibir el primer `boss_health_changed`).
- Si además borras `Events.boss_health_changed.emit(...)` en `_on_health_changed()` (`chuchus.gd`, línea 183): la barra del jefe en el HUD **nunca aparece ni se actualiza** durante toda la pelea.

## 4. Si `collision_mask` de `thrown_object.tscn` pasa de `3` a `2`
La capa 1 (`world`) deja de ser detectada:
- Las coberturas (cajas, maderas, rocas) y el suelo dejan de detener los objetos lanzados, así que el jugador **ya no puede cubrirse** detrás de ellas.
- Si una **molotov** no toca directo al jugador, **atraviesa el suelo** sin explotar en área y sigue cayendo hasta desaparecer por `MAX_LIFETIME` (`5 s`).

## 5. Por qué se excluye `State.THROW` en `_on_health_changed()`
En `chuchus.gd` (línea 184), excluir `State.THROW` evita que dispararle a ChuChus mientras está lanzando un objeto interrumpa la animación `"throw"` con `"hit"`. Si quitáramos `State.THROW` de esa lista, cada bala que reciba mientras prepara el lanzamiento cortaría la animación `"throw"` y se vería el objeto salir en medio de la animación `"hit"`.

## 6. Si se quita `_impacted` en `_on_body_entered()`
En `thrown_object.gd` (líneas 119–127), la molotov no se borra de inmediato al impactar porque permanece `0,35 s` mostrando la esfera de explosión (`_show_blast_visual()`). Aunque se llama `set_deferred("monitoring", false)`, en el mismo frame físico o antes de que se aplique el `deferred` podrían dispararse múltiples colisiones (por ejemplo contra suelo + jugador o dos coberturas), ejecutando `_explode_area()` más de una vez y aplicando daño duplicado (`70` en vez de `35`).

## Práctica 1
1. Abrir `data/bosses/chuchus.tres` en el Inspector de Godot (o en texto).
2. Cambiar:
   - `max_health = 400`
   - `throw_cooldown = 1.5`
   - `can_damage = 25`
3. Guardar y ejecutar `features/enemies/chuchus/test/chuchus_test.tscn` (`F6`):
   - Verificar que lanza objetos el doble de rápido.
   - Pulsar `K` dos veces (`200 + 200 = 400`) y comprobar que ChuChus muere.
4. Al terminar el examen, descartar los cambios en la rama temporal (`docs/flujo/examen.md`).

## Práctica 2
1. En `features/enemies/chuchus/thrown_object.gd`, función `_apply_visual()` (línea 99), cambiar el material de `Kind.CRATE`:
   ```gdscript
   crate.material = _make_mat(Color(0.1, 1.0, 0.2), true)
   ```
2. En `_on_body_entered(body: Node3D)` (después de `_impacted = true`, línea 122), agregar:
   ```gdscript
   print("[Prueba] Impacto de tipo: %d con daño %d" % [kind, damage])
   ```
3. Ejecutar `chuchus_test.tscn` (`F6`) y comprobar que las cajas brillan en verde y que cada impacto imprime el tipo y el daño en la consola Output.

## Práctica 3
1. En `features/enemies/chuchus/thrown_object.gd`, línea 9:
   Cambiar:
   ```gdscript
   const ALL_KINDS: Array[Kind] = [Kind.MOLOTOV, Kind.CRATE, Kind.CAN]
   ```
   por:
   ```gdscript
   const ALL_KINDS: Array[Kind] = [Kind.MOLOTOV]
   ```
2. Ejecutar `chuchus_test.tscn` (`F6`) y verificar que todos los lanzamientos son molotovs con explosión en área.
3. Al terminar el examen, descartar los cambios siguiendo `docs/flujo/examen.md`.
