class_name RifleStats
extends Resource
## Valores de balance del fusil. Se editan en data/weapons/rifle.tres
## (desde el Inspector). Deben coincidir con docs/decisiones.md.

## Daño de cada bala.
@export var damage: int = 25
## Disparos por segundo mientras se mantiene shoot (automático).
@export var fire_rate: float = 6.0
## Balas que caben en el cargador.
@export var magazine_size: int = 30
## Balas de reserva al empezar el nivel.
@export var start_reserve: int = 90
## Máximo de balas que se pueden llevar en reserva.
@export var max_reserve: int = 240
## Segundos que tarda en recargar.
@export var reload_time: float = 2.0
## Hasta dónde llega la bala, en metros.
@export var max_range: float = 60.0
