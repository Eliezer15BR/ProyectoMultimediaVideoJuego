# Respuestas: ChuChus (Fases 2 y 3)

**No abrir hasta terminar el examen.**

## 1. Cambiar radar de guardias y umbral de Fase 2 sin código
Archivo: `data/bosses/chuchus.tres` (o en el Inspector del recurso `ChuchusStats`).
- `guard_radar_range = 30.0` (línea 26)
- `phase2_health_threshold = 700` (línea 23)

## 2. Dónde se asigna `guard.tres` y se duplica el recurso en memoria
Archivo: `features/enemies/chuchus/chuchus_reinforcements.gd`.
- En `spawn_all()` (líneas 29–50) se carga `GUARD_STATS` (`res://data/enemies/guard.tres`).
- En `_spawn_one()` (línea 64) y `_make_arena_stats()` (líneas 72–84) se llama `base_stats.duplicate()` en memoria y se asigna la copia a `enemy.set("stats", ...)`, sin modificar los `.tres` de Leonel.

## 3. Si borras `_health.invulnerable = false` en `_enter_phase3()`
En `features/enemies/chuchus/chuchus_phases.gd` (línea 134), ChuChus cambia visualmente a Fase 3 (aura rojiza, HUD en `FASE 3`, rugido y `+20%` de velocidad y daño), pero su `HealthComponent` sigue con `invulnerable = true`: ignora todo daño y **es imposible derrotarlo**.

## 4. Si borras `enemy.add_to_group(group_name)` en `_spawn_one()`
En `features/enemies/chuchus/chuchus_reinforcements.gd` (línea 66), los refuerzos aparecen y pelean, pero al morir `_on_enemy_died()` en `chuchus_phases.gd` (línea 105) comprueba `enemy.is_in_group(REINFORCEMENT_GROUP)` y da `false`. Por tanto `_alive_reinforcements` nunca baja a `0`, **la Fase 3 nunca empieza** y ChuChus queda invulnerable para siempre.

## 5. Por qué `enemy.position = pos` va antes de `scene.add_child(enemy)`
En `features/enemies/chuchus/chuchus_reinforcements.gd` (líneas 65–67), cuando se ejecuta `add_child(enemy)` se dispara inmediatamente `EnemyBase._ready()`, que guarda `_spawn_position = global_position` para la patrulla. Si se asignara `position` después de `add_child()`, `_spawn_position` quedaría en `(0, 0, 0)` y los refuerzos patrullarían hacia el centro del mapa en vez de su marcador `N2_Rxx`.

## 6. Si `_on_throw_finished()` siempre pasa a `State.CHASE`
En `features/enemies/chuchus/chuchus.gd` (líneas 120–122), durante la Fase 2 ChuChus está en `State.PHASE2_HOLD` en las reservas. En cuanto lance el primer objeto y termine la animación, volvería a `State.CHASE`, **abandonaría las reservas de planta y perseguiría cuerpo a cuerpo al jugador mientras sigue siendo invulnerable**.

## Práctica 1
1. Abrir `data/bosses/chuchus.tres` en el Inspector de Godot (o en texto).
2. Cambiar:
   - `phase2_health_threshold = 800`
   - `phase3_speed_multiplier = 2.0`
   - `guard_radar_range = 25.0`
3. Ejecutar `features/enemies/chuchus/test/chuchus_test.tscn` (`F6`):
   - Pulsar `K` una sola vez (`1000 → 800`): activa Fase 2 de inmediato.
   - Pulsar `L` 8 veces: entra en Fase 3 y corre a `9 m/s` (el doble).
4. Al terminar el examen, descartar los cambios siguiendo `docs/flujo/examen.md`.

## Práctica 2
1. En `features/enemies/chuchus/chuchus_phase_visuals.gd`, función `set_phase_aura()` (líneas 16–19), cambiar los colores:
   ```gdscript
   if phase == 2:
       boss.add_child(_make_aura(1.15, 2.9, Color(1.0, 0.85, 0.15, 0.30)))
   elif phase == 3:
       boss.add_child(_make_aura(1.05, 2.7, Color(0.65, 0.15, 0.95, 0.25)))
   ```
2. Ejecutar `chuchus_test.tscn` (`F6`): vaciar su barra con `K` × 5 (200 cada vez; escudo amarillo dorado) y eliminar los refuerzos (hasta 5) con `L` (aura morada).

## Práctica 3
1. En `features/enemies/chuchus/chuchus_phases.gd`, función `_enter_phase3()` (líneas 132–142), después de `_health.invulnerable = false` agregar:
   ```gdscript
   _health.heal(100)
   print("[Prueba] ChuChus entra en Fase 3 con vida: %d" % _health.health)
   ```
2. Ejecutar `chuchus_test.tscn` (`F6`), llegar a Fase 2 con `K` × 5 y eliminar los refuerzos (hasta 5) con `L`. Comprobar que la barra del HUD sube a `500 / 1000` y aparece el mensaje en Output.
3. Al terminar el examen, descartar los cambios en la rama temporal (`docs/flujo/examen.md`).
