# Examen: Audio (`eliseo/audio-hooks`)

Responde con tus palabras y luego compara con `respuestas.md`.

## Parte 1: conceptos
1. ¿Qué guarda un `SoundSet` y por qué tiene una lista de audios en vez de uno solo?
2. ¿Qué diferencia hay entre `Sfx.play_3d`, `Sfx.play_2d` y `Sfx.play_loop`? Da un ejemplo de uso de cada uno en el juego.
3. ¿Por qué no hace falta un autoload para el audio? ¿Qué regla de `AGENTS.md` se respeta así?

## Parte 2: cómo funciona
4. ¿Cómo sabe `PlayerSounds` cuándo hacer sonar un paso? ¿Por qué al correr suenan más seguido?
5. ¿Cómo detecta `PlayerSounds` que el jugador acaba de saltar, sin tocar `player.gd`?
6. ¿Por qué la música del nivel se calla al pausar, pero el clic de los botones de la Pausa sí suena?
7. ¿Cómo cambia la música del Nivel 2 cuando ChuChus entra en la Fase 3?

## Parte 3: modificaciones de defensa oral
8. Te piden que el disparo del fusil suene más bajo, sin tocar código. ¿Qué archivo y qué propiedad cambias?
9. Te piden que el mono haga otro sonido al atacar. ¿Dónde lo cambias?
10. Te piden que los pasos suenen cada 1 m en vez de 1,8 m. ¿Qué archivo y qué constante?
11. Te piden que el Nivel 1 no tenga viento. ¿Qué cambias?
