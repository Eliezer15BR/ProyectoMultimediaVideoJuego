# Examen: Docmasita

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

## Preguntas
1. Recoges la Docmasita con E. ¿Qué señal se emite y qué dos nodos la escuchan? ¿Qué hace cada uno?
2. ¿En qué archivo y con qué nombre está la duración de la inmunidad? ¿Por qué no está escrita como número dentro de `docmasita_power.gd`?
3. Pulsas F **sin** haber recogido la Docmasita. ¿Qué línea evita que pase algo?
4. ¿Cómo hace `HealthComponent` para no bajar la vida mientras estás inmune?
5. ¿Qué ocurre si borras la línea `_timer.timeout.connect(_on_timer_timeout)`?
6. Antes, el pickup buscaba el HUD recorriendo todos los `CanvasLayer` del árbol. ¿Por qué es mejor emitir una señal en `Events`?

## Práctica (en el editor, sin IA)
1. Haz que la inmunidad dure 5 segundos. Juega el Nivel 1, recoge la Docmasita, pulsa F y comprueba que la cuenta del HUD empieza en 5,0. Vuelve a 10.
2. Haz que la Docmasita se pueda usar **dos veces** (no infinitas). Pista: cambia `_available` por un contador.
