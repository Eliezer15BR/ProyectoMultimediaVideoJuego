class_name LevelStats
extends Resource
## Valores de balance propios de cada nivel (oleadas de monos y balas extra).
## Se editan desde el Inspector en data/levels/nivel1_stats.tres y nivel2_stats.tres.

## Monos que aparecen en cada oleada (0 = sin oleadas).
@export var monkey_wave_count: int = 0
## Segundos entre oleadas de monos.
@export var monkey_wave_interval: float = 30.0
## Balas que se suman a la reserva al empezar el nivel (respeta el máximo del fusil).
@export var bonus_ammo: int = 0

@export_group("Audio")
## Música de fondo del nivel (en bucle).
@export var music: SoundSet
## Música que reemplaza a la anterior cuando el jefe entra en su Fase 3 (opcional).
@export var boss_phase3_music: SoundSet
## Sonido ambiente en bucle (opcional), por ejemplo el viento de la selva.
@export var ambient: SoundSet
## Pasos del jugador en este nivel (hierba o concreto).
@export var footstep_sound: SoundSet
