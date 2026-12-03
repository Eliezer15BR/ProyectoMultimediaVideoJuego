# Examen: la Docmasita se conserva al pasar al Nivel 2

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿Por qué se perdía la Docmasita al pasar al Nivel 2? ¿Por qué guardarla en `Game` lo soluciona?
2. ¿En qué archivo y función se escribe `Game.has_docmasita = true`? ¿Y dónde se vuelve `false`? (nombra los tres sitios)
3. En el Nivel 2, ¿cómo se entera el HUD de que tienes la Docmasita si nadie la recogió en ese nivel?
4. ¿Qué pasaría si en `_ready()` de `docmasita_power.gd` se emite la señal directo, sin `call_deferred()`?
5. ¿Qué ocurre si borras `Game.has_docmasita = false` dentro de `_activate()`?

## Práctica (en el editor, sin IA)
1. Haz que la Docmasita **no** pase de nivel (comportamiento antiguo). Compruébalo: recógela, pulsa F12 y mira que el HUD del Nivel 2 no la muestra. Luego deshaz el cambio.
2. Haz que al **reiniciar el nivel** (desde Pausa o Game Over) se pierda la Docmasita. Compruébalo: recógela en el Nivel 1, reinicia el nivel y mira que el HUD ya no la muestra (aunque puedes volver a recogerla del mapa).
