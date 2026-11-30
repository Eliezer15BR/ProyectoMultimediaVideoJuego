extends EnemyBase
## Leojobs: minijefe del Nivel 1.
## 500 de vida, golpea cuerpo a cuerpo más fuerte que los enemigos comunes.
## Aparece al cruzar el trigger N1_T_LEOJOBS y abre la puerta al morir.
## Al instanciarse se agrega al grupo "leojobs" (además de "enemies")
## para que nivel1.gd detecte su muerte.


func _ready() -> void:
	super._ready()
	add_to_group("leojobs")
	_announce_boss.call_deferred()


func _announce_boss() -> void:
	Events.boss_health_changed.emit("LEOJOBS", _health.max_health, _health.max_health)


func _on_health_changed(current: int, maximum: int) -> void:
	super._on_health_changed(current, maximum)
	Events.boss_health_changed.emit("LEOJOBS", current, maximum)


func _on_died() -> void:
	Events.boss_health_changed.emit("LEOJOBS", 0, _health.max_health)
	super._on_died()
