# ChuChus (Fase 1): explicación

## Qué hace la feature
Implementa al jefe final **General ChuChus** en su **Fase 1** (`1000` de vida), usando su modelo 3D (`assets/models/chuchus.glb`) y su librería de animaciones (`assets/animations/libraries/chuchus.tres`). ChuChus detecta al jugador en la arena (`60 m`), lo persigue a `4,5 m/s`, lo golpea cuerpo a cuerpo (`30` de daño cada `1,2 s` a `2 m`) y, cuando está entre `2 m` y `20 m`, se detiene cada `3 s` para lanzar al azar una **molotov** (`35` en área), una **caja** (`20`) o una **lata** (`10`) en arco parabólico. Emite `Events.boss_phase_changed` y `Events.boss_health_changed` para actualizar la barra del jefe en el HUD, y `Events.enemy_died` al morir antes de borrarse.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/enemies/chuchus/chuchus_stats.gd` | Recurso `ChuchusStats` con todos los valores de balance editables en el Inspector. |
| `data/bosses/chuchus.tres` | Valores concretos de balance de ChuChus (coinciden con `docs/decisiones.md`). |
| `features/enemies/chuchus/chuchus.gd` | Movimiento, máquina de estados (`IDLE`, `CHASE`, `MELEE`, `THROW`, `DEAD`), cuerpo a cuerpo y señales a `Events`. |
| `features/enemies/chuchus/chuchus_thrower.gd` | Componente hijo `ChuchusThrower`: gestiona cooldown, animación `throw`, suelta del proyectil y señal `throw_finished`. |
| `features/enemies/chuchus/chuchus.tscn` | Escena `CharacterBody3D` (capa `enemies`, máscara `world + player`) con `CollisionShape3D` (2,4 m), `Visual` (`chuchus.glb` + `AnimationPlayer`), `HealthComponent`, `ChuchusThrower` y `ThrowOrigin`. |
| `features/enemies/chuchus/thrown_object.gd` | Proyectil `Area3D`: física parabólica, colisión, daño directo y daño en área de la molotov. |
| `features/enemies/chuchus/thrown_visuals.gd` | Placeholders visuales de molotov, caja, lata y explosión expansiva (fácil de reemplazar por modelos `.glb`). |
| `features/enemies/chuchus/thrown_object.tscn` | Escena del objeto lanzado (capa `enemy_projectiles`, máscara `world + player`) con `CollisionShape3D` y `Visual`. |
| `features/enemies/chuchus/test/chuchus_test.gd` (+ `.tscn`) | Escena de prueba jugable con jugador real, HUD real, coberturas y tecla `K` de depuración (200 de daño). |
| `features/enemies/chuchus/tools/build_chuchus_scenes.gd` | `EditorScript` que genera `thrown_object.tscn`, `chuchus.tscn` y llama al builder de prueba sin editar `.tscn` a mano. |
| `features/enemies/chuchus/tools/chuchus_test_builder.gd` | Auxiliar `@tool` que construye y guarda `chuchus_test.tscn`. |

## Cómo funciona, paso a paso

### 1. Inicio y conexión con el HUD
1. En `_ready()` de `chuchus.gd`, ChuChus se agrega a los grupos `"enemies"` y `"chuchus"`, conecta `health_changed` y `died` de `HealthComponent`, conecta `throw_finished` de `ChuchusThrower`, aplica `stats.max_health` (`1000`), reinicia `HealthComponent` y configura `_thrower.setup(stats, _anim, _throw_origin)`.
2. Llama `_announce_boss.call_deferred()` para emitir `Events.boss_phase_changed("General ChuChus", 1)` y `Events.boss_health_changed("General ChuChus", 1000, 1000)` cuando el HUD ya está listo en la escena.

### 2. Persecución y ataque cuerpo a cuerpo
1. Cada frame físico (`_physics_process`), aplica gravedad, reduce `_melee_timer`, llama `_thrower.tick_cooldown(delta)`, busca al jugador en el grupo `"player"` y ejecuta el estado actual con `match _state`.
2. En `IDLE`, espera quieto hasta que el jugador esté a `<= stats.detection_range` (`60 m`) y pasa a `CHASE`.
3. En `CHASE`, corre hacia el jugador a `stats.move_speed` (`4,5 m/s`). Si la distancia es `<= stats.melee_range` (`2 m`), pasa a `MELEE`.
4. En `MELEE`, se detiene, reproduce `"melee"` y aplica `stats.melee_damage` (`30`) al `HealthComponent` del jugador cada `stats.melee_cooldown` (`1,2 s`).

### 3. Lanzamiento en arco parabólico y molotov en área
1. En `CHASE`, si `_thrower.can_throw(distance)` es `true` (`distance <= 20 m` y cooldown agotado), `chuchus.gd` cambia a `State.THROW`, detiene al jefe y llama `_thrower.start()`.
2. `ChuchusThrower.start()` reinicia `_cooldown` a `3,0 s` y reproduce `"throw"` a `3.0x` (`THROW_ANIM_SPEED`), calculando `_duration` real (`4,87 / 3,0 ≈ 1,62 s`).
3. En `_process_throw()`, ChuChus permanece **quieto** y llama `_thrower.process_throw(player, delta)`. Al llegar al 50% de la animación (`THROW_RELEASE_RATIO = 0.5`), llama `ThrownObject.spawn_random(...)`, que instancia `thrown_object.tscn` en `ThrowOrigin`, elige al azar `MOLOTOV`, `CRATE` o `CAN` y llama `launch()`.
4. `launch()` configura el daño (`35`, `20` o `10`), el radio de área (`3,5 m` solo para molotov, `0` para caja/lata), aplica la forma/color con `ThrownVisuals.apply_mesh()` y calcula la velocidad parabólica exacta en `_compute_arc_velocity()` usando `throw_speed`, `min_flight_time`, `max_flight_time` y `throw_gravity`.
5. En `_physics_process()` de `thrown_object.gd`, la gravedad curva el vuelo hasta que `body_entered` detecta `world` o `player`:
   - Si es **caja** o **lata** (`area_radius == 0`), aplica daño directo al cuerpo impactado y se borra con `queue_free()`.
   - Si es **molotov** (`area_radius > 0`), llama `_explode_area()`: desactiva colisión, comprueba si el jugador está dentro de `area_radius` (`3,5 m`), le aplica `35` de daño una sola vez, muestra la esfera expansiva con `ThrownVisuals.play_blast()` y al terminar el `Tween` llama `queue_free()`.
6. Cuando termina la animación de lanzamiento, `ChuchusThrower` emite `throw_finished` (señal hacia arriba) y `chuchus.gd` vuelve a `State.CHASE` en `_on_throw_finished()`.

### 4. Recibir daño y muerte
1. Cuando el jugador dispara o golpea a ChuChus, `HealthComponent.take_damage()` reduce la vida y emite `health_changed`, lo que ejecuta `_on_health_changed()` en `chuchus.gd`.
2. `_on_health_changed()` emite `Events.boss_health_changed` (actualizando la barra del HUD) y reproduce `"hit"` si no está muerto ni en `State.THROW`.
3. Al llegar la vida a `0`, `_on_died()` desactiva colisiones y física, emite `Events.enemy_died(self)` **antes** de borrarse, reproduce `"die"` hasta que termina y ejecuta `queue_free()`.

## Dónde viven los valores
- **`data/bosses/chuchus.tres`** (editable en el Inspector):
  - Vida y movimiento: `max_health = 1000`, `move_speed = 4.5`, `detection_range = 60.0`.
  - Cuerpo a cuerpo: `melee_damage = 30`, `melee_range = 2.0`, `melee_cooldown = 1.2`.
  - Lanzamiento: `throw_range = 20.0`, `throw_cooldown = 3.0`, `throw_speed = 18.0`, `min_flight_time = 0.4`, `max_flight_time = 1.25`, `throw_gravity = 9.8`, `molotov_damage = 35`, `molotov_radius = 3.5`, `crate_damage = 20`, `can_damage = 10`.
- **Constantes técnicas en `chuchus_thrower.gd`:** `THROW_ANIM_SPEED` (`3.0`), `THROW_RELEASE_RATIO` (`0.5`), `THROW_FALLBACK_TIME` (`1.6`), `TARGET_AIM_HEIGHT` (`0.9`).
- **Constantes técnicas en `thrown_object.gd`:** `ALL_KINDS`, `MAX_LIFETIME` (`5.0`), `SPIN_SPEED` (`6.0`), `BLAST_DURATION` (`0.35`).

## Cómo cambiar X
1. **Cambiar vida, velocidad o cuerpo a cuerpo de ChuChus:** `data/bosses/chuchus.tres` → `max_health`, `move_speed`, `melee_damage`, `melee_range`, `melee_cooldown`.
2. **Cambiar frecuencia, alcance o tiempos de vuelo de los lanzamientos:** `data/bosses/chuchus.tres` → `throw_cooldown`, `throw_range`, `throw_speed`, `min_flight_time`, `max_flight_time`, `throw_gravity`.
3. **Cambiar el daño o el radio de explosión de la molotov:** `data/bosses/chuchus.tres` → `molotov_damage`, `molotov_radius`.
4. **Cambiar el daño de la caja o la lata:** `data/bosses/chuchus.tres` → `crate_damage`, `can_damage`.
5. **Cambiar el color o forma placeholder de molotov, caja, lata o explosión:** `features/enemies/chuchus/thrown_visuals.gd` → `apply_mesh()` y `play_blast()`.
6. **Ajustar la velocidad de la animación de lanzamiento o cuándo suelta el objeto:** `features/enemies/chuchus/chuchus_thrower.gd` → `THROW_ANIM_SPEED` y `THROW_RELEASE_RATIO`.
7. **Cambiar desde qué punto del cuerpo sale el objeto:** `features/enemies/chuchus/chuchus.tscn` → posición del nodo `ThrowOrigin`.

## Qué pasa si se borra o rompe cada pieza
- **Si se borra `HealthComponent` o `ChuchusThrower` de `chuchus.tscn`:** falla `@onready` al iniciar la escena y ChuChus no recibe daño o no puede lanzar objetos.
- **Si no se conecta `_thrower.throw_finished` en `chuchus.gd`:** al terminar su primer lanzamiento, ChuChus se queda atrapado para siempre en `State.THROW` sin volver a perseguir.
- **Si `collision_layer` de `Chuchus` no incluye capa 3 (`4`):** el fusil y el cuerpo a cuerpo (`HIT_MASK = 0b101`) atraviesan a ChuChus sin dañarlo.
- **Si `collision_mask` de `ThrownObject` no incluye `world` + `player` (`3`):** los objetos atraviesan coberturas/suelo o no golpean al jugador.
- **Si se borra `Events.boss_health_changed.emit(...)`:** la barra superior del jefe en el HUD nunca aparece ni se actualiza.
- **Si se quita `Events.enemy_died.emit(self)` de `_on_died()`:** el jefe desaparece, pero ni `DropSpawner` ni el Nivel 2 se enteran de su muerte.
- **Si se borra `_impacted = true` en `_on_body_entered()` de `thrown_object.gd`:** la molotov podría disparar `_explode_area()` varias veces mientras muestra la explosión y aplicar daño duplicado.
