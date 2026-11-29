# Base de enemigo y hombre con palo: explicación

## Qué hace la feature
Implementa la base común para los enemigos (`EnemyBase`) usando una máquina de estados simple (`PATROL`, `CHASE`, `ATTACK`, `DEAD`) y el primer enemigo: el **hombre con palo** (`club`). Mientras no ve al jugador, patrulla en un radio de 5 m; si el jugador entra a 20 m, lo persigue a 4,5 m/s y al llegar a 1,6 m lo golpea cada 1 s quitándole 15 de vida. Si el jugador se aleja más de 30 m, vuelve a patrullar; al llegar su vida a 0 emite `Events.enemy_died(self)` y desaparece.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/enemies/enemy_stats.gd` | Recurso `EnemyStats` con los valores de balance editables en el Inspector. |
| `features/enemies/enemy_base.gd` | Lógica común: gravedad, máquina de estados (`enum` + `match`), detección, ataque por defecto y muerte. |
| `features/enemies/club/club.gd` | Script del hombre con palo (extiende `EnemyBase`). |
| `features/enemies/club/club.tscn` | Escena del enemigo: `CharacterBody3D`, `CollisionShape3D`, `Visual` (cápsula roja 1,8 m) y `HealthComponent`. |
| `data/enemies/club.tres` | Valores de balance del hombre con palo según `docs/decisiones.md`. |
| `features/enemies/club/test/club_test.gd` (+ `.tscn`) | Escena de prueba con blanco en el grupo `player` para verificar daño, persecución y muerte. |

## Cómo funciona, paso a paso
1. **Al iniciar (`_ready` en `enemy_base.gd`):** el enemigo se agrega al grupo `enemies`, guarda su posición inicial (`_spawn_position`), elige su primer punto de patrulla, pasa `stats.max_health` a `HealthComponent` (y llama `reset()`), y conecta la señal `died` a `_on_died()`.
2. **Cada frame de física (`_physics_process`):** aplica gravedad, descuenta `_attack_timer`, busca al jugador con `get_tree().get_first_node_in_group("player")` y ejecuta un estado según `match _state`:
   - **`PATROL`:** camina hacia `_patrol_target` a `patrol_speed` (2,0 m/s). Si el jugador está a `<= detection_range` (20 m), pasa a `CHASE`.
   - **`CHASE`:** camina hacia el jugador a `chase_speed` (4,5 m/s). Si se aleja más de `lose_target_range` (30 m), vuelve a `PATROL`. Si llega a `<= attack_range` (1,6 m), frena y pasa a `ATTACK`.
   - **`ATTACK`:** se queda quieto mirando al jugador. Cuando `_attack_timer <= 0`, llama a `_perform_attack(player)` y reinicia el timer con `attack_cooldown` (1,0 s). Si el jugador sale del alcance, vuelve a `CHASE`.
3. **Al golpear (`_perform_attack`):** busca `target.get_node_or_null("HealthComponent")` y llama `take_damage(stats.attack_damage)` (15 de daño).
4. **Al morir (`_on_died`):** cambia a `State.DEAD`, emite `Events.enemy_died.emit(self)` **antes** de borrarse (para que otros sistemas lean su `global_position`) y llama `queue_free()`.

## Dónde viven los valores
Todos los números de balance viven en `data/enemies/club.tres` (recurso `EnemyStats`):
- **Vida:** `max_health = 60`
- **Movimiento:** `patrol_speed = 2.0`, `chase_speed = 4.5`, `patrol_radius = 5.0`
- **Detección:** `detection_range = 20.0`, `lose_target_range = 30.0`
- **Combate:** `attack_damage = 15`, `attack_range = 1.6`, `attack_cooldown = 1.0`, `projectile_speed = 0.0`

## Cómo cambiar X
1. **Que el hombre con palo tenga más vida:** `data/enemies/club.tres` → `max_health`.
2. **Que corra más rápido al perseguir:** `data/enemies/club.tres` → `chase_speed`.
3. **Que pegue más fuerte o más rápido:** `data/enemies/club.tres` → `attack_damage` o `attack_cooldown`.
4. **Que detecte al jugador desde más lejos:** `data/enemies/club.tres` → `detection_range` (asegúrate de que `lose_target_range` sea mayor).
5. **Que patrulle en un área más grande:** `data/enemies/club.tres` → `patrol_radius`.
6. **Cambiar el aspecto del placeholder:** en `features/enemies/club/club.tscn` → nodo `Visual` (sin tocar `enemy_base.gd`).

## Qué pasa si se borra o rompe cada pieza
- **Si falta `stats` en el Inspector de `club.tscn`:** `_physics_process` sale al inicio (`if _state == State.DEAD or stats == null: return`), el enemigo se queda quieto y no hace nada.
- **Si se borra `Events.enemy_died.emit(self)` de `_on_died()`:** el enemigo desaparece al morir, pero los drops (Feature 14) nunca sabrán que murió ni dónde soltar balas o escudos.
- **Si se llama `queue_free()` antes de `Events.enemy_died.emit(self)`:** el nodo se marca para borrar y quien escuche la señal puede fallar al leer su posición.
- **Si el jugador no está en el grupo `player`:** `get_first_node_in_group("player")` devuelve `null` y el enemigo se queda en `PATROL` para siempre.
