extends EnemyBase
## Leojobs: minijefe del Nivel 1.
## 500 de vida, golpea cuerpo a cuerpo más fuerte que los enemigos comunes.
## Aparece al cruzar el trigger N1_T_LEOJOBS y abre la puerta al morir.
## Al instanciarse se agrega al grupo "leojobs" (además de "enemies")
## para que nivel1.gd detecte su muerte.


func _ready() -> void:
	super._ready()
	add_to_group("leojobs")
