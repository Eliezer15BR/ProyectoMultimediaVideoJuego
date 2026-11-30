# Enemigo armado y guardia: explicación

## Qué hace la feature
El **enemigo armado** (y el **guardia**, que usa la misma escena) se quedan en su posición inicial y disparan proyectiles (`Projectile`) al jugador cuando lo detectan a 25 m. Cada 1,2 s instancian una bala que viaja a 40 m/s y hace 10 de daño con `HealthComponent`. Si el jugador se pone detrás de una cobertura (`world`), la bala choca y desaparece. El armado aparece en el Nivel 1 y el guardia como refuerzo en la Fase 2 del Nivel 2; comparten código y escena, pero cada uno tiene su propio `.tres` para poder ajustarse por separado.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/enemies/armed/armed.gd` | Sobrescribe `_perform_attack` (dispara proyectil) y `_process_chase` (se queda fijo) de `EnemyBase`. |
| `features/enemies/armed/armed.tscn` | Escena del enemigo: `CharacterBody3D` cápsula morada 1,8 m, `HealthComponent`, `CollisionShape3D`, capas y el `.tres` asignado a `stats`. |
| `features/enemies/projectile/projectile.gd` | `Area3D` que viaja en línea recta, detecta `world` y `player`, aplica daño e invoca `queue_free()`. |
| `features/enemies/projectile/projectile.tscn` | Escena del proyectil: `Area3D` capa 4, máscara 1+2, `CollisionShape3D` (esfera pequeña), `Visual` (esfera amarilla pequeña). |
| `data/enemies/armed.tres` | Balance del armado (Nivel 1). |
| `data/enemies/guard.tres` | Balance del guardia (Nivel 2, refuerzo). Hoy iguales al armado. |
| `features/enemies/armed/test/armed_test.gd` (+ `.tscn`) | Escena de prueba: blanco + cobertura + enemigo armado. |

## Cómo funciona, paso a paso
1. **Detección:** hereda `_process_patrol` de `EnemyBase`. Al entrar el jugador a 25 m, pasa a `CHASE`.
2. **En `CHASE` (sobrescrito):** se queda quieto mirando al jugador. No se mueve. Si el jugador está a ≤ 25 m pasa a `ATTACK`.
3. **En `ATTACK`:** cada 1,2 s llama a `_perform_attack(player)`.
4. **`_perform_attack` (sobrescrito):** instancia `projectile.tscn` en el `root` de la escena, le asigna `direction`, `damage` y `speed` y lo agrega como hijo del nivel (no del enemigo, para que no se mueva con él).
5. **El proyectil (`_physics_process`):** avanza `direction * speed * delta` cada frame.
6. **Al impactar (`_on_body_entered`):** busca `HealthComponent` en el cuerpo golpeado, aplica `take_damage(10)` y llama `queue_free()`.
7. **Si hay cobertura entre el enemigo y el jugador:** la bala choca con `world` primero (la cobertura está en la capa `world`), no llega al jugador.

## Dónde viven los valores
En `data/enemies/armed.tres` y `data/enemies/guard.tres` (recurso `EnemyStats`):
- `attack_damage = 10`, `attack_range = 25.0`, `attack_cooldown = 1.2`, `projectile_speed = 40.0`
- `detection_range = 25.0`, `lose_target_range = 35.0`

## Cómo cambiar X
1. **Que la bala haga más daño:** `data/enemies/armed.tres` → `attack_damage`.
2. **Que dispare más rápido:** `data/enemies/armed.tres` → `attack_cooldown` (bajar el número).
3. **Que la bala vuele más rápido:** `data/enemies/armed.tres` → `projectile_speed`.
4. **Que el guardia sea más difícil que el armado:** modificar solo `data/enemies/guard.tres` sin tocar `armed.tres`.
5. **Cambiar el color del placeholder de la bala:** en `projectile.tscn` → nodo `Visual` → `StandardMaterial3D` → `Albedo Color`.

## Qué pasa si se borra o rompe cada pieza
- **Si falta `projectile.tscn`:** `load(PROJECTILE_SCENE)` devuelve `null`, `_projectile_scene` queda `null` y `_perform_attack` sale sin disparar (el enemigo no hace daño).
- **Si el proyectil no tiene `CollisionShape3D`:** Godot lanza error al instanciar y el `Area3D` nunca detecta impactos.
- **Si la máscara del proyectil no incluye `world`:** la bala atraviesa coberturas y paredes y solo se destruye al tocar al jugador (elimina la cobertura táctica).
- **Si se borra `queue_free()` del proyectil:** las balas se acumulan en memoria indefinidamente y el juego se ralentiza.
