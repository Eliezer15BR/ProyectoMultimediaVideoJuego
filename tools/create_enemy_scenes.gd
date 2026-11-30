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
	_try_make_enemy("club/club",       "club/club.gd",       "club.tres",    hc_s, 60,  Color(0.8, 0.1, 0.1), 0.4, 1.8)
	_try_make_enemy("armed/armed",     "armed/armed.gd",     "armed.tres",   hc_s, 60,  Color(0.5, 0.0, 0.8), 0.4, 1.8)
	_try_make_enemy("leojobs/leojobs", "leojobs/leojobs.gd", "leojobs.tres", hc_s, 500, Color(0.1, 0.1, 0.1), 0.5, 2.2,
		MP + "leojobs.glb", AP + "leojobs.tres")
	_try_make_enemy("monkey/monkey",   "monkey/monkey.gd",   "monkey.tres",  hc_s, 60,  Color(1.0, 0.5, 0.0), 0.3, 1.0,
		MP + "monkey.glb", AP + "monkey.tres")
	if ResourceLoader.exists(EP + "projectile/projectile.gd"):
		_make_projectile(hc_s)

	# --- Escenas de prueba (esperan que las de enemigos ya existan) ---
	if dp_s != null:
		_try_make_test("club/test/club_test",       "club/test/club_test.gd",       EP + "club/club.tscn",       dp_s, hc_s, "Club",    Vector3(0, 0, -15))
		_try_make_test("armed/test/armed_test",     "armed/test/armed_test.gd",     EP + "armed/armed.tscn",     dp_s, hc_s, "Armed",   Vector3(0, 0, -10))
		_try_make_test("leojobs/test/leojobs_test", "leojobs/test/leojobs_test.gd", EP + "leojobs/leojobs.tscn", dp_s, hc_s, "Leojobs", Vector3(0, 0, -15))
		_try_make_test("monkey/test/monkey_test",   "monkey/test/monkey_test.gd",   EP + "monkey/monkey.tscn",   dp_s, hc_s, "Monkey",  Vector3(0, 0, -12))

	get_editor_interface().get_resource_filesystem().scan()
	print("=== LISTO: escenas creadas en features/enemies/. Verifica en el editor. ===")


func _try_make_enemy(rel_path: String, gd_rel: String, tres_rel: String,
		hc_script: Script, max_hp: int, color: Color, r: float, h: float,
		model_path: String = "", anim_lib_path: String = "") -> void:
	if not ResourceLoader.exists(EP + gd_rel) or not ResourceLoader.exists(DP + tres_rel):
		return
	_make_enemy(rel_path, load(EP + gd_rel), load(DP + tres_rel), hc_script, max_hp, color, r, h, model_path, anim_lib_path)


func _try_make_test(rel_path: String, test_gd_rel: String, enemy_scene_path: String,
		dummy_script: Script, hc_script: Script, enemy_node_name: String,
		enemy_pos: Vector3) -> void:
	if not ResourceLoader.exists(EP + test_gd_rel) or not ResourceLoader.exists(enemy_scene_path):
		return
	_make_test(rel_path, load(EP + test_gd_rel), enemy_scene_path, dummy_script, hc_script, enemy_node_name, enemy_pos)


# --- Crea una escena de enemigo CharacterBody3D con Visual, CollisionShape3D y HealthComponent ---
func _make_enemy(rel_path: String, script: Script, stats_res: Resource,
		hc_script: Script, max_hp: int, color: Color, r: float, h: float,
		model_path: String = "", anim_lib_path: String = "") -> void:
	var root := CharacterBody3D.new()
	root.name = rel_path.get_file().get_basename().capitalize()
	root.collision_layer = 4   # capa enemies (3)
	root.collision_mask  = 3   # world (1) + player (2)
	root.set_script(script)
	root.set("stats", stats_res)

	# CollisionShape3D
	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var cap := CapsuleShape3D.new()
	cap.radius = r
	cap.height = h
	col.shape = cap
	col.position = Vector3(0.0, h / 2.0, 0.0)
	root.add_child(col)
	col.owner = root

	# Visual: modelo .glb real si existe, o placeholder de color
	if model_path != "" and ResourceLoader.exists(model_path):
		var model_packed: PackedScene = load(model_path)
		var vis: Node3D = model_packed.instantiate()
		vis.name = "Visual"
		vis.rotation_degrees.y = 180.0
		root.add_child(vis)
		vis.owner = root
		if anim_lib_path != "" and ResourceLoader.exists(anim_lib_path):
			var anim := AnimationPlayer.new()
			anim.name = "AnimationPlayer"
			vis.add_child(anim)
			anim.owner = root
			var lib: AnimationLibrary = load(anim_lib_path)
			anim.add_animation_library("", lib)
			anim.autoplay = "walk"
	else:
		var vis := MeshInstance3D.new()
		vis.name = "Visual"
		var mesh := CapsuleMesh.new()
		mesh.radius = r
		mesh.height = h
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mesh.material = mat
		vis.mesh = mesh
		vis.position = Vector3(0.0, h / 2.0, 0.0)
		root.add_child(vis)
		vis.owner = root

	# HealthComponent
	var hc := Node.new()
	hc.name = "HealthComponent"
	hc.set_script(hc_script)
	hc.set("max_health", max_hp)
	hc.set("max_armor", 0)
	root.add_child(hc)
	hc.owner = root

	var scene := PackedScene.new()
	scene.pack(root)
	var path := EP + rel_path + ".tscn"
	ResourceSaver.save(scene, path)
	print("Creada: ", path)


