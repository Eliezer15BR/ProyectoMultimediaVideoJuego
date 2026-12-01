class_name Rifle
extends Node3D
## Fusil del jugador: disparo automático con raycast desde el centro de la
## cámara, cargador, reserva y recarga. Avisa la munición por Events.
## El jugador le asigna "camera" y "shooter" (llamada hacia abajo).

## Avisa que salió una bala (lo escucha la animación del jugador).
signal fired

## Capas que detecta la bala: 1 world y 3 enemies (docs/capas_colision.md).
const HIT_MASK: int = 0b101
const SHOT_SOUND: SoundSet = preload("res://data/audio/rifle_shot.tres")
const RELOAD_SOUND: SoundSet = preload("res://data/audio/rifle_reload.tres")

@export var stats: RifleStats

## Cámara desde cuyo centro sale el disparo (la asigna el jugador).
var camera: Camera3D
## Cuerpo que dispara, para que la bala no lo golpee (lo asigna el jugador).
var shooter: CollisionObject3D
var in_magazine: int = 0
var in_reserve: int = 0
## Sonido de recarga en curso, para cortarlo si se cancela.
var _reload_sound: AudioStreamPlayer = null

@onready var _fire_timer: Timer = $FireTimer
@onready var _reload_timer: Timer = $ReloadTimer
@onready var _muzzle: Marker3D = $Muzzle


func _ready() -> void:
	_fire_timer.one_shot = true
	_reload_timer.one_shot = true
	_reload_timer.timeout.connect(_on_reload_finished)
	in_magazine = stats.magazine_size
	in_reserve = stats.start_reserve
	# Diferido: así el HUD (que está más abajo en la escena) ya está listo.
	_emit_ammo.call_deferred()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("reload"):
		start_reload()
	if Input.is_action_pressed("shoot"):
		try_fire()


## Dispara si se puede: no está recargando, ya pasó el tiempo entre balas
## y hay balas. Con el cargador vacío, recarga sola.
func try_fire() -> void:
	if is_reloading() or not _fire_timer.is_stopped():
		return
	if in_magazine == 0:
		start_reload()
		return
	in_magazine -= 1
	_fire_timer.start(1.0 / stats.fire_rate)
	fired.emit()
	Sfx.play_2d(SHOT_SOUND, self)
	var points: Array[Vector3] = _aim_points()
	var hit: Dictionary = _cast_ray(points[0], points[1])
	_hit_target(hit)
	var end: Vector3 = hit.position if not hit.is_empty() else points[1]
	BulletTracer.spawn(get_tree().root, _muzzle.global_position, end)
	_emit_ammo()


## Empieza a recargar, salvo que ya esté recargando, el cargador esté lleno
## o no queden balas en reserva.
func start_reload() -> void:
	if is_reloading() or in_magazine == stats.magazine_size or in_reserve == 0:
		return
	_reload_timer.start(stats.reload_time)
	Events.player_reload_started.emit(stats.reload_time)
	_reload_sound = Sfx.play_2d(RELOAD_SOUND, self)


## Corta la recarga sin mover balas (por ejemplo, al guardar el fusil).
## Timer.stop() no emite timeout, así que _on_reload_finished no se ejecuta.
func cancel_reload() -> void:
	_reload_timer.stop()
	if is_instance_valid(_reload_sound):
		_reload_sound.stop()
		_reload_sound.queue_free()


func is_reloading() -> bool:
	return not _reload_timer.is_stopped()


## Suma balas a la reserva sin pasar del máximo (lo usará el objeto de balas).
func add_ammo(amount: int) -> void:
	in_reserve = mini(in_reserve + amount, stats.max_reserve)
	_emit_ammo()


## Pasa de la reserva al cargador solo las balas que faltan (o las que haya).
func _on_reload_finished() -> void:
	var moved: int = mini(stats.magazine_size - in_magazine, in_reserve)
	in_magazine += moved
	in_reserve -= moved
	_emit_ammo()


## Inicio y final del rayo: sale del centro de la pantalla (la mira) y llega
## hasta el alcance del fusil.
func _aim_points() -> Array[Vector3]:
	var center: Vector2 = camera.get_viewport().get_visible_rect().size / 2.0
	var from: Vector3 = camera.project_ray_origin(center)
	var to: Vector3 = from + camera.project_ray_normal(center) * stats.max_range
	return [from, to]


## Lanza un rayo recto de "from" a "to". Devuelve lo que tocó
## (diccionario vacío si no tocó nada).
func _cast_ray(from: Vector3, to: Vector3) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, HIT_MASK)
	if shooter != null:
		query.exclude = [shooter.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


## Si lo que tocó tiene HealthComponent, le hace daño (docs/contratos.md).
func _hit_target(hit: Dictionary) -> void:
	if hit.is_empty():
		return
	var health: HealthComponent = hit.collider.get_node_or_null("HealthComponent")
	if health != null:
		health.take_damage(stats.damage)


func _emit_ammo() -> void:
	Events.player_ammo_changed.emit(in_magazine, in_reserve)
