extends SceneTree
## Genera res://features/weapons/rifle_model.tscn: el modelo M4A1 del fusil
## colocado para ir dentro de la mano derecha de Eliseo (BoneAttachment3D).
## También quita el placeholder "Visual" (cubo) de rifle.tscn y melee.tscn.
## Uso: godot --headless --editor --path . -s tools/build_rifle_model.gd
## (con --editor, para que Godot conozca los autoloads y no rompa rifle.gd).

const M4A1_PATH: String = "res://assets/inventario_assets/weapons/firearms/M4A1.fbx"
const OUTPUT_SCENE: String = "res://features/weapons/rifle_model.tscn"
const SCENES_WITHOUT_PLACEHOLDER: Array[String] = [
	"res://features/weapons/rifle.tscn",
	"res://features/weapons/melee.tscn",
]
## Posición, giro y escala del M4A1 respecto al hueso de la mano.
## Calculado con la pose "shoot": el cañón mira al frente y mide unos 0,8 m.
## Después se puede retocar a ojo en el Inspector de rifle_model.tscn.
const GRIP: Transform3D = Transform3D(
	Vector3(1.063345, 4.168429, 0.510544),
	Vector3(2.853977, -0.330923, -3.242294),
	Vector3(-3.080791, 1.132187, -2.827372),
	Vector3(0.081261, 0.688046, -5.786926)
)


func _init() -> void:
	_build_rifle_model()
	for path: String in SCENES_WITHOUT_PLACEHOLDER:
		_remove_visual(path)
	quit()


func _build_rifle_model() -> void:
	var root: Node3D = Node3D.new()
	root.name = "RifleModel"
	var model: Node3D = (load(M4A1_PATH) as PackedScene).instantiate()
	model.name = "Visual"
	model.transform = GRIP
	root.add_child(model)
	model.owner = root
	_save(root, OUTPUT_SCENE)


func _remove_visual(path: String) -> void:
	var root: Node = (load(path) as PackedScene).instantiate()
	var visual: Node = root.get_node_or_null("Visual")
	if visual != null:
		root.remove_child(visual)
		visual.free()
	_save(root, path)


func _save(root: Node, path: String) -> void:
	var scene: PackedScene = PackedScene.new()
	scene.pack(root)
	ResourceSaver.save(scene, path)
	root.free()
	print("Guardado: ", path)
