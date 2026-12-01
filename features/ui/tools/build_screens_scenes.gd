@tool
extends EditorScript
## Genera las escenas de pantallas de flujo desde el editor (Ctrl+Shift+X).

const TRANSITION_SCRIPT: String = "res://features/ui/screens/level_transition.gd"
const TRANSITION_SCENE_OUT: String = "res://features/ui/screens/level_transition.tscn"
const CUTSCENE_SCRIPT: String = "res://features/ui/screens/cutscene_player.gd"
const CUTSCENE_SCENE_OUT: String = "res://features/ui/screens/cutscene_player.tscn"


func _run() -> void:
	_build_control_scene("LevelTransition", TRANSITION_SCRIPT, TRANSITION_SCENE_OUT)
	_build_control_scene("CutscenePlayer", CUTSCENE_SCRIPT, CUTSCENE_SCENE_OUT)


func _build_control_scene(node_name: String, script_path: String, out_path: String) -> void:
	var root: Control = Control.new()
	root.name = node_name
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.set_script(load(script_path))
	var packed: PackedScene = PackedScene.new()
	var pack_err: Error = packed.pack(root)
	if pack_err != OK:
		push_error("No se pudo empaquetar %s: %s" % [node_name, pack_err])
		return
	var save_err: Error = ResourceSaver.save(packed, out_path)
	if save_err != OK:
		push_error("No se pudo guardar %s: %s" % [out_path, save_err])
		return
	print("Escena generada: %s" % out_path)
