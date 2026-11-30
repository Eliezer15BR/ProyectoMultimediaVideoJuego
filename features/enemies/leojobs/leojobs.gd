extends EnemyBase
## Leojobs: minijefe del Nivel 1.
## 1000 de vida (el doble del original).
## Fase 1: comportamiento normal hasta llegar a 0 HP.
## Fase 2: pausa 3 s (quieto e invulnerable), luego vida restaurada a 1000,
##         HUD anuncia "FASE 2" y suelta 3 monos cada 15 segundos hasta morir.
## Se agrega al grupo "leojobs" para que nivel1.gd detecte su muerte.

const MONKEY_SCENE: String = "res://features/enemies/monkey/monkey.tscn"
const PHASE2_MONKEY_INTERVAL: float = 15.0
const PHASE2_MONKEY_COUNT: int = 3
## Segundos que Leojobs se queda quieto preparándose antes de iniciar Fase 2.
const PHASE2_CHARGE_TIME: float = 3.0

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
	Events.boss_health_changed.emit("LEOJOBS", _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit("LEOJOBS", 1)


## Intercepta health_changed: al llegar a 0 en Fase 1 inicia la transición a Fase 2.
func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit("LEOJOBS", current, maximum)
	if current <= 0 and _phase == 1 and not _transitioning:
		_begin_phase2_transition()
		return
	if not _transitioning:
		super._on_health_changed(current, maximum)


## Pausa 3 s quieto e invulnerable antes de activar la Fase 2.
func _begin_phase2_transition() -> void:
	_transitioning = true
	_phase = 2
	_health.invulnerable = true
	_stop_horizontal()
	_play_anim("idle", true)
	var charge_timer: Timer = Timer.new()
	charge_timer.name = "Phase2ChargeTimer"
	charge_timer.one_shot = true
	charge_timer.wait_time = PHASE2_CHARGE_TIME
	charge_timer.timeout.connect(_start_phase2)
	add_child(charge_timer)
	charge_timer.start()


func _start_phase2() -> void:
	_health.reset()
	_health.invulnerable = false
	_transitioning = false
	Events.boss_health_changed.emit("LEOJOBS", _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit("LEOJOBS", 2)
	_monkey_timer = Timer.new()
	_monkey_timer.name = "MonkeyTimer"
	_monkey_timer.wait_time = PHASE2_MONKEY_INTERVAL
	_monkey_timer.autostart = true
	_monkey_timer.timeout.connect(_spawn_phase2_monkeys)
	add_child(_monkey_timer)


func _spawn_phase2_monkeys() -> void:
	if _health.is_dead() or _state == State.DEAD:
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
	# Ignorar la señal died emitida al terminar la Fase 1.
	if _transitioning or _phase == 1:
		return
	if _monkey_timer != null:
		_monkey_timer.stop()
	Events.boss_health_changed.emit("LEOJOBS", 0, _health.max_health)
	super._on_died()
