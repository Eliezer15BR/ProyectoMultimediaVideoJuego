# ChuChus (Fases 2 y 3): explicación

## Qué hace la feature
Completa la pelea contra el jefe final **General ChuChus** añadiendo las **Fases 2 y 3** mediante composición (`ChuchusPhases`). Cuando ChuChus vacía su barra de la Fase 1 (`phase1_health = 1000`, umbral `phase2_health_threshold = 0`), entra en **Fase 2**: activa `HealthComponent.invulnerable = true` con un escudo visual celeste, invoca hasta **4 refuerzos** (guardias `armed.tscn` con `guard.tres` y monos `monkey.tscn`, alternados, por el tope de `SpawnLimit`) en los marcadores `N2_R01..N2_R08`, se retira corriendo a su reserva de planta más cercana (`N2_PLANTA_1` o `N2_PLANTA_2`) y desde ahí sigue lanzando objetos con el doble de alcance (`40 m`). Cuando caen los refuerzos (hasta 4), entra en **Fase 3**: pierde la invulnerabilidad y el escudo, activa un aura rojiza, recupera `3000` de vida (`max_health`), ruge quieto (`phase_change`) y vuelve al combate con **`+20%` de velocidad (`5,4 m/s`) y `+20%` de daño cuerpo a cuerpo (`36`)** hasta ser derrotado.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/enemies/chuchus/chuchus_phases.gd` | Componente hijo `ChuchusPhases`: controla la fase (`1`, `2`, `3`), anuncios al HUD, invulnerabilidad, retirada y espera lanzando en Fase 2 (`process_retreat`, `process_phase2_hold`), conteo de refuerzos con `Events.enemy_died`, rugido de Fase 3 y multiplicadores. |
| `features/enemies/chuchus/chuchus_reinforcements.gd` | Auxiliar puro: busca la reserva `"cajas_planta"` más cercana e instancia hasta 4 refuerzos (guardia y mono alternados, respetando `SpawnLimit`) en `N2_R01..N2_R08` duplicando sus stats en memoria para el radar de la arena. |
| `features/enemies/chuchus/chuchus.tscn` (nodos `ShieldAura` y `RageAura`) | Escudo celeste de Fase 2 y aura rojiza de Fase 3, ocultos al empezar. `chuchus_phases.gd` los muestra con `_show_aura()`. |
| `features/enemies/chuchus/chuchus_motion.gd` | Utilidades simples de desplazamiento plano, rotación y reproducción de animaciones protegidas para `chuchus.gd`. |
| `features/enemies/chuchus/chuchus.gd` | FSM principal (`150` líneas) con `RETREAT`, `PHASE2_HOLD` y `PHASE_ROAR` delegados a `ChuchusPhases`; aplica los multiplicadores de velocidad y daño melee según la fase. |
| `features/enemies/chuchus/chuchus_thrower.gd` | `can_throw()` acepta `range_multiplier` para duplicar el alcance solo en Fase 2 (`40 m`) y mantener `20 m` en Fases 1 y 3. |
| `features/enemies/chuchus/chuchus_stats.gd` + `data/bosses/chuchus.tres` | Grupo `"Fases 2 y 3"` con umbral `0` (entra al vaciar la barra), multiplicador de alcance Fase 2 (`2.0`), radares de monos (`80 m`), guardias (`45 m`), margen de pérdida (`10 m`) y multiplicadores Fase 3 (`1.2`). |
| `features/enemies/chuchus/chuchus.tscn` | Incluye el nodo hijo `ChuchusPhases`. |
| `features/enemies/chuchus/test/chuchus_test.{gd,tscn}` | Escena de prueba con `N2_PLANTA_1/2`, `N2_R01..N2_R08`, `DropSpawner`, tecla `K` (200 de daño a ChuChus) y tecla `L` (eliminar 1 refuerzo vivo). |

## Cómo funciona, paso a paso

### 1. Inicio y Fase 1 → Fase 2 (al vaciar la barra)
1. En `_ready()` de `chuchus.gd`, se conectan `phase_transition`, `retreat_arrived`, `phase2_throw_requested` y `roar_finished` de `ChuchusPhases` y se llama `_phases.setup(self, stats, _health, _anim)`.
2. `ChuchusPhases.setup()` conecta `_health.health_changed` y `Events.enemy_died`.
3. Cada vez que ChuChus recibe daño, `_on_health_changed()` emite `Events.boss_health_changed`. Si `phase == 1` y `current <= stats.phase2_health_threshold` (`0`), llama `_enter_phase2()`.
4. `_enter_phase2()` hace 5 cosas:
   - Pone `phase = 2` y `_health.invulnerable = true` (los disparos y golpes del jugador ya no le quitan vida).
   - Muestra el escudo celeste con `_show_aura(2)` (hace visible el nodo `ShieldAura`).
   - Emite `Events.boss_phase_changed("General ChuChus", 2)` (el HUD cambia a `FASE 2`).
   - Programa `_spawn_reinforcements.call_deferred()` (al final del frame para evitar errores de física al añadir 8 cuerpos durante una señal de daño).
   - Guarda en `_retreat_target` el marcador `"cajas_planta"` más cercano con `ChuchusReinforcements.find_reserve_position()` y emite `phase_transition(2)`.

### 2. Retirada a reservas, lanzamientos y refuerzos
1. Al recibir `phase_transition(2)`, `chuchus.gd` cambia a `State.RETREAT` y delega a `_phases.process_retreat()`. ChuChus corre hacia la reserva sin atacar; al llegar a `<= 2 m` (`RETREAT_ARRIVE_DIST`), `ChuchusPhases` emite `retreat_arrived` y `chuchus.gd` pasa a `State.PHASE2_HOLD`.
2. En `State.PHASE2_HOLD`, `_phases.process_phase2_hold(player, _thrower)` mantiene quieto a ChuChus mirando al jugador. Si está a `<= throw_range * phase2_throw_range_multiplier` (`20 × 2 = 40 m`), emite `phase2_throw_requested(player)` y `chuchus.gd` lanza con `ChuchusThrower`; al emitirse `throw_finished`, `_on_throw_finished()` ve que `_phases.phase == 2` y vuelve a `State.PHASE2_HOLD` (nunca persigue).
3. Mientras tanto, `ChuchusReinforcements.spawn_all()` recorre los `Marker3D` de la escena actual: en cada `"guardia"` instancia `armed.tscn` con `guard.tres` y en cada `"mono"` instancia `monkey.tscn` con `monkey.tres`.
4. Antes de `add_child()`, `_make_arena_stats()` **duplica en memoria** el `.tres` de cada refuerzo (sin tocar los archivos de Leonel) para ajustar su radar: `80 m` en monos (`projectile_speed == 0`) y `45 m` de detección/disparo en guardias (`projectile_speed > 0`). Además les asigna `enemy.position = pos` antes de `add_child()` para que `EnemyBase._ready()` guarde bien su punto inicial y los añade al grupo `"chuchus_reinforcement"`.

### 3. Fase 2 → Fase 3 (al morir los refuerzos (hasta 4))
1. Cada vez que muere un enemigo, `Events.enemy_died` llega a `_on_enemy_died()` en `chuchus_phases.gd`. Si `phase == 2` y el enemigo pertenece al grupo `"chuchus_reinforcement"`, resta `1` a `_alive_reinforcements`.
2. Al llegar a `0`, llama `_enter_phase3()`:
   - Pone `phase = 3` y `_health.invulnerable = false`.
   - Reemplaza el escudo celeste por el aura rojiza (`set_phase_aura(_boss, 3)`).
   - Emite `Events.boss_phase_changed("General ChuChus", 3)` (el HUD cambia a `FASE 3`).
   - Reproduce `"phase_change"` a `2.5x` (`ROAR_ANIM_SPEED ≈ 2,16 s`) y emite `phase_transition(3, Vector3.ZERO)`.
3. `chuchus.gd` entra en `State.PHASE_ROAR` (quieto mientras ruge). Al terminar el temporizador, `ChuchusPhases` emite `roar_finished` y `chuchus.gd` vuelve a `State.CHASE`.
4. En Fase 3: `get_speed_multiplier()` devuelve `1.2` (`4,5 → 5,4 m/s`), `get_damage_multiplier()` devuelve `1.2` (`30 → 36` en cuerpo a cuerpo), `get_throw_range_multiplier()` vuelve a `1.0` (`20 m`) y los objetos lanzados mantienen su daño base (`35` / `20` / `10`).

## Dónde viven los valores
- **`data/bosses/chuchus.tres`** (grupo `"Fases 2 y 3"`, editable en el Inspector):
  - `phase1_health = 1000` (vida de la Fase 1)
  - `phase2_health_threshold = 0`
  - `phase2_throw_range_multiplier = 2.0` (`40 m` en Fase 2)
  - `reinforcement_detection_range = 80.0` (monos)
  - `guard_radar_range = 45.0` (guardias)
  - `reinforcement_lose_target_margin = 10.0` (margen extra antes de perder al jugador)
  - `phase3_speed_multiplier = 1.2` (`5,4 m/s`)
  - `phase3_damage_multiplier = 1.2` (`36` melee)
- **Constantes técnicas:** `ROAR_ANIM_SPEED = 2.5`, `RETREAT_ARRIVE_DIST = 2.0` y `REINFORCEMENT_GROUP` en `chuchus_phases.gd`; dimensiones/colores de las auras en los nodos `ShieldAura` y `RageAura` de `chuchus.tscn`.

## Cómo cambiar X
1. **Cambiar a qué vida entra la Fase 2:** `data/bosses/chuchus.tres` → `phase2_health_threshold`.
2. **Cambiar el alcance de lanzamiento con escudo en Fase 2:** `data/bosses/chuchus.tres` → `phase2_throw_range_multiplier`.
3. **Cambiar el radar de los monos o de los guardias refuerzo:** `data/bosses/chuchus.tres` → `reinforcement_detection_range` y `guard_radar_range`.
4. **Cambiar el bono de velocidad o daño cuerpo a cuerpo de Fase 3:** `data/bosses/chuchus.tres` → `phase3_speed_multiplier` y `phase3_damage_multiplier`.
5. **Cambiar el color o tamaño del escudo de Fase 2 o aura de Fase 3:** `features/enemies/chuchus/chuchus.tscn` → nodos `ShieldAura` y `RageAura`, en el editor.
6. **Cambiar la duración/velocidad del rugido de Fase 3:** `features/enemies/chuchus/chuchus_phases.gd` → `ROAR_ANIM_SPEED`.
7. **Cambiar dónde aparecen los refuerzos o dónde están las reservas:** marcadores `N2_R01..N2_R08` (`metadata/tipo` `"guardia"` / `"mono"`) y `N2_PLANTA_1/2` (`metadata/tipo` `"cajas_planta"`) en la escena del nivel o de prueba.

## Qué pasa si se borra o rompe cada pieza
- **Si no se duplica `base_stats` (`base_stats.duplicate()`) en `_make_arena_stats()`:** se modificarían en memoria `guard.tres` y `monkey.tres` compartidos, alterando el radar de esos enemigos en otras escenas.
- **Si se pone `enemy.position = pos` DESPUÉS de `scene.add_child(enemy)`:** `EnemyBase._ready()` guardaría `_spawn_position = (0, 0, 0)` y los refuerzos patrullarían al centro en vez de su marcador `N2_Rxx`.
- **Si se borra `_health.invulnerable = false` en `_enter_phase3()`:** ChuChus vuelve a perseguirte en Fase 3, pero sigue siendo inmortal y nunca se puede ganar el juego.
- **Si se borra `enemy.add_to_group(group_name)` en `_spawn_one()`:** `_on_enemy_died()` nunca reconoce la muerte de los refuerzos, `_alive_reinforcements` no baja a `0` y la Fase 3 nunca empieza.
- **Si en `_on_throw_finished()` siempre volviera a `State.CHASE`:** en Fase 2, tras lanzar el primer objeto desde las reservas, ChuChus abandonaría las reservas y volvería a perseguirte siendo invulnerable.
- **Si no existiera la comprobación `if _alive_reinforcements == 0 and phase == 2: _enter_phase3()`:** en una escena sin marcadores `N2_R*`, ChuChus quedaría invulnerable para siempre.
