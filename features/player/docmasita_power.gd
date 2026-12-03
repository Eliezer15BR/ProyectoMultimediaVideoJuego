class_name DocmasitaPower
extends Node
## Poder de la Docmasita: al recogerla queda guardada; con F (use_docmasita)
## el jugador se vuelve inmune durante "duration" segundos.
## Escucha Events.docmasita_collected y avisa Events.docmasita_activated (el HUD).

## HealthComponent del jugador (lo asigna el jugador al crearlo).
var health: HealthComponent
## Segundos de inmunidad (vienen de PlayerStats.docmasita_duration).
var duration: float = 0.0

var _available: bool = false
var _timer: Timer = Timer.new()


func _ready() -> void:
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	Events.docmasita_collected.connect(_on_collected)
	# Si venía guardada del nivel anterior, se vuelve a avisar (también al HUD).
	# Se difiere para que el HUD ya esté listo cuando llegue la señal.
	if Game.has_docmasita:
		Events.docmasita_collected.emit.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if _available and event.is_action_pressed("use_docmasita"):
		_activate()


## Gasta la Docmasita: inmunidad y aviso al HUD.
func _activate() -> void:
	_available = false
	Game.has_docmasita = false
	health.invulnerable = true
	_timer.start(duration)
	Events.docmasita_activated.emit(duration)


func _on_collected() -> void:
	_available = true
	Game.has_docmasita = true


func _on_timer_timeout() -> void:
	health.invulnerable = false
