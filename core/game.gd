extends Node
## Estado global del juego: flujo de menú, transiciones y niveles activos.
## Es uno de los dos únicos autoloads permitidos (el otro es Events).

const MENU_SCENE: String = "res://features/ui/menu/main_menu.tscn"
const TRANSITION_SCENE: String = "res://features/ui/screens/level_transition.tscn"
const FLOW_OVERLAY_SCRIPT: GDScript = preload("res://features/ui/screens/flow_overlay.gd")
const LEVEL_SCENES: Dictionary = {
	"nivel1": "res://features/levels/nivel1.tscn",
	"nivel2": "res://features/levels/nivel2.tscn",
}

var current_level_id: String = "nivel1"
var _pending_level_id: String = "nivel1"
var _flow_overlay: Node


func _ready() -> void:
	_flow_overlay = FLOW_OVERLAY_SCRIPT.new()
	_flow_overlay.name = "FlowOverlay"
	add_child(_flow_overlay)


## Inicia una partida nueva desde el Nivel 1 pasando por su pantalla de carga.
func start_game() -> void:
	change_level("nivel1")


## Vuelve al menú principal limpiando pausa y liberando el mouse.
func go_to_menu() -> void:
	_prepare_scene_switch(true)
	get_tree().change_scene_to_file(MENU_SCENE)


## Carga el nivel indicado pasando por la pantalla de carga de 5 segundos.
func change_level(level_id: String) -> void:
	if not LEVEL_SCENES.has(level_id):
		push_warning("Game.change_level: nivel desconocido '%s'." % level_id)
		return
	current_level_id = level_id
	_pending_level_id = level_id
	_prepare_scene_switch(true)
	if ResourceLoader.exists(TRANSITION_SCENE):
		get_tree().change_scene_to_file(TRANSITION_SCENE)
		return
	get_tree().change_scene_to_file(LEVEL_SCENES[level_id])


## Reinicia el nivel actual (opción "reiniciar nivel" de Pausa y Game Over).
func restart_level() -> void:
	_sync_current_level_id()
	_prepare_scene_switch(false)
	get_tree().reload_current_scene()


## Vuelve al Nivel 1 con pantalla de carga (opción "reiniciar juego").
func restart_game() -> void:
	change_level("nivel1")


## Devuelve true si la escena activa corresponde a uno de los niveles jugables.
func is_in_gameplay() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	return scene.scene_file_path in LEVEL_SCENES.values()


## Devuelve el ID del nivel pendiente para la pantalla de transición.
func get_pending_level_id() -> String:
	return _pending_level_id


## Devuelve la ruta .tscn correspondiente a un ID de nivel.
func get_level_scene_path(level_id: String) -> String:
	return str(LEVEL_SCENES.get(level_id, LEVEL_SCENES["nivel1"]))


func _prepare_scene_switch(show_cursor: bool) -> void:
	if _flow_overlay != null:
		_flow_overlay.call("hide_all")
	get_tree().paused = false
	if show_cursor:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _sync_current_level_id() -> void:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	for level_id: String in LEVEL_SCENES.keys():
		if LEVEL_SCENES[level_id] == scene.scene_file_path:
			current_level_id = level_id
			return
