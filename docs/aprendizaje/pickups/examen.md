# Examen: objetos recogibles y drops

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. ¿Por qué hay un solo `pickup.tscn` para el botiquín, las balas y el escudo? ¿Qué harías para crear un objeto que dé +80 de vida?
2. El objeto está en la capa 5 con máscara 2. ¿Qué significa cada número? ¿Qué pasaría si la máscara fuera 3?
3. ¿Por qué el objeto llama `_player.collect(stats)` en vez de sumar la vida él mismo?
4. Tienes 100 de vida y pulsas E sobre un botiquín. ¿Qué pasa, paso a paso?
5. `randf()` devuelve 0,52. ¿Qué cae? ¿Y con 0,70? ¿Por qué nunca caen dos objetos?
6. ¿Por qué el enemigo debe emitir `enemy_died` **antes** de borrarse?
7. ¿Para qué sirve `call_deferred` en el `DropSpawner`?
8. ¿Qué tiene que hacer Leonel en su nivel para que los enemigos suelten objetos?

## Práctica (en el editor, sin IA)
1. Cambia `ammo_chance` a 1,0 y comprueba que todos los blancos sueltan balas. Vuelve a 0,40.
2. Haz que el botiquín dé +10. ¿Qué archivo cambiaste? Vuelve a 40.
3. Pon un cuarto objeto en la escena de prueba que sea un escudo.
