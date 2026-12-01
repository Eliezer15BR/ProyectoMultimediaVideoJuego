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
