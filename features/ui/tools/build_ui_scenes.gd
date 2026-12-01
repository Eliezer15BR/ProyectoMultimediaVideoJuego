@tool
extends EditorScript
## Genera nativamente las 4 escenas .tscn de la UI dentro de features/ui/.
## Abrir este script en Godot 4.7.2 y presionar Ctrl+Shift+X (Archivo -> Ejecutar).

const PATH_DOCMASITA: String = "res://features/ui/components/docmasita_effect.tscn"
const PATH_HUD: String = "res://features/ui/hud/hud.tscn"
const PATH_MENU: String = "res://features/ui/menu/main_menu.tscn"
const PATH_SANDBOX: String = "res://features/ui/test/ui_sandbox_test.tscn"


func _run() -> void:
	_build_docmasita_scene()
	_build_hud_scene()
	_build_menu_scene()
	_build_sandbox_scene()
	EditorInterface.get_resource_filesystem().scan()
	print("[UI Builder] Escenas generadas correctamente en features/ui/.")


func _build_docmasita_scene() -> void:
	var root: DocmasitaEffect = DocmasitaEffect.new()
	root.name = "DocmasitaEffect"
	_save_scene(root, PATH_DOCMASITA)


func _build_hud_scene() -> void:
	var hud: GameHud = GameHud.new()
	hud.name = "GameHud"
	var root_ctrl: Control = Control.new()
	root_ctrl.name = "Root"
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root_ctrl)
	root_ctrl.owner = hud

	var doc_packed: PackedScene = (
		ResourceLoader.load(PATH_DOCMASITA, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	)
	var doc_inst: Node = doc_packed.instantiate()
	doc_inst.name = "DocmasitaEffect"
	root_ctrl.add_child(doc_inst)
	doc_inst.owner = hud
	_save_scene(hud, PATH_HUD)


func _build_menu_scene() -> void:
	var menu: MainMenu = MainMenu.new()
	menu.name = "MainMenu"
	_save_scene(menu, PATH_MENU)


func _build_sandbox_scene() -> void:
	var sandbox_script: Script = load("res://features/ui/test/ui_sandbox_test.gd") as Script
	var sandbox: Control = Control.new()
	sandbox.name = "UiSandboxTest"
	sandbox.set_script(sandbox_script)

	var hud_packed: PackedScene = (
		ResourceLoader.load(PATH_HUD, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	)
	var hud_inst: GameHud = hud_packed.instantiate() as GameHud
	hud_inst.name = "GameHud"
	hud_inst.auto_connect_events = false
	sandbox.add_child(hud_inst)
	hud_inst.owner = sandbox
	_save_scene(sandbox, PATH_SANDBOX)


func _save_scene(root: Node, target_path: String) -> void:
	var packed: PackedScene = PackedScene.new()
	var pack_err: Error = packed.pack(root)
	if pack_err != OK:
		push_error("[UI Builder] Error empaquetando %s: %d" % [target_path, pack_err])
		root.queue_free()
		return
	var save_err: Error = ResourceSaver.save(packed, target_path)
	if save_err != OK:
		push_error("[UI Builder] Error guardando %s: %d" % [target_path, save_err])
	else:
		print("[UI Builder] Guardada: %s" % target_path)
	root.queue_free()
