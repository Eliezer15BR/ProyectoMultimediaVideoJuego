class_name PlayerStats
extends Resource
## Valores de balance del jugador. Se editan en data/player/player_stats.tres
## (desde el Inspector). Deben coincidir con docs/decisiones.md.

@export_group("Movimiento")
## Velocidad al caminar, en m/s.
@export var walk_speed: float = 3.0
## Velocidad al correr (mantener run), en m/s.
@export var run_speed: float = 6.0
## Velocidad agachado (mantener crouch), en m/s.
@export var crouch_speed: float = 1.5
## Impulso hacia arriba al saltar, en m/s (unos 1,2 m de altura).
@export var jump_velocity: float = 5.0

@export_group("Cuerpo")
## Altura del jugador de pie, en metros.
@export var stand_height: float = 1.8
## Altura del jugador agachado, en metros.
@export var crouch_height: float = 1.0

@export_group("Vida")
## Vida máxima (y con la que empieza cada nivel).
@export var max_health: int = 100
## Chaleco máximo.
@export var max_armor: int = 100
## Chaleco con el que empieza cada nivel.
@export var start_armor: int = 50

## Segundos de inmunidad al usar la Docmasita.
@export var docmasita_duration: float = 10.0

@export_group("Camara")
## Cuánto gira la cámara por cada píxel que se mueve el mouse (radianes).
@export var mouse_sensitivity: float = 0.002
## Velocidad de giro con el stick derecho a fondo (radianes por segundo).
@export var joystick_look_speed: float = 3.0
## Lo más abajo que se puede mirar, en grados.
@export var pitch_min_degrees: float = -60.0
## Lo más arriba que se puede mirar, en grados.
@export var pitch_max_degrees: float = 40.0
## Campo de visión normal, en grados.
@export var normal_fov: float = 75.0
## Campo de visión al mantener aim (zoom), en grados.
@export var aim_fov: float = 50.0
## Qué tan rápido entra y sale el zoom (más alto, más rápido).
@export var aim_zoom_speed: float = 10.0
