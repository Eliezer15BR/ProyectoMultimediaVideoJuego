# Examen: HUD conectado al juego

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿Por qué el HUD no mostraba los valores iniciales del jugador? ¿Qué tiene que ver el orden de los nodos en `nivel1.tscn`?
2. ¿Qué hace `call_deferred` y en qué dos archivos se usa en esta feature?
3. Pulsas R con 5 balas en el cargador. ¿Qué funciones y señales se ejecutan hasta que aparece la barra de recarga?
4. ¿Para qué guarda el HUD la variable `_ammo`? ¿Qué se vería mal si no existiera?
5. ¿Qué ocurre si borras la línea `Events.player_weapon_changed.connect(_on_weapon_changed)` en `hud.gd`?
6. ¿Por qué el HUD escucha `Events` en lugar de conectarse directamente al nodo `Player`?

## Práctica (en el editor, sin IA)
1. Haz que el panel diga `CUCHILLO DE COMBATE` cuando tengas el cuchillo. Juega el Nivel 1 y pulsa Q para comprobarlo.
2. Haz que la recarga dure 4 segundos y comprueba que la barra del HUD también dura 4. Después vuelve al valor original.
