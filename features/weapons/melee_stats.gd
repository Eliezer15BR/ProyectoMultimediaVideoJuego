class_name MeleeStats
extends Resource
## Valores de balance del cuerpo a cuerpo. Se editan en data/weapons/melee.tres
## (desde el Inspector). Deben coincidir con docs/decisiones.md.

## Daño de cada golpe.
@export var damage: int = 20
## Segundos de espera entre golpes.
@export var cooldown: float = 0.6
## Hasta dónde llega el golpe, en metros (desde el pecho del jugador).
@export var max_range: float = 1.8
