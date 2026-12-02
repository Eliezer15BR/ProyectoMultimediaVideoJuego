# Audio: música, ambiente y efectos (`eliseo/audio-hooks`)

## Qué hace
Conecta los sonidos de Joel (`assets/audio/`) con el juego:
- **Música:** `menu.mp3` en el menú; `battle1.mp3` + viento en el Nivel 1; `battle2.mp3` en el Nivel 2, que cambia a `battle3.mp3` en la Fase 3 de ChuChus; `end_title_theme.mp3` y la voz "you win" en la Victoria; la voz "game over" en el Game Over.
- **Efectos:** disparo y recarga, cuchillo, pasos (hierba o concreto), salto, daño del jugador, Docmasita, golpe, muerte y ataque de los enemigos, explosión del molotov, recoger objetos y clic de botones.

## Mapa de archivos
| Archivo | Para qué |
|---|---|
| `core/audio/sound_set.gd` (`SoundSet`) | Recurso de un sonido: `streams` (uno o varios audios), `volume_db`, `pitch_variation` y `bus`. |
| `core/audio/sfx.gd` (`Sfx`) | Funciones `static` para reproducir: `play_3d`, `play_2d` y `play_loop`. |
| `data/audio/*.tres` | Un `SoundSet` por sonido (24 archivos). |
| `default_bus_layout.tres` | Buses `Master` → `Music`, `SFX`, `UI` (se editan en el panel Audio del editor). |
| `features/player/player_sounds.gd` (`PlayerSounds`) | Pasos, salto, daño y Docmasita del jugador. |
| `features/levels/level_audio.gd` (`LevelAudio`) | Música, ambiente y pasos de cada nivel, leídos de su `LevelStats`. |
| `features/enemies/enemy_stats.gd` | `hit_sound`, `death_sound`, `attack_sound` de cada tipo de enemigo. |

## Cómo funciona, paso a paso
1. **Un sonido = un `.tres`.** `SoundSet` guarda una lista de audios y elige uno al azar (`pick_stream()`) con un tono un poco distinto (`pick_pitch()`). Así los pasos y golpes no suenan siempre iguales. Volumen y variación se cambian en el Inspector, sin tocar código.
2. **`Sfx` crea un reproductor, lo hace sonar y lo borra.** `play_3d` crea un `AudioStreamPlayer3D` en la posición indicada (se oye más fuerte de cerca), lo cuelga de la escena actual y conecta `finished` → `queue_free`. `play_2d` hace lo mismo con un `AudioStreamPlayer` colgado de la raíz del árbol, para que un clic no se corte al cambiar de escena. Tiene `PROCESS_MODE_ALWAYS` para sonar también con el juego en pausa. Devuelve el reproductor: el fusil lo guarda para cortar la recarga si cambias de arma.
3. **Bucles sin tocar la importación.** `play_loop` conecta `finished` → `play`: cuando la canción termina, vuelve a empezar. El reproductor es hijo de quien lo pide, así que se detiene al salir de la escena y se pausa si el juego se pausa (la música del nivel calla en la Pausa, el Game Over y la Victoria).
4. **Sin autoload nuevo.** `Sfx` es una clase con funciones `static` (como `UiThemeHelper`), no un nodo global. Se siguen respetando los 2 autoloads (`Events` y `Game`).
5. **Pasos por distancia.** `PlayerSounds._count_steps()` suma la velocidad horizontal × `delta` mientras el jugador está en el suelo. Cada `STEP_DISTANCE` (1,8 m) suena un paso: al correr suenan más seguido, sin tocar las animaciones.
6. **Salto.** Si en el frame anterior estaba en el suelo y ahora no, con `velocity.y > 0`, acaba de saltar.
7. **Cada nivel elige su audio.** `nivel1.gd` y `nivel2.gd` hacen `add_child(LevelAudio.new(STATS))`. `LevelAudio` toca `music` y `ambient` en bucle y le pasa `footstep_sound` al jugador (`player.set_footstep_sound()`, llamada hacia abajo). Si hay `boss_phase3_music`, escucha `Events.boss_phase_changed` y cambia la canción en la fase 3.
8. **Enemigos.** `EnemyBase._play_sound()` llama `Sfx.play_3d` en la posición del enemigo al recibir daño, al morir y al atacar. Qué suena depende del `.tres` de cada tipo: el palo hace `club_swing`, el armado `enemy_rifle_shot` y el mono un zarpazo.

## Cómo probar
- F5: suena la música del menú y cada botón hace clic.
- Jugar el Nivel 1: viento, `battle1`, pasos en hierba, disparo, recarga, cuchillo (Q), golpes y muertes de enemigos, recoger objetos (E), Docmasita (F).
- Nivel 2: pasos en concreto, molotov de ChuChus y cambio de música en la Fase 3.
- Pausa con Esc: la música del nivel se detiene y los clics siguen sonando.
- Configuraciones → Volumen Maestro: baja todo a la vez.
