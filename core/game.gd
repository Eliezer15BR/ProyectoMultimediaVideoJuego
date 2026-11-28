extends Node
## Estado global del juego: qué nivel está activo y cómo cambiar de nivel.
## Es uno de los dos únicos autoloads permitidos (el otro es Events).

const LEVEL_SCENES: Dictionary = {
	"nivel1": "res://features/levels/nivel1.tscn",
	"nivel2": "res://features/levels/nivel2.tscn",
}

var current_level_id: String = "nivel1"


## Carga la escena del nivel indicado.
func change_level(level_id: String) -> void:
	current_level_id = level_id
	get_tree().change_scene_to_file(LEVEL_SCENES[level_id])


## Reinicia el nivel actual (opción "reiniciar nivel" del Game Over).
func restart_level() -> void:
	get_tree().reload_current_scene()


## Vuelve al Nivel 1 (opción "reiniciar juego" del Game Over).
func restart_game() -> void:
	change_level("nivel1")
