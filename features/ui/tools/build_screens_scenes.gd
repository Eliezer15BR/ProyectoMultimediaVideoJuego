@tool
extends EditorScript
## Genera la escena level_transition.tscn desde el editor (Ctrl+Shift+X).

const TRANSITION_SCRIPT: String = "res://features/ui/screens/level_transition.gd"
const TRANSITION_SCENE_OUT: String = "res://features/ui/screens/level_transition.tscn"


func _run() -> void:
	var root: Control = Control.new()
	root.name = "LevelTransition"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.set_script(load(TRANSITION_SCRIPT))
	var packed: PackedScene = PackedScene.new()
	var pack_err: Error = packed.pack(root)
	if pack_err != OK:
		push_error("No se pudo empaquetar LevelTransition: %s" % pack_err)
		return
	var save_err: Error = ResourceSaver.save(packed, TRANSITION_SCENE_OUT)
	if save_err != OK:
		push_error("No se pudo guardar %s: %s" % [TRANSITION_SCENE_OUT, save_err])
		return
	print("Escena generada: %s" % TRANSITION_SCENE_OUT)
