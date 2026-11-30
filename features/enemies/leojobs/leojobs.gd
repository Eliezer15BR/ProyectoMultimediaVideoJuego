extends EnemyBase
## Leojobs: minijefe del Nivel 1.
## 1000 de vida (el doble del original).
## Fase 1: comportamiento normal hasta llegar a 0 HP.
## Fase 2: vida se restaura a 1000, se anuncia "FASE 2" en el HUD
##          y empieza a soltar 3 monos cada 15 segundos hasta morir.
## Al instanciarse se agrega al grupo "leojobs" (además de "enemies")
## para que nivel1.gd detecte su muerte.

const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
const PHASE2_MONKEY_INTERVAL: float = 15.0
const PHASE2_MONKEY_COUNT: int = 3

## Fase actual (1 o 2).
var _phase: int = 1
## true mientras se hace la transición de fase para ignorar la señal died.
var _transitioning: bool = false
var _monkey_timer: Timer = null


func _ready() -> void:
	super._ready()
	add_to_group("leojobs")
	_announce_boss.call_deferred()


func _announce_boss() -> void:
	Events.boss_health_changed.emit("LEOJOBS", _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit("LEOJOBS", 1)


## Intercepta la señal died antes de que EnemyBase procese la muerte.
func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit("LEOJOBS", current, maximum)
	if current <= 0 and _phase == 1 and not _transitioning:
		_start_phase2()
		return
	super._on_health_changed(current, maximum)


func _start_phase2() -> void:
	_transitioning = true
	_phase = 2
	# Restaurar vida completamente usando invulnerable + reset
	_health.invulnerable = true
	_health.reset()
	_health.invulnerable = false
	_transitioning = false
	# Anunciar Fase 2 en el HUD
	Events.boss_health_changed.emit("LEOJOBS", _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit("LEOJOBS", 2)
	# Iniciar timer de monos
	_monkey_timer = Timer.new()
	_monkey_timer.name = "MonkeyTimer"
	_monkey_timer.wait_time = PHASE2_MONKEY_INTERVAL
	_monkey_timer.autostart = true
	_monkey_timer.timeout.connect(_spawn_phase2_monkeys)
	add_child(_monkey_timer)


func _spawn_phase2_monkeys() -> void:
	if _health.is_dead():
		return
	var packed: PackedScene = load(MONKEY_SCENE)
	if packed == null:
		return
	for i: int in PHASE2_MONKEY_COUNT:
		var m: Node3D = packed.instantiate()
		var offset := Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))
		get_parent().add_child(m)
		m.global_position = global_position + offset


func _on_died() -> void:
	if _monkey_timer != null:
		_monkey_timer.stop()
	Events.boss_health_changed.emit("LEOJOBS", 0, _health.max_health)
	super._on_died()
