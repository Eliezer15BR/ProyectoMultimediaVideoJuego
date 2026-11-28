# Respuestas: Input Map

**No abrir hasta terminar el examen.**

## 1. Dónde
- Menú: **Proyecto > Configuración del proyecto > Mapa de entradas**, acción `use_docmasita`.
- Archivo: `project.godot`, sección **`[input]`**, entrada `use_docmasita={...}`, con un `InputEventKey` y `"physical_keycode":70` (70 es la F).

## 2. Qué pasa si
Al presionar R **no pasa nada**: la acción `"reolad"` no existe, así que nunca se activa. En la consola (panel Salida / Depurador) aparece un error parecido a *"The InputMap action "reolad" doesn't exist"*. El juego no se cierra, pero la recarga no funciona.

## 3. `is_action_pressed` vs `is_action_just_pressed`
- `is_action_pressed`: es `true` **todos los frames** mientras el botón está presionado. Sirve para el **disparo automático** (mientras mantengo el clic, sigue disparando).
- `is_action_just_pressed`: es `true` **solo en el primer frame** en que se presiona. Sirve para **recargar** (una recarga por pulsación), saltar o cambiar de arma.

## Práctica 1
1. Mapa de entradas > `reload` > editar (lápiz) el evento de la R > presionar T > Aceptar.
2. `jump` > botón **+** > presionar flecha arriba > Aceptar.
3. Comprobación en `project.godot`: en `reload` ahora hay `"physical_keycode":84` (T); en `jump` hay un segundo `InputEventKey` con `"physical_keycode":4194320` (flecha arriba), además del 32 (Espacio).

## Práctica 2
1. Arriba en Mapa de entradas, escribir `toggle_flashlight` en "Agregar nueva acción" > Agregar.
2. Botón **+** de la acción > presionar L > Aceptar.
3. En `project.godot` aparece `toggle_flashlight={...}` con `"physical_keycode":76`.
4. Habría que actualizar **`docs/controles.md`** (la tabla de acciones), y avisar al equipo porque el Input Map es compartido.

Al terminar, descarta los cambios del examen como dice `docs/flujo/examen.md` (`git restore .`, volver a `eliseo/input-map` y borrar `exam/input-map`).
