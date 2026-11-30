@tool
extends EditorScript
## Genera res://features/levels/nivel2.tscn.
## 1. El constructor común (level_builder.gd) crea las piezas exactas desde niveles.json.
## 2. Aplica texturas, iluminación de atardecer y perímetro (tools/nivel2_decor.gd).
## 3. Instancia los 3 botiquines, DropSpawner, Player y GameHud (ChuChus aparece desde nivel2.gd).
## Uso: abrir este archivo en Godot y Archivo > Ejecutar (Ctrl+Shift+X).

const JSON_PATH: String = "res://data/levels/niveles.json"
const OUTPUT_SCENE: String = "res://features/levels/nivel2.tscn"
const BUILDER_SCRIPT: String = "res://features/levels/level_builder.gd"
const NIVEL2_SCRIPT: String = "res://features/levels/nivel2.gd"
const PLAYER_SCENE: String = "res://features/player/player.tscn"
const MEDKIT_SCENE: String = "res://features/pickups/pickup.tscn"
const DROPS_SCENE: String = "res://features/pickups/drop_spawner.tscn"
const HUD_SCENE: String = "res://features/ui/hud/hud.tscn"
const DECOR: GDScript = preload("res://tools/nivel2_decor.gd")
const PROPS: GDScript = preload("res://tools/nivel2_props.gd")


func _run() -> void:
	var level: Dictionary = _load_level("nivel2")
	if level.is_empty():
		printerr("No se encontró nivel2 en ", JSON_PATH)
		return
	var root: Node3D = _build_pieces("nivel2")
	DECOR.skin_level(root, level)
	DECOR.add_environment(root)
	DECOR.add_ground_details(root)
	DECOR.add_perimeter(root)
	PROPS.add_all(root)
	for medkit: Dictionary in level.get("botiquines", []):
		_add_child_scene(root.get_node(String(medkit["id"])), MEDKIT_SCENE, "Medkit")
	_add_child_scene(root, DROPS_SCENE, "DropSpawner")
	var player: Node3D = _add_child_scene(root, PLAYER_SCENE, "Player")
	if player != null:
		player.position = root.get_node("PlayerStart").position + Vector3.UP * 0.1
	_add_child_scene(root, HUD_SCENE, "GameHud")
	_save(root)


func _build_pieces(level_id: String) -> Node3D:
	var builder: Node3D = Node3D.new()
	builder.set_script(load(BUILDER_SCRIPT))
	builder.level_id = level_id
	builder.build()
	var root: Node3D = Node3D.new()
	root.name = "Nivel2"
	root.set_script(load(NIVEL2_SCRIPT))
	for child: Node in builder.get_children():
		builder.remove_child(child)
		root.add_child(child)
	builder.free()
	return root


func _load_level(level_id: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	if not parsed is Dictionary:
		return {}
	for level: Dictionary in parsed.get("niveles", []):
		if level.get("id", "") == level_id:
			return level
	return {}


func _add_child_scene(parent: Node, scene_path: String, node_name: String) -> Node3D:
	if not ResourceLoader.exists(scene_path):
		return null
	var node: Node = (load(scene_path) as PackedScene).instantiate()
	node.name = node_name
	parent.add_child(node)
	return node as Node3D


func _save(root: Node3D) -> void:
	_set_owner(root, root)
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	ResourceSaver.save(scene, OUTPUT_SCENE)
	root.free()
	EditorInterface.get_resource_filesystem().scan()
	print("Nivel 2 generado en ", OUTPUT_SCENE)


func _set_owner(node: Node, root: Node) -> void:
	for child: Node in node.get_children():
		child.owner = root
		if child.scene_file_path == "":
			_set_owner(child, root)
