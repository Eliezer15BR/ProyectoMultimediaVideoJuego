@tool
extends EditorScript
## Crea todas las escenas .tscn de los enemigos de Leonel.
## Uso en Godot 4: abre este script en el editor de scripts
## luego ve a Archivo → Ejecutar (o Ctrl+Shift+X).
## Ejecutar SOLO UNA VEZ; volver a ejecutar sobreescribe las escenas.

const EP := "res://features/enemies/"
const DP := "res://data/enemies/"
const MP := "res://assets/models/"
const AP := "res://assets/animations/libraries/"


func _run() -> void:
	var hc_s := load("res://core/health_component.gd")
	var dp_path := EP + "test_helpers/dummy_player.gd"
	var dp_s: Script = load(dp_path) if ResourceLoader.exists(dp_path) else null

	# --- Escenas de enemigos (solo crea las que existen en la rama actual) ---
	_try_make_enemy(
		"club/club", "club/club.gd", "club.tres", hc_s, 60, Color(0.8, 0.1, 0.1), 0.4, 1.8
	)
	_try_make_enemy(
		"armed/armed", "armed/armed.gd", "armed.tres", hc_s, 60, Color(0.5, 0.0, 0.8), 0.4, 1.8
	)
	_try_make_enemy(
		"leojobs/leojobs",
		"leojobs/leojobs.gd",
		"leojobs.tres",
		hc_s,
		500,
		Color(0.1, 0.1, 0.1),
		0.5,
		2.2,
		MP + "leojobs.glb",
		AP + "leojobs.tres"
	)
	_try_make_enemy(
		"monkey/monkey",
		"monkey/monkey.gd",
		"monkey.tres",
		hc_s,
		60,
		Color(1.0, 0.5, 0.0),
		0.3,
		1.0,
		MP + "monkey.glb",
		AP + "monkey.tres"
	)
	if ResourceLoader.exists(EP + "projectile/projectile.gd"):
		_make_projectile(hc_s)

	# --- Escenas de prueba (esperan que las de enemigos ya existan) ---
	if dp_s != null:
		_try_make_test(
			"club/test/club_test",
			"club/test/club_test.gd",
			EP + "club/club.tscn",
			dp_s,
			hc_s,
			"Club",
			Vector3(0, 0, -15)
		)
		_try_make_test(
			"armed/test/armed_test",
			"armed/test/armed_test.gd",
			EP + "armed/armed.tscn",
			dp_s,
			hc_s,
			"Armed",
			Vector3(0, 0, -10)
		)
		_try_make_test(
			"leojobs/test/leojobs_test",
			"leojobs/test/leojobs_test.gd",
			EP + "leojobs/leojobs.tscn",
			dp_s,
			hc_s,
			"Leojobs",
			Vector3(0, 0, -15)
		)
		_try_make_test(
			"monkey/test/monkey_test",
			"monkey/test/monkey_test.gd",
			EP + "monkey/monkey.tscn",
			dp_s,
			hc_s,
			"Monkey",
			Vector3(0, 0, -12)
		)

	get_editor_interface().get_resource_filesystem().scan()
	print("=== LISTO: escenas creadas en features/enemies/. Verifica en el editor. ===")


func _try_make_enemy(
	rel_path: String,
	gd_rel: String,
	tres_rel: String,
	hc_script: Script,
	max_hp: int,
	color: Color,
	r: float,
	h: float,
	model_path: String = "",
	anim_lib_path: String = ""
) -> void:
	if not ResourceLoader.exists(EP + gd_rel) or not ResourceLoader.exists(DP + tres_rel):
		return
	EnemyScene.make(
		EP + rel_path,
		load(EP + gd_rel),
		load(DP + tres_rel),
		hc_script,
		max_hp,
		color,
		r,
		h,
		model_path,
		anim_lib_path
	)


func _try_make_test(
	rel_path: String,
	test_gd_rel: String,
	enemy_scene_path: String,
	dummy_script: Script,
	hc_script: Script,
	enemy_node_name: String,
	enemy_pos: Vector3
) -> void:
	if not ResourceLoader.exists(EP + test_gd_rel) or not ResourceLoader.exists(enemy_scene_path):
		return
	EnemyTestScene.make(
		EP + rel_path,
		load(EP + test_gd_rel),
		enemy_scene_path,
		dummy_script,
		hc_script,
		enemy_node_name,
		enemy_pos
	)


# --- Crea la escena del proyectil enemigo (Area3D) ---
func _make_projectile(_hc_script: Script) -> void:
	var root := Area3D.new()
	root.name = "Projectile"
	root.collision_layer = 8  # capa enemy_projectiles (4)
	root.collision_mask = 3  # world (1) + player (2)
	root.set_script(load(EP + "projectile/projectile.gd"))

	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var sphere := SphereShape3D.new()
	sphere.radius = 0.1
	col.shape = sphere
	root.add_child(col)
	col.owner = root

	var vis := MeshInstance3D.new()
	vis.name = "Visual"
	var mesh := SphereMesh.new()
	mesh.radius = 0.1
	mesh.height = 0.2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.9, 0.0)
	mesh.material = mat
	vis.mesh = mesh
	root.add_child(vis)
	vis.owner = root

	var scene := PackedScene.new()
	scene.pack(root)
	var path := EP + "projectile/projectile.tscn"
	ResourceSaver.save(scene, path)
	print("Creada: ", path)
