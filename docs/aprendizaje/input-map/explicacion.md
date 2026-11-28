# Input Map: explicación

## Qué hace la feature
Define las **acciones** del juego (`move_forward`, `jump`, `shoot`...) y qué teclas, botones del mouse y del mando activan cada una. El código nunca pregunta "¿se presionó la W?", sino "¿se presionó `move_forward`?". Así, cambiar una tecla no obliga a tocar ningún script: se cambia en un solo lugar y todo el juego lo usa.

## Mapa de archivos
| Archivo | Qué tiene |
|---|---|
| `project.godot`, sección `[input]` | Las 14 acciones con sus eventos (teclas, mouse, mando). Lo escribe el editor, no se edita a mano. |
| `docs/controles.md` | La tabla oficial de acciones y teclas. El Input Map debe coincidir con ella. |

## Cómo funciona, paso a paso
1. En el editor: **Proyecto > Configuración del proyecto > Mapa de entradas**. Cada fila es una acción; debajo están sus eventos (por ejemplo, la tecla W y el stick izquierdo arriba).
2. Al guardar, Godot escribe la acción en `project.godot` dentro de `[input]`. Por ejemplo, `move_forward` guarda un `InputEventKey` con `physical_keycode: 87` (la W) y un `InputEventJoypadMotion` con `axis: 1` y `axis_value: -1.0` (stick izquierdo arriba).
3. Al jugar, el código pregunta por el **nombre** de la acción:
   - `Input.is_action_pressed("run")`: ¿se mantiene presionada? (correr, disparar en automático)
   - `Input.is_action_just_pressed("jump")`: ¿se acaba de presionar en este frame? (saltar, recargar, cambiar arma)
   - `Input.get_vector("move_left", "move_right", "move_forward", "move_back")`: junta las 4 direcciones en un `Vector2` (para el movimiento).
4. Si una acción tiene varios eventos (tecla y mando), **cualquiera** la activa.

## Tecla física (Physical Keycode)
Las teclas se guardaron como **tecla física**: Godot recuerda la *posición* de la tecla en el teclado, no la letra. Así WASD funciona igual en un teclado español, inglés o francés.

## Dónde viven los valores
| Valor | Dónde |
|---|---|
| Teclas y botones de cada acción | Mapa de entradas (se guarda en `project.godot` `[input]`) |
| Zona muerta del stick (`deadzone`, 0,2) | Mapa de entradas, columna de la acción |

## Cómo cambiar X
1. **Cambiar la tecla de una acción** (por ejemplo, recargar con T): Mapa de entradas > `reload` > editar el evento > presionar T > Aceptar.
2. **Agregar una segunda tecla** a una acción: botón **+** a la derecha de la acción > presionar la tecla.
3. **Quitar una tecla**: ícono de papelera al lado del evento.
4. **Agregar una acción nueva**: escribir el nombre arriba, en "Agregar nueva acción", y luego añadirle eventos. Avisa al equipo y añádela a `docs/controles.md`.
5. **Cambiar un botón del mando**: igual que una tecla, pero en el diálogo eliges "Botón de mando" o "Eje de mando".
6. **Hacer que el stick reaccione con menos movimiento**: bajar el `deadzone` de la acción (por ejemplo, de 0,2 a 0,1).

## Qué pasa si se borra o rompe cada pieza
- **Se escribe mal el nombre en el código** (`"jum"` en vez de `"jump"`): Godot muestra un error en la consola ("The InputMap action doesn't exist") y esa acción nunca se activa.
- **Se borra una acción del Input Map**: lo mismo, todos los scripts que la usan dejan de responder a ella y aparecen errores.
- **Dos acciones con el mismo botón** (como pasó al principio con `aim` y `shoot`, que tenían los clics al revés): el juego no falla, pero hace otra cosa de la que debería. Se revisa comparando con `docs/controles.md`.
- **Se edita `project.godot` a mano y se rompe el formato**: el proyecto puede no abrir o perder las acciones. Por eso se edita solo desde el editor.
