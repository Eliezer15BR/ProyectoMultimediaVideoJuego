# Capas de colisión

Los nombres ya están en `project.godot`. Cada cuerpo se pone en **su capa** (layer) y detecta con una **máscara** (mask) de las capas que le interesan.

| Capa | Nombre | Qué va ahí |
|---|---|---|
| 1 | `world` | Suelo, muros invisibles, coberturas, casas, árboles |
| 2 | `player` | Jugador |
| 3 | `enemies` | Enemigos y jefes |
| 4 | `enemy_projectiles` | Balas y objetos lanzados por los enemigos (son `Area3D` o cuerpos propios) |
| 5 | `pickups` | Botiquines, balas, escudos, Docmasita |
| 6 | `triggers` | `Area3D` de los disparadores del nivel (`N1_T_START`, etc.) |

Máscaras recomendadas:
- **Jugador** (mueve): detecta `world`.
- **Enemigo** (mueve): detecta `world`, `player` y `enemies` (así los enemigos no se atraviesan entre sí).
- **Disparo del fusil** (raycast): detecta `world` y `enemies`.
- **Proyectil enemigo:** detecta `world` y `player`.
- **Objetos recogibles y disparadores:** detectan `player`.

Si necesitas una capa nueva, avisa: se cambia en un solo lugar para todos.
