class_name ChuchusThrower
extends Node
## Componente de lanzamiento de objetos para General ChuChus.
## Controla cooldown, animación "throw", instante de suelta y aviso al terminar.

signal throw_finished

const THROWN_OBJECT_PATH: String = "res://features/enemies/chuchus/thrown_object.tscn"
const THROW_ANIM_SPEED: float = 3.0
const THROW_RELEASE_RATIO: float = 0.5
const THROW_FALLBACK_TIME: float = 1.6
const TARGET_AIM_HEIGHT: float = 0.9

var only_molotov: bool = false

var _stats: ChuchusStats = null
var _anim: AnimationPlayer = null
var _origin: Marker3D = null
var _scene: PackedScene = null
var _cooldown: float = 0.0
var _elapsed: float = 0.0
var _duration: float = THROW_FALLBACK_TIME
var _released: bool = false


func _ready() -> void:
	if ResourceLoader.exists(THROWN_OBJECT_PATH):
		_scene = load(THROWN_OBJECT_PATH) as PackedScene


## Recibe las referencias del jefe (llamada hacia abajo desde chuchus.gd).
func setup(stats: ChuchusStats, anim: AnimationPlayer, origin: Marker3D) -> void:
	_stats = stats
	_anim = anim
	_origin = origin


func tick_cooldown(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


func can_throw(distance: float, range_multiplier: float = 1.0) -> bool:
	if _stats == null or _scene == null:
		return false
	return distance <= _stats.throw_range * range_multiplier and _cooldown <= 0.0


func is_released() -> bool:
	return _released


## Inicia la animación de lanzamiento y reinicia el cooldown.
func start() -> void:
	_elapsed = 0.0
	_released = false
	_cooldown = _stats.throw_cooldown
	_duration = THROW_FALLBACK_TIME
	if _anim != null and _anim.has_animation("throw"):
		_anim.play("throw", -1.0, THROW_ANIM_SPEED)
		_duration = _anim.get_animation("throw").length / THROW_ANIM_SPEED


## Avanza el lanzamiento: suelta el objeto al 50% y emite throw_finished al terminar.
func process_throw(player: Node3D, delta: float) -> void:
	_elapsed += delta
	if not _released and _elapsed >= _duration * THROW_RELEASE_RATIO:
		_released = true
		if player != null and _origin != null:
			var target: Vector3 = player.global_position + Vector3.UP * TARGET_AIM_HEIGHT
			if only_molotov:
				ThrownObject.spawn_molotov(
					_scene, get_tree().current_scene, _origin.global_position, target, _stats
				)
			else:
				ThrownObject.spawn_random(
					_scene, get_tree().current_scene, _origin.global_position, target, _stats
				)
	if _elapsed >= _duration:
		throw_finished.emit()
