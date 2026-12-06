extends Node
## Estado global del juego: flujo de menú, transiciones y niveles activos.
## Es uno de los dos únicos autoloads permitidos (el otro es Events).

const MENU_SCENE: String = "res://features/ui/menu/main_menu.tscn"
const TRANSITION_SCENE: String = "res://features/ui/screens/level_transition.tscn"
const FLOW_OVERLAY_SCENE: PackedScene = preload("res://features/ui/screens/flow_overlay.tscn")
const LEVEL_SCENES: Dictionary = {
	"nivel1": "res://features/levels/nivel1.tscn",
	"nivel2": "res://features/levels/nivel2.tscn",
}

var current_level_id: String = "nivel1"
## True si el jugador tiene la Docmasita guardada (sin usar). Vive aquí para
## que no se pierda al cambiar de escena (del Nivel 1 al Nivel 2).
var has_docmasita: bool = false
## Flujo de cinemáticas (core/cutscene_flow.gd). Úsalo con Game.cutscenes.
var cutscenes: CutsceneFlow
var _flow_overlay: FlowOverlay


func _ready() -> void:
	_flow_overlay = FLOW_OVERLAY_SCENE.instantiate()
	add_child(_flow_overlay)
	cutscenes = CutsceneFlow.new(_flow_overlay)
	add_child(cutscenes)


## Atajo skip_level (F12): en el Nivel 1 salta directo al Nivel 2.
func _process(_delta: float) -> void:
	if current_level_id == "nivel1" and Input.is_action_just_pressed("skip_level"):
		change_level("nivel2")


## Inicia partida desde el menú: carga el Nivel 1 y antes muestra la cinemática 1.
func start_game() -> void:
	has_docmasita = false
	cutscenes.change_level_with_cutscene("nivel1", "intro", "menu_pre_cutscene_delay")


## Vuelve al menú principal limpiando pausa y liberando el mouse.
func go_to_menu() -> void:
	_prepare_scene_switch(true)
	get_tree().change_scene_to_file(MENU_SCENE)


## Carga el nivel indicado pasando por la pantalla de transición.
func change_level(level_id: String) -> void:
	if not LEVEL_SCENES.has(level_id):
		push_warning("Game.change_level: nivel desconocido '%s'." % level_id)
		return
	current_level_id = level_id
	_prepare_scene_switch(true)
	get_tree().change_scene_to_file(TRANSITION_SCENE)


## Reinicia el nivel actual (opción "reiniciar nivel" de Pausa y Game Over).
func restart_level() -> void:
	_sync_current_level_id()
	_prepare_scene_switch(false)
	get_tree().reload_current_scene()


## Vuelve al Nivel 1 con su cinemática (opción "reiniciar juego").
func restart_game() -> void:
	has_docmasita = false
	cutscenes.change_level_with_cutscene("nivel1", "intro", "menu_pre_cutscene_delay")


## Entra al nivel actual; usa la escena ya cargada si la hay.
func enter_level(packed: PackedScene) -> void:
	_prepare_scene_switch(false)
	if packed != null:
		get_tree().change_scene_to_packed(packed)
		return
	get_tree().change_scene_to_file(get_level_scene_path(current_level_id))


## Devuelve true si la escena activa corresponde a uno de los niveles jugables.
func is_in_gameplay() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	return scene.scene_file_path in LEVEL_SCENES.values()


## Devuelve la ruta .tscn correspondiente a un ID de nivel.
func get_level_scene_path(level_id: String) -> String:
	return str(LEVEL_SCENES.get(level_id, LEVEL_SCENES["nivel1"]))


func _prepare_scene_switch(show_cursor: bool) -> void:
	cutscenes.reset()
	if _flow_overlay != null:
		_flow_overlay.hide_all()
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
