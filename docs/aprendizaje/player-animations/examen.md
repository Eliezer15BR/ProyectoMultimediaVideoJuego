# Examen: animaciones del jugador

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿Qué diferencia hay entre `AnimationPlayer` y `AnimationLibrary`?
2. Si borras el nodo `Animator`, ¿el jugador se sigue moviendo? ¿Por qué?
3. Vas a 3 m/s y pulsas Shift. ¿Qué animación sale y qué números lo deciden?
4. Estás disparando y pulsas R. ¿Qué animación se ve? ¿Y si te golpean mientras recargas?
5. ¿Por qué el fusil emite `fired` en vez de llamar al animador directamente?
6. Recoges un botiquín y la vida sube de 60 a 100. ¿Sale `hit`? ¿Por qué?
7. ¿Por qué se quitó el avance de la cadera en las animaciones de caminar y correr?
8. ¿Para qué sirve el segundo número en `play("walk", 0.15)`?
9. ¿Por qué el salto se repetía y cómo se arregló? ¿Por qué se usa `assigned_animation` y no `current_animation`?

## Práctica (en el editor, sin IA)
1. Haz que corra la animación desde 3,5 m/s en vez de 4,5. ¿Qué cambiaste?
2. Pon `BLEND_TIME` en 0 y mira cómo cambian las animaciones. Vuelve a 0,15.
3. Sin borrar nada, haz que el disparo no tenga animación (pista: la señal).
