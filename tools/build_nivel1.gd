@tool
extends EditorScript
## Genera res://features/levels/nivel1.tscn.
## 1. El constructor común (level_builder.gd, del que hereda nivel1.gd) crea las
##    piezas desde niveles.json: suelo, zonas, coberturas, marcadores, triggers
##    y muros invisibles.
## 2. Este script les pone texturas y agrega el decorado (tools/nivel1_decor.gd), el
##    jugador en PlayerStart, los botiquines y el HUD.
## Los enemigos y la Docmasita NO se guardan en la escena: los pone nivel1.gd
## al empezar, encima de sus marcadores.
## Uso: abrir este archivo en el editor de Godot y Archivo > Ejecutar (Ctrl+Shift+X).

const JSON_PATH: String = "res://data/levels/niveles.json"
const OUTPUT_SCENE: String = "res://features/levels/nivel1.tscn"
const BUILDER_SCRIPT: String = "res://features/levels/level_builder.gd"
const NIVEL1_SCRIPT: String = "res://features/levels/nivel1.gd"
const PLAYER_SCENE: String = "res://features/player/player.tscn"
const MEDKIT_SCENE: String = "res://features/pickups/pickup.tscn"
const DROP_SPAWNER_SCENE: String = "res://features/pickups/drop_spawner.tscn"
const HUD_SCENE: String = "res://features/ui/hud/hud.tscn"
const BIRDS_SCRIPT: String = "res://features/levels/ambient_birds.gd"
const LANDSCAPE_SCRIPT: String = "res://features/levels/nivel1_landscape.gd"
## Decorado del Nivel 1 (preload por ruta: no depende de la caché de class_name).
const Decor: GDScript = preload("res://tools/nivel1_decor.gd")
const GROUND_COLOR: Color = Color(0.24, 0.44, 0.18)


func _run() -> void:
	var level: Dictionary = _load_level("nivel1")
	if level.is_empty():
		printerr("No se encontró nivel1 en ", JSON_PATH)
		return
	var root: Node3D = _build_pieces("nivel1")
	_skin_level(root, level)
	Decor.add_environment(root)
	Decor.add_road(root, level.get("camino_tierra", []), level.get("ancho_camino", 8.0))
	Decor.add_scenery(root)
	Decor.add_gate(root)
	_add_script_node(root, "Landscape", LANDSCAPE_SCRIPT)
	_add_script_node(root, "AmbientBirds", BIRDS_SCRIPT)
	for medkit in level.get("botiquines", []):
		_add_child_scene(root.get_node(String(medkit["id"])), MEDKIT_SCENE, "Medkit")
	var player: Node3D = _add_child_scene(root, PLAYER_SCENE, "Player")
	if player != null:
		player.position = root.get_node("PlayerStart").position + Vector3.UP * 0.1
	_add_child_scene(root, DROP_SPAWNER_SCENE, "DropSpawner")
	_add_child_scene(root, HUD_SCENE, "GameHud")
	_save(root)


## Agrega un Node3D con un script (el script arma su contenido al jugar).
func _add_script_node(root: Node3D, node_name: String, script_path: String) -> void:
	var node: Node3D = Node3D.new()
	node.name = node_name
	node.set_script(load(script_path))
	root.add_child(node)


## Usa el constructor común para crear las piezas y las pasa a un nodo nuevo
## con nivel1.gd (que no es @tool, así que en el editor no puede construir).
func _build_pieces(level_id: String) -> Node3D:
	var builder: Node3D = Node3D.new()
	builder.set_script(load(BUILDER_SCRIPT))
	builder.level_id = level_id
	builder.build()
	var root: Node3D = Node3D.new()
	root.name = "Nivel1"
	root.set_script(load(NIVEL1_SCRIPT))
	for child: Node in builder.get_children():
		builder.remove_child(child)
		root.add_child(child)
	builder.free()
	return root


func _load_level(level_id: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(JSON_PATH))
	if not parsed is Dictionary:
		return {}
	for level in parsed.get("niveles", []):
		if level.get("id", "") == level_id:
			return level
	return {}


## Cambia el color plano del constructor por texturas (suelo y coberturas)
## y oculta el plano de las zonas.
func _skin_level(root: Node3D, level: Dictionary) -> void:
	var ground: MeshInstance3D = root.get_node("Ground/Visual")
	ground.material_override = Decor.material(GROUND_COLOR, Decor.TEX_ROCK)
	# Las zonas tapan el suelo con un color liso y a 2 cm parpadean: se oculta
	# su plano visible (la colisión sigue) para que se vea el suelo texturizado.
	for zone in level.get("zonas", []):
		root.get_node(String(zone["id"]) + "/Visual").visible = false
	for cover in level.get("coberturas", []):
		var visual: MeshInstance3D = root.get_node(String(cover["id"]) + "/Visual")
		visual.material_override = Decor.cover_material(cover.get("tipo", "caja"))


## Instancia una escena como hija de "parent" (si la escena existe).
func _add_child_scene(parent: Node, scene_path: String, node_name: String) -> Node3D:
	if not ResourceLoader.exists(scene_path):
		return null
	var node: Node = (load(scene_path) as PackedScene).instantiate()
	node.name = node_name
	parent.add_child(node)
	return node as Node3D


## Marca todos los nodos como parte de la escena y la guarda en OUTPUT_SCENE.
func _save(root: Node3D) -> void:
	_set_owner(root, root)
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	ResourceSaver.save(scene, OUTPUT_SCENE)
	root.free()
	EditorInterface.get_resource_filesystem().scan()
	print("Nivel 1 generado en ", OUTPUT_SCENE)


## El owner de los nodos de escenas instanciadas (jugador, HUD, modelos) no se
## cambia: así se guardan como instancia y no copiados nodo por nodo.
func _set_owner(node: Node, root: Node) -> void:
	for child: Node in node.get_children():
		child.owner = root
		if child.scene_file_path == "":
			_set_owner(child, root)
