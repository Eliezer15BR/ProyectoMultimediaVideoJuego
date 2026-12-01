# Guía de Audio (`assets/audio/`)

Catálogo oficial de efectos de sonido, música y voces para **La captura del ChuChus** (Godot 4.7.2).  
Todos los archivos están normalizados en **inglés y minúsculas (`snake_case`)** según `docs/flujo/assets.md`.

---

## 1. Estructura de carpetas (154 archivos, ~22 MB)

| Carpeta | Archivos | Contenido |
|---|---:|---|
| `weapons/` | 24 | Disparos de fusil M4/M4A1, recarga, cuchillo, escopeta, francotirador, equipar y explosiones |
| `combat/` | 17 | Impactos, golpes cuerpo a cuerpo, daño humano (`human_damage.wav`) y activación Docmasita (`docmasita_power_up.mp3`) |
| `footsteps/` | 39 | Pasos en concreto, pasto y alfombra, salto (`player_jump.wav`) y caída (`player_falling_loop.wav`) |
| `environment/` | 18 | Viento ambiental, puertas, cerraduras, fuego, gotas, tela y linterna |
| `ui/` | 7 | Clicks, confirmación, error, retroceso y alerta (`player_warning.wav`) |
| `voice/` | 48 | Voces de combate/anunciador (`game_over`, `ready`, `fight`, `you_win`, `you_lose`, etc.) y tos |
| `music/` | 1 | Tema de cierre (`end_title_theme.mp3`) |

---

## 2. Mapeo sugerido para conectar en el juego

| Evento del juego | Archivo recomendado (`res://assets/audio/...`) |
|---|---|
| Disparo de fusil (Eliseo / armados) | `weapons/rifle_m4a1_shot.mp3` o `weapons/rifle_m4_shot.wav` |
| Recarga de fusil (2 s) | `weapons/rifle_m4a1_reload.mp3` |
| Golpe cuerpo a cuerpo / cuchillo (Eliseo / Mono) | `weapons/knife_slash.wav` o `combat/punch.wav` / `combat/swipe.wav` |
| Daño al jugador o enemigos | `combat/human_damage.wav` |
| Explosión de molotov (ChuChus) | `weapons/explosion_01.wav` .. `explosion_04.wav` |
| Activar Docmasita (`[F]`, 10 s) | `combat/docmasita_power_up.mp3` |
| Pasos en tierra / pasto (Nivel 1) | `footsteps/footstep_grass_000.ogg` .. `footstep_grass_004.ogg` |
| Pasos en concreto (Hacienda / Nivel 2) | `footsteps/boot_concrete_01.wav` .. `boot_concrete_17.wav` |
| Salto del jugador | `footsteps/player_jump.wav` |
| Botones del menú / HUD | `ui/click_002.ogg`, `ui/confirmation_001.ogg`, `ui/back_001.ogg`, `ui/error_008.ogg` |
| Música de victoria / créditos | `music/end_title_theme.mp3` |
| Locución Game Over / Victoria | `voice/game_over.ogg`, `voice/you_win.ogg`, `voice/you_lose.ogg` |
