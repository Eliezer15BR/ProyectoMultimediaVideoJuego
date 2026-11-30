extends StaticBody3D
## Blanco de prueba que actúa como jugador para las escenas de test.
## Se agrega al grupo "player" para que los enemigos lo detecten.
## Nunca se usa en el juego, solo en test/*.tscn.


func _ready() -> void:
	add_to_group("player")