# --- Crea la escena del proyectil enemigo (Area3D) ---
func _make_projectile(_hc_script: Script) -> void:
	var root := Area3D.new()
	root.name = "Projectile"
	root.collision_layer = 8   # capa enemy_projectiles (4)
	root.collision_mask  = 3   # world (1) + player (2)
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


# --- Crea una escena de prueba con suelo, luz, cámara, DummyPlayer y el enemigo ---
func _make_test(rel_path: String, test_script: Script, enemy_scene_path: String,
		dummy_script: Script, hc_script: Script, enemy_node_name: String,
		enemy_pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = rel_path.get_file().get_basename().capitalize().replace("_", "")
	root.set_script(test_script)

	# Suelo
	var floor_body := StaticBody3D.new()
	floor_body.name = "Floor"
	floor_body.collision_layer = 1
	floor_body.collision_mask  = 0
	root.add_child(floor_body)
	floor_body.owner = root
	var floor_col := CollisionShape3D.new()
	floor_col.name = "CollisionShape3D"
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(80.0, 1.0, 80.0)
	floor_col.shape = box_shape
	floor_col.position = Vector3(0.0, -0.5, 0.0)
	floor_body.add_child(floor_col)
	floor_col.owner = root
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = "MeshInstance3D"
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(80.0, 1.0, 80.0)
	floor_mesh.mesh = box_mesh
	floor_mesh.position = Vector3(0.0, -0.5, 0.0)
	floor_body.add_child(floor_mesh)
	floor_mesh.owner = root

	# Luz
	var light := DirectionalLight3D.new()
	light.name = "DirectionalLight3D"
	light.rotation_degrees = Vector3(-45.0, 30.0, 0.0)
	light.position = Vector3(0.0, 10.0, 0.0)
	root.add_child(light)
	light.owner = root

	# Cámara
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.position = Vector3(0.0, 8.0, 14.0)
	cam.rotation_degrees = Vector3(-25.0, 0.0, 0.0)
	root.add_child(cam)
	cam.owner = root

	# DummyPlayer (blanco fijo en grupo "player")
	var dummy := StaticBody3D.new()
	dummy.name = "DummyPlayer"
	dummy.set_script(dummy_script)
	dummy.collision_layer = 2
	dummy.collision_mask  = 1
	root.add_child(dummy)
	dummy.owner = root
	var dummy_col := CollisionShape3D.new()
	dummy_col.name = "CollisionShape3D"
	var dummy_cap := CapsuleShape3D.new()
	dummy_cap.radius = 0.4
	dummy_cap.height = 1.8
	dummy_col.shape = dummy_cap
	dummy_col.position = Vector3(0.0, 0.9, 0.0)
	dummy.add_child(dummy_col)
	dummy_col.owner = root
	var dummy_vis := MeshInstance3D.new()
	dummy_vis.name = "Visual"
	var dummy_mesh := CapsuleMesh.new()
	dummy_mesh.radius = 0.4
	dummy_mesh.height = 1.8
	var dummy_mat := StandardMaterial3D.new()
	dummy_mat.albedo_color = Color(0.2, 0.4, 1.0)
	dummy_mesh.material = dummy_mat
	dummy_vis.mesh = dummy_mesh
	dummy_vis.position = Vector3(0.0, 0.9, 0.0)
	dummy.add_child(dummy_vis)
	dummy_vis.owner = root
	var dummy_hc := Node.new()
	dummy_hc.name = "HealthComponent"
	dummy_hc.set_script(hc_script)
	dummy_hc.set("max_health", 100)
	dummy_hc.set("max_armor", 0)
	dummy.add_child(dummy_hc)
	dummy_hc.owner = root

	# Enemigo (instancia de su propia escena)
	var enemy_packed: PackedScene = load(enemy_scene_path)
	if enemy_packed != null:
		var enemy := enemy_packed.instantiate()
		enemy.name = enemy_node_name
		enemy.position = enemy_pos
		root.add_child(enemy)
		enemy.owner = root

	var scene := PackedScene.new()
	scene.pack(root)
	var path := EP + rel_path + ".tscn"
	ResourceSaver.save(scene, path)
	print("Creada: ", path)
