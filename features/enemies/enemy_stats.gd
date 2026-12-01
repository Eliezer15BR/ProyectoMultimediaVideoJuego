class_name EnemyStats
extends Resource
## Valores de balance para enemigos.
## Se editan desde el Inspector en data/enemies/<tipo>.tres.

@export_group("Vida")
## Vida máxima del enemigo.
@export var max_health: int = 60

@export_group("Movimiento")
## Velocidad al patrullar, en m/s.
@export var patrol_speed: float = 2.0
## Velocidad al perseguir al jugador, en m/s.
@export var chase_speed: float = 4.5
## Radio máximo desde el punto inicial para patrullar, en metros.
@export var patrol_radius: float = 5.0
## Al perseguir, corre a un punto a esta distancia del jugador en un ángulo
## propio (elegido al azar): así cada enemigo llega por un lado distinto.
## Debe ser menor que attack_range para que alcance a golpear. 0 = directo.
@export var flank_radius: float = 1.2
## Más lejos que esto del jugador (y patrullando), el enemigo se queda quieto
## y sin animar para ahorrar CPU. Debe ser mayor que detection_range.
@export var sleep_distance: float = 50.0

@export_group("Deteccion")
## Distancia a la que detecta al jugador, en metros.
@export var detection_range: float = 20.0
## Distancia a la que pierde de vista al jugador, en metros.
@export var lose_target_range: float = 30.0

@export_group("Combate")
## Daño que hace cada ataque.
@export var attack_damage: int = 15
## Alcance del ataque, en metros.
@export var attack_range: float = 1.6
## Tiempo mínimo entre ataques, en segundos.
@export var attack_cooldown: float = 1.0
## Velocidad del proyectil en m/s (0 si es cuerpo a cuerpo).
@export var projectile_speed: float = 0.0

@export_group("Segunda fase (solo jefes)")
## Si es true, al llegar a 0 de vida pasa a una segunda fase con la vida llena.
@export var has_phase2: bool = false
## Segundos que se queda quieto e invulnerable antes de empezar la fase 2.
@export var phase2_charge_time: float = 0.0
## Monos que suelta en cada oleada de la fase 2.
@export var phase2_monkey_count: int = 0
## Segundos entre oleadas de monos en la fase 2.
@export var phase2_monkey_interval: float = 15.0

@export_group("Sonidos")
## Al recibir daño (sin morir).
@export var hit_sound: SoundSet
## Al morir.
@export var death_sound: SoundSet
## Al atacar (golpe con palo, zarpazo o disparo).
@export var attack_sound: SoundSet
