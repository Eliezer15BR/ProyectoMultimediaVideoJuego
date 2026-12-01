# Respuestas: Audio

1. Guarda `streams` (los audios), `volume_db`, `pitch_variation` y `bus`. Con varios audios, `pick_stream()` elige uno al azar en cada uso; junto con `pick_pitch()`, los pasos y golpes no suenan siempre idénticos.
2. `play_3d` suena en una posición (se oye más fuerte de cerca): enemigos, explosión del molotov, recoger un objeto. `play_2d` no tiene posición y cuelga de la raíz del árbol: disparo del jugador, pasos, clics, voces. `play_loop` repite al terminar (`finished` → `play`) y es hijo de quien lo pide: música y viento.
3. `Sfx` solo tiene funciones `static` que crean un reproductor, lo hacen sonar y lo borran (`finished` → `queue_free`). No necesita existir como nodo global. Se respeta "solo hay 2 autoloads: `Events` y `Game`".
4. En `_count_steps()` suma la velocidad horizontal × `delta` (metros recorridos) mientras está en el suelo. Al llegar a `STEP_DISTANCE` suena un paso y el contador vuelve a 0. Al correr se recorre más distancia por segundo, así que se llega antes a 1,8 m.
5. Guarda `_was_on_floor`. Si en el frame anterior estaba en el suelo, ahora no y `velocity.y > 0`, es un salto (si cae por un borde, `velocity.y` es negativa y no suena).
6. La música la crea `play_loop` como hija del nivel, que se pausa con `get_tree().paused = true`. Los clics usan `play_2d`, que pone `PROCESS_MODE_ALWAYS`, así que suenan aunque el árbol esté pausado.
7. `nivel2_stats.tres` tiene `boss_phase3_music = music_battle3.tres`. `LevelAudio` escucha `Events.boss_phase_changed`; cuando llega la fase 3, borra el reproductor de la música actual y crea otro con `play_loop(boss_phase3_music)`.
8. `data/audio/rifle_shot.tres` → `volume_db` (por ejemplo, de -6 a -12).
9. En `data/enemies/monkey.tres` → `attack_sound` (elegir otro `.tres` de `data/audio/` o crear uno nuevo).
10. `features/player/player_sounds.gd` → `STEP_DISTANCE = 1.0`.
11. En `data/levels/nivel1_stats.tres` vaciar `ambient` (dejarlo en `null` desde el Inspector).
