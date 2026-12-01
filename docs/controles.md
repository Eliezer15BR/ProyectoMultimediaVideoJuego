# Controles y acciones del Input Map

El Input Map se crea **una sola vez, desde el editor de Godot** (Proyecto > Configuración del proyecto > Mapa de entradas). Lo hace una sola persona y sube el cambio a `main`. Las demás features solo **usan** estas acciones; nunca teclas escritas en el código.

| Acción (nombre exacto) | Teclado / mouse | Mando |
|---|---|---|
| `move_forward` | W | stick izquierdo arriba |
| `move_back` | S | stick izquierdo abajo |
| `move_left` | A | stick izquierdo izquierda |
| `move_right` | D | stick izquierdo derecha |
| `run` | Shift | stick izquierdo presionado |
| `jump` | Espacio | botón A |
| `aim` | clic derecho | gatillo izquierdo |
| `shoot` | clic izquierdo | gatillo derecho |
| `reload` | R | botón X |
| `switch_weapon` | Q | botón Y |
| `interact` | E | botón LB |
| `use_docmasita` | F | botón RB |
| `pause` | Esc | Start |
| `look_left` | (mouse) | stick derecho izquierda |
| `look_right` | (mouse) | stick derecho derecha |
| `look_up` | (mouse) | stick derecho arriba |
| `look_down` | (mouse) | stick derecho abajo |
| `skip_level` | F12 | — (atajo: en el Nivel 1 salta al Nivel 2) |

La cámara usa el movimiento del mouse (no es una acción, se lee el evento de movimiento) o el stick derecho (acciones `look_*`). El soporte de mando es opcional por ahora: primero teclado y mouse.
