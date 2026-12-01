# Examen: Pantallas y flujo (`edwin/screens-flow`)

Responde con tus propias palabras (sin mirar el código al inicio) y luego comprueba tus respuestas en `respuestas.md`.

## Parte 1 — Arquitectura y flujo
1. ¿Por qué `FlowOverlay` se instancia dentro de `core/game.gd` en lugar de añadirlo como un tercer autoload en `project.godot`?
2. ¿Cómo sabe `FlowOverlay` que pulsar `Esc` (`pause`) debe abrir el menú de pausa en Nivel 1 o Nivel 2, pero **no** en el Menú Principal ni en la pantalla de carga?
3. Si en `nivel1.gd` el trigger final `N1_T_FIN` llama a `Game.change_level("nivel2")`, ¿por qué aparece la pantalla de carga del Nivel 2 sin haber modificado `nivel1.gd`?

## Parte 2 — Pausa, señales y mouse
4. ¿Por qué `FlowOverlay` usa `process_mode = Node.PROCESS_MODE_ALWAYS` y los tweens de los overlays usan `Tween.TWEEN_PAUSE_PROCESS`?
5. ¿Qué dos señales de `Events` escucha `FlowOverlay` y qué pantalla abre cada una? ¿Qué condición extra revisa al recibir `level_completed`?
6. ¿Qué diferencia hay entre `Game.restart_level()` y `Game.restart_game()` en el Game Over, y qué hace `_prepare_scene_switch()` antes de recargar o cambiar la escena?

## Parte 3 — Modificaciones rápidas de defensa oral
7. El tribunal te pide cambiar la duración de la pantalla de carga de 5 segundos a 3 segundos sin tocar código. ¿Qué archivo `.tres` y propiedad cambias?
8. Te piden agregar un botón nuevo en el menú de pausa o cambiar el texto de un consejo en la pantalla de carga del Nivel 2. ¿A qué archivos y lugares exactos vas?
9. Si el jugador presiona `Esc` mientras tiene abierta la ventana de `Configuraciones` dentro de la Pausa, ¿qué ocurre y qué función lo controla?
10. Te piden cambiar el texto "La operación ha fallado. Elige cómo continuar." del Game Over. ¿Dónde lo cambias? ¿Hace falta tocar código?
