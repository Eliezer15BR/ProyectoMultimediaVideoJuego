# Leojobs: explicación

## Qué hace la feature
**Leojobs** es el minijefe del Nivel 1. Tiene 500 de vida, se mueve a 4 m/s y golpea cuerpo a cuerpo haciendo 25 de daño cada 1,2 s con un alcance de 2 m. Reutiliza toda la lógica de `EnemyBase` (patrulla, persecución, ataque, muerte); la única diferencia es que al iniciar también se agrega al grupo `"leojobs"`, para que `nivel1.gd` pueda detectar su muerte y abrir la puerta al Nivel 2. Aparece en la escena al instanciarse desde `nivel1.gd` cuando el jugador cruza `N1_T_LEOJOBS`.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/enemies/leojobs/leojobs.gd` | Script: extiende `EnemyBase` y agrega el grupo `"leojobs"` al iniciar. |
| `features/enemies/leojobs/leojobs.tscn` | Escena: `CharacterBody3D` cápsula grande negra (2,2 m), `HealthComponent`, `CollisionShape3D`, `Visual`. |
| `data/enemies/leojobs.tres` | Balance: 500 vida, 25 daño, 2 m alcance, 1,2 s cooldown, 4 m/s, cápsula 2,2 m. |
| `features/enemies/leojobs/test/leojobs_test.gd` (+ `.tscn`) | Escena de prueba. |

## Cómo funciona, paso a paso
1. **`_ready()`**: llama a `super._ready()` (que ya agrega al grupo `"enemies"` y configura `HealthComponent`) y luego agrega al grupo `"leojobs"`.
2. **Todo lo demás**: lo hereda sin cambios de `EnemyBase` (patrulla → persecución → ataque → muerte).
3. **Al morir**: `_on_died()` de `EnemyBase` emite `Events.enemy_died(self)`. Como Leojobs está en el grupo `"leojobs"`, `nivel1.gd` lo detecta con `enemy.is_in_group("leojobs")` y marca `_leojobs_defeated = true`, lo que habilita el trigger `N1_T_FIN`.

## Dónde viven los valores
En `data/enemies/leojobs.tres`:
- `max_health = 500`, `attack_damage = 25`, `attack_range = 2.0`, `attack_cooldown = 1.2`
- `patrol_speed = 4.0`, `chase_speed = 4.0` (mismo valor: Leojobs no patrulla, siempre va directo).

## Cómo cambiar X
1. **Que Leojobs tenga más vida:** `data/enemies/leojobs.tres` → `max_health`.
2. **Que golpee más fuerte:** `data/enemies/leojobs.tres` → `attack_damage`.
3. **Que sea más rápido:** `data/enemies/leojobs.tres` → `chase_speed`.
4. **Que el placeholder sea más grande:** en `leojobs.tscn` → `CollisionShape3D` → `CapsuleShape3D` → `height` y `radius`.

## Qué pasa si se borra o rompe cada pieza
- **Si se borra `add_to_group("leojobs")`:** Leojobs muere y emite `enemy_died`, pero `nivel1.gd` no lo reconoce como Leojobs (`is_in_group("leojobs")` = false), `_leojobs_defeated` nunca pasa a `true` y el jugador no puede pasar al Nivel 2.
- **Si `super._ready()` no se llama:** Leojobs no entra al grupo `"enemies"`, no configura `HealthComponent` y no conecta la señal `died`; el enemigo no funciona.
