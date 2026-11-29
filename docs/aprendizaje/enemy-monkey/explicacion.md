# Mono (enemy-monkey): explicación

## Qué hace la feature
El **mono** es el enemigo más rápido del juego: persigue al jugador a 5,5 m/s (frente a 4,5 del hombre con palo) y lo corta con un cuchillo haciendo 12 de daño cada 0,8 s a 1,4 m de alcance. Es más pequeño (1,0 m de altura). Tiene 60 de vida como los demás enemigos comunes. Su modelo real ya existe en `assets/models/monkey.glb` (hecho por Joel). Toda su lógica (patrulla, persecución, ataque, muerte) la hereda de `EnemyBase`; `monkey.gd` solo añade la opción de ocultar el placeholder cuando hay modelo real (`use_model = true` desde el Inspector).

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/enemies/monkey/monkey.gd` | Extiende `EnemyBase`; oculta el placeholder si `use_model = true`. |
| `features/enemies/monkey/monkey.tscn` | Escena: cápsula naranja de 1,0 m (placeholder), `HealthComponent`, `CollisionShape3D`. Cuando Joel entregue el modelo, se reemplaza el `Visual`. |
| `data/enemies/monkey.tres` | Balance: 60 vida, 12 daño, 0,8 s cooldown, 1,4 m alcance, 3,0 / 5,5 m/s. |
| `assets/models/monkey.glb` | Modelo 3D real (Joel). Ya disponible en el repositorio. |
| `features/enemies/monkey/test/monkey_test.gd` (+ `.tscn`) | Escena de prueba. |

## Cómo funciona, paso a paso
Idéntico al hombre con palo pero con estos valores distintos:
- **Velocidad de persecución:** 5,5 m/s (el más rápido de todos).
- **Daño por corte:** 12 (menos que el palo, pero más frecuente).
- **Cooldown:** 0,8 s (ataca más seguido).
- **Alcance:** 1,4 m (un poco menor que el palo).
- **Altura:** 1,0 m — el `CollisionShape3D` y el `Visual` son más pequeños.

Para conectar el modelo de Joel: en `monkey.tscn`, reemplaza el nodo `Visual` por una instancia de `assets/models/monkey.glb` y activa `use_model = true` en el Inspector.

## Dónde viven los valores
En `data/enemies/monkey.tres`:
- `attack_damage = 12`, `attack_cooldown = 0.8`, `attack_range = 1.4`
- `chase_speed = 5.5`, `patrol_speed = 3.0`

## Cómo cambiar X
1. **Que corra más rápido:** `data/enemies/monkey.tres` → `chase_speed`.
2. **Que haga más daño:** `data/enemies/monkey.tres` → `attack_damage`.
3. **Conectar el modelo real de Joel:** en `monkey.tscn`, reemplazar `Visual` por instancia de `monkey.glb` y poner `use_model = true`.
4. **Cambiar el tamaño del placeholder:** en `monkey.tscn`, `CollisionShape3D` → `CapsuleShape3D` → `height = 1.0`, `radius = 0.3`.

## Qué pasa si se borra o rompe cada pieza
- **Si `chase_speed` y `patrol_speed` se dejan en 0:** el mono no se mueve nunca (velocidad cero).
- **Si `attack_cooldown = 0.0`:** ataca en cada frame de física, bajando vida decenas de veces por segundo.
- **Si falta `HealthComponent` en `monkey.tscn`:** el mono no recibe daño (el jugador no puede eliminarlo).
