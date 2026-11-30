class_name ChuchusStats
extends Resource
## Valores de balance de General ChuChus (Fase 1).
## Se editan desde el Inspector en data/bosses/chuchus.tres.

@export_group("Vida y movimiento")
## Vida máxima de ChuChus (docs/decisiones.md: 1000).
@export var max_health: int = 1000
## Velocidad de persecución en fase 1, en m/s (docs/decisiones.md: 4.5).
@export var move_speed: float = 4.5
## Distancia máxima a la que detecta al jugador en la arena, en metros.
@export var detection_range: float = 60.0

@export_group("Cuerpo a cuerpo")
## Daño del golpe cuerpo a cuerpo (docs/decisiones.md: 30).
@export var melee_damage: int = 30
## Alcance del golpe cuerpo a cuerpo, en metros (docs/decisiones.md: 2.0).
@export var melee_range: float = 2.0
## Espera mínima entre golpes cuerpo a cuerpo, en segundos (docs/decisiones.md: 1.2).
@export var melee_cooldown: float = 1.2

@export_group("Objetos lanzados")
## Alcance máximo para lanzar un objeto, en metros (docs/decisiones.md: 20.0).
@export var throw_range: float = 20.0
## Espera entre lanzamientos, en segundos (docs/decisiones.md: 3.0).
@export var throw_cooldown: float = 3.0
## Velocidad horizontal base del objeto lanzado, en m/s.
@export var throw_speed: float = 18.0
## Tiempo mínimo de vuelo del objeto lanzado, en segundos.
@export var min_flight_time: float = 0.4
## Tiempo máximo de vuelo del objeto lanzado, en segundos.
@export var max_flight_time: float = 1.25
## Gravedad aplicada al arco parabólico, en m/s².
@export var throw_gravity: float = 9.8
## Daño en área de la molotov (docs/decisiones.md: 35).
@export var molotov_damage: int = 35
## Radio de la explosión en área de la molotov, en metros.
@export var molotov_radius: float = 3.5
## Daño de la caja por impacto directo (docs/decisiones.md: 20).
@export var crate_damage: int = 20
## Daño de la lata por impacto directo (docs/decisiones.md: 10).
@export var can_damage: int = 10

@export_group("Fases 2 y 3")
## Vida a la que ChuChus activa la Fase 2 (docs/decisiones.md: 500).
@export var phase2_health_threshold: int = 500
## Multiplicador del alcance de lanzamiento solo durante Fase 2 con escudo (2.0 = 40 m).
@export var phase2_throw_range_multiplier: float = 2.0
## Rango de detección de los monos refuerzo en la arena de Fase 2, en m.
@export var reinforcement_detection_range: float = 80.0
## Rango de detección y disparo de los guardias refuerzo en Fase 2, en m.
@export var guard_radar_range: float = 45.0
## Margen extra sobre el radar antes de que un refuerzo pierda de vista al jugador, en m.
@export var reinforcement_lose_target_margin: float = 10.0
## Multiplicador de velocidad en Fase 3 (+20% = 1.2, docs/decisiones.md).
@export var phase3_speed_multiplier: float = 1.2
## Multiplicador de daño cuerpo a cuerpo en Fase 3 (+20% = 1.2, docs/decisiones.md).
@export var phase3_damage_multiplier: float = 1.2
