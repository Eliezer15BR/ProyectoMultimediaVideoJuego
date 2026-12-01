extends EnemyBase
## Leojobs: minijefe del Nivel 1. Se comporta como un enemigo normal
## (EnemyBase) pero con más vida y avisa al HUD para mostrar su barra.
## Valores en data/enemies/leojobs.tres (docs/decisiones.md).
## Se agrega al grupo "leojobs" para que nivel1.gd detecte su muerte.

const BOSS_NAME: String = "LEOJOBS"


func _ready() -> void:
	super._ready()
	add_to_group("leojobs")
	_announce_boss.call_deferred()


## Muestra la barra del jefe en el HUD con la vida llena.
func _announce_boss() -> void:
	Events.boss_health_changed.emit(BOSS_NAME, _health.max_health, _health.max_health)
	Events.boss_phase_changed.emit(BOSS_NAME, 1)


## Además de lo normal (animación de golpe), actualiza la barra del HUD.
func _on_health_changed(current: int, maximum: int) -> void:
	Events.boss_health_changed.emit(BOSS_NAME, current, maximum)
	super._on_health_changed(current, maximum)
