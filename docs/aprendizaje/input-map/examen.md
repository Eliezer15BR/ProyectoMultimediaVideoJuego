# Examen: Input Map

**Sin IA.** Lee `docs/flujo/examen.md` antes de empezar. Responde por escrito fuera del repositorio y haz las prácticas en la rama temporal `exam/input-map`. No abras `respuestas.md` hasta terminar.

## Preguntas

**1. (Dónde)** ¿En qué menú del editor y en qué archivo del proyecto queda guardado que la acción `use_docmasita` se activa con la tecla F? ¿En qué sección del archivo?

**2. (Qué pasa si)** En un script alguien escribe `Input.is_action_just_pressed("reolad")` (mal escrito) en lugar de `"reload"`. ¿Qué pasa al jugar y presionar R? ¿Dónde lo notas?

**3. (Qué pasa si)** ¿Qué diferencia hay entre `Input.is_action_pressed("shoot")` y `Input.is_action_just_pressed("shoot")`? ¿Cuál usarías para el disparo automático del fusil y cuál para recargar?

## Prácticas (a mano, unos 5 minutos cada una)

**Práctica 1.** El equipo decide que recargar ahora es con **T** en vez de R, y que saltar también se pueda con **la flecha arriba** (además de Espacio). Haz los dos cambios y comprueba en `project.godot` que aparecen.

**Práctica 2.** Crea una acción nueva llamada `toggle_flashlight` con la tecla **L**. Luego responde: ¿qué otro archivo de `docs/` habría que actualizar si esta acción fuera de verdad parte del juego?
