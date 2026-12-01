extends EnemyBase
## Leojobs: minijefe del Nivel 1.
## Valores en data/enemies/leojobs.tres (docs/decisiones.md).
## Fase 1: comportamiento normal hasta llegar a 0 de vida.
## Fase 2: se queda quieto e invulnerable phase2_charge_time segundos, recupera
##         toda la vida, el HUD anuncia "FASE 2" y suelta monos cada
##         phase2_monkey_interval segundos hasta morir.
## Se agrega al grupo "leojobs" para que nivel1.gd detecte su muerte.

const BOSS_NAME: String = "LEOJOBS"
const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
## Distancia máxima (en X y Z) a la que aparecen los monos alrededor de Leojobs.
const MONKEY_SPAWN_SPREAD: float = 4.0

var _phase: int = 1
var _transitioning: bool = false
var _monkey_timer: Timer = null


func _ready() -> void:
	super._ready()
	add_to_group("leojobs")
	_announce_boss.call_deferred()


func _physics_process(delta: float) -> void:
	if _transitioning:
		_apply_gravity(delta)
		_stop_horizontal()
		_play_anim("idle")
		move_and_slide()
		return
	super._physics_process(delta)


func _announce_boss() -> void:
	Events.boss_health_changed.emit(BOSS_NAME, _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit(BOSS_NAME, 1)


## Intercepta health_changed: al llegar a 0 en Fase 1 inicia la transición a Fase 2.
func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit(BOSS_NAME, current, maximum)
	if current <= 0 and _phase == 1 and stats.has_phase2 and not _transitioning:
		_begin_phase2_transition()
		return
	if not _transitioning:
		super._on_health_changed(current, maximum)


## Se queda quieto e invulnerable unos segundos antes de activar la Fase 2.
func _begin_phase2_transition() -> void:
	_transitioning = true
	_phase = 2
	_health.invulnerable = true
	_stop_horizontal()
	_play_anim("idle", true)
	var charge_timer: Timer = Timer.new()
	charge_timer.name = "Phase2ChargeTimer"
	charge_timer.one_shot = true
	charge_timer.wait_time = stats.phase2_charge_time
	charge_timer.timeout.connect(_start_phase2)
	add_child(charge_timer)
	charge_timer.start()


func _start_phase2() -> void:
	_health.reset()
	_health.invulnerable = false
	_transitioning = false
	Events.boss_health_changed.emit(BOSS_NAME, _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit(BOSS_NAME, 2)
	_monkey_timer = Timer.new()
	_monkey_timer.name = "MonkeyTimer"
	_monkey_timer.wait_time = stats.phase2_monkey_interval
	_monkey_timer.autostart = true
	_monkey_timer.timeout.connect(_spawn_phase2_monkeys)
	add_child(_monkey_timer)


func _spawn_phase2_monkeys() -> void:
	if _health.is_dead() or _state == State.DEAD:
		return
	var packed: PackedScene = load(MONKEY_SCENE)
	if packed == null:
		return
	for i: int in stats.phase2_monkey_count:
		var monkey: Node3D = packed.instantiate() as Node3D
		var offset: Vector3 = Vector3(
			randf_range(-MONKEY_SPAWN_SPREAD, MONKEY_SPAWN_SPREAD),
			0.0,
			randf_range(-MONKEY_SPAWN_SPREAD, MONKEY_SPAWN_SPREAD)
		)
		get_parent().add_child(monkey)
		monkey.global_position = global_position + offset


func _on_died() -> void:
	# Ignorar la señal died emitida al terminar la Fase 1.
	if _transitioning or (_phase == 1 and stats.has_phase2):
		return
	if _monkey_timer != null:
		_monkey_timer.stop()
	Events.boss_health_changed.emit(BOSS_NAME, 0, _health.max_health)
	super._on_died()
