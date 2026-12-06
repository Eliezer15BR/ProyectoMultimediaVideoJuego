# Examen: cinemáticas de transición

Responde sin IA y sin mirar `respuestas.md`. Puedes abrir el proyecto y el código.

## Dónde
1. ¿En qué archivo y en qué estructura está definido qué video se reproduce al pasar del Nivel 1 al Nivel 2, y a qué nivel lleva al terminar?
2. ¿Qué archivo y qué valor cambias para que la pantalla tarde el doble en ponerse negra antes de cada cinemática?
3. `CutsceneFlow` no es un autoload. ¿Dónde se crea y cómo lo usa otro script (por ejemplo `cutscene_player.gd`)?

## Qué pasa si
4. ¿Qué pasa si borras la línea `Game.cutscenes.on_level_loaded(packed)` de `level_transition.gd`?
5. ¿Qué pasa si borras el archivo `escena2.ogv` y juegas hasta el final del Nivel 1?
6. Al empezar la partida, ¿en qué orden aparecen la pantalla de carga y la cinemática 1? ¿Por qué se hace en ese orden? (Nombra la variable donde se guarda el nivel ya cargado.)

## Práctica (a mano, unos 5 minutos cada una)
7. Haz que el botón OMITIR aparezca a los 0.5 segundos (en vez de 1.5) y que diga `SALTAR [ESPACIO]`. Compruébalo jugando.
8. Haz que al pulsar "Jugar" en el menú se vaya al Nivel 1 **sin** cinemática (solo pantalla de carga), pero que la cinemática entre niveles y la final sigan funcionando.
