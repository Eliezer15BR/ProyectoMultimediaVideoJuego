# Contratos entre features
 
Reglas que **todas las features respetan** para poder trabajar en paralelo sin leer el código de las demás. Si necesitas cambiar un contrato, avisa a todo el equipo y actualiza este archivo en el mismo PR.
 
## 1. Daño: `HealthComponent`
Cualquier cosa que reciba daño (jugador, enemigos, jefes) tiene un **nodo hijo llamado exactamente `HealthComponent`** (script `core/health_component.gd`, `class_name HealthComponent`, dueño: Eliseo).
 
**Nota:** `armor` es el chaleco (en el código se usa `armor`, en el juego y el GDD se llama "chaleco").
 
Propiedades (`@export`): `max_health: int`, `max_armor: int` (0 si no usa chaleco), `start_armor: int` (chaleco al empezar; el jugador 50), `invulnerable: bool`.
Estado: `health: int`, `armor: int`.
 
Métodos:
- `take_damage(amount: int) -> void`: si es invulnerable no hace nada. Si hay chaleco, absorbe primero el daño y el resto pasa a la vida. Si la vida llega a 0, emite `died` una sola vez.
- `heal(amount: int) -> void`: suma vida sin pasar de `max_health`. No revive a un muerto.
- `add_armor(amount: int) -> void`: suma chaleco sin pasar de `max_armor`.
- `is_dead() -> bool`
- `reset() -> void`: vuelve a los valores iniciales (`health = max_health`, `armor = start_armor`). Se llama solo en `_ready()`.
Señales: `health_changed(current: int, maximum: int)`, `armor_changed(current: int, maximum: int)`, `died`.
 
**Cómo hacer daño** (lo usan el fusil, los golpes, las balas y los objetos lanzados):
```gdscript
var health: Node = body.get_node_or_null("HealthComponent")
if health != null:
	health.take_damage(amount)
```
Nadie accede a la vida de otro de otra forma.
 
## 2. Grupos
- El jugador está en el grupo `player`. Solo hay uno.
- Todos los enemigos y jefes están en el grupo `enemies`.
- Los enemigos **generados** durante el juego (oleadas de monos, oleadas y refuerzos de ChuChus) están además en el grupo `spawned` mientras viven. Quien genere enemigos debe usar `SpawnLimit.can_spawn()` antes y `SpawnLimit.register()` después (`features/enemies/spawn_limit.gd`).
- Para encontrar al jugador: `get_tree().get_first_node_in_group("player")`.
## 3. Señales globales (`Events`, en `core/events.gd`)
Ya existen: `player_health_changed`, `player_vest_changed`, `player_ammo_changed`, `player_weapon_changed(weapon_name: String)`, `player_died`, `enemy_died(enemy: Node)`, `boss_health_changed`, `boss_phase_changed`, `level_completed`.
- El **jugador** emite `player_*` cuando cambia su estado (el HUD solo escucha).
- `player_weapon_changed` lleva `"rifle"` o `"melee"`. El jugador la emite al empezar (fusil) y cada vez que cambia de arma con Q.
- Todo enemigo y jefe emite `enemy_died(self)` al morir, **antes** de borrarse (para que otros lean `enemy.global_position`).
- Los **objetos recogibles** (Eliseo) escuchan `enemy_died` para soltar balas o escudos. Leonel y Edwin no necesitan conocer ese código.
- **En cada nivel** (Leonel y Edwin): instanciar **una vez** `res://features/pickups/drop_spawner.tscn` como hijo directo de la raíz del nivel. Los botiquines fijos son instancias de `res://features/pickups/pickup.tscn` (ya traen `data/pickups/medkit.tres`) colocadas en los `Marker3D` `N1_M01`… / `N2_M01`….
- Los jefes emiten `boss_health_changed` y `boss_phase_changed`.
- Agregar una señal nueva a `Events`: solo añadiendo líneas al final, en un PR pequeño y avisado.
## 4. Escenas de enemigos (para que los niveles los coloquen)
Cada tipo usa una de estas rutas fijas (`armado` y `guardia` comparten escena). Los niveles solo usan estas rutas:
 
| Tipo (`tipo` en el JSON) | Escena | Dueño |
|---|---|---|
| `palo` | `res://features/enemies/club/club.tscn` | Leonel |
| `armado` | `res://features/enemies/armed/armed.tscn` | Leonel |
| `guardia` | `res://features/enemies/armed/armed.tscn` (misma escena que `armado`) | Leonel |
| `mono` | `res://features/enemies/monkey/monkey.tscn` | Leonel |
| `leojobs` | `res://features/enemies/leojobs/leojobs.tscn` | Leonel |
| `chuchus` | `res://features/enemies/chuchus/chuchus.tscn` | Edwin |
 
**Valores de cada tipo:** cada escena de enemigo tiene `@export var stats: Resource` y cada tipo tiene su propio `.tres`: `palo` → `data/enemies/club.tres`, `armado` → `data/enemies/armed.tres`, `guardia` → `data/enemies/guard.tres`, `mono` → `data/enemies/monkey.tres`, `leojobs` → `data/enemies/leojobs.tres`, `chuchus` → `data/bosses/chuchus.tres`. Cuando un nivel coloca un enemigo, instancia la escena del tipo y le asigna el `.tres` de ese tipo. Así `armado` y `guardia` comparten escena y código pero se pueden ajustar por separado (hoy tienen los mismos valores).
 
La escena raíz de cada enemigo es un `CharacterBody3D` con hijos `HealthComponent`, `Visual` (el placeholder) y `CollisionShape3D`. Se coloca con `global_position` donde esté su `Marker3D`.
 
## 5. Constructor de niveles
Los niveles ya están guardados en `nivel1.tscn` y `nivel2.tscn` (se generaron desde `data/levels/niveles.json`): suelo y zonas, coberturas, un `Marker3D` por cada spawn con su ID como nombre y disparadores. Para cambiar una posición se mueve el nodo en el editor y se actualiza `niveles.json`.
- Las escenas de nivel son `features/levels/nivel1.tscn` y `nivel2.tscn` (ya referenciadas en `core/game.gd`).
- Cuando una escena de nivel ya está generada, **la escena manda** sobre el JSON.
- Para dar balas al jugador, un nivel llama `player.add_ammo(cantidad)` (llamada hacia abajo). Nunca busca nodos internos del jugador (`CameraPivot/Rifle`) ni cambia sus `stats`. El máximo del fusil se respeta siempre.
- Para que un enemigo recién creado persiga al jugador, se llama `enemigo.start_chase()`; nunca se cambia `_state` desde fuera.
## 6. Valores de balance
Siempre en archivos `.tres` por feature: `data/weapons/`, `data/enemies/`, `data/bosses/`, `data/pickups/`, `data/levels/` (`LevelStats`: oleadas de monos y balas extra por nivel). Los valores salen de `docs/decisiones.md`. Cada dueño define su propia clase de recurso dentro de su carpeta de feature.
 
## 7. Audio
- Cada sonido es un `SoundSet` (`core/audio/sound_set.gd`) guardado en `data/audio/<nombre>.tres`: lista de audios, volumen, variación de tono y bus.
- Para hacer sonar algo: `Sfx.play_3d(sonido, posición, self)` si tiene posición (enemigos, explosiones) o `Sfx.play_2d(sonido, self)` si no (jugador, interfaz). Para bucles (música, ambiente): `Sfx.play_loop(sonido, padre)`.
- No hay autoload de audio. Los sonidos de cada enemigo van en su `EnemyStats` (`hit_sound`, `death_sound`, `attack_sound`); la música, el ambiente y los pasos de cada nivel, en su `LevelStats`.

## 8. Controles y capas
- Solo acciones del Input Map de `docs/controles.md`.
- Capas y máscaras de colisión de `docs/capas_colision.md`.
## 9. Cosas de otro dueño que nadie toca
Cada carpeta de `features/` y de `data/` es del dueño indicado en `docs/reparto.md`, **salvo dos carpetas compartidas donde la división es por archivo**:
- `features/levels/`: `nivel2*` son de Edwin; `nivel1*` es de Leonel.
- `data/levels/niveles.json`: es la semilla de ambos niveles. Leonel solo edita las entradas `N1_*` y Edwin solo las `N2_*`; la estructura del archivo la define Edwin. Una vez generada una escena de nivel, la escena manda.
Si necesitas algo de un archivo de otro dueño, pídelo o abre un PR pequeño y avisa.
 