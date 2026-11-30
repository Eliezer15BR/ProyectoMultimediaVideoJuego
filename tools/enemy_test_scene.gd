class_name EnemyTestScene
extends RefCounted
## Escena de prueba de un enemigo: suelo, luz, cámara, DummyPlayer y el enemigo.
## La usa tools/create_enemy_scenes.gd (separada para no pasar de 200 líneas).


# --- Crea una escena de prueba con suelo, luz, cámara, DummyPlayer y el enemigo ---
static func make(
	scene_path: String,
	test_script: Script,
	enemy_scene_path: String,
	dummy_script: Script,
	hc_script: Script,
	enemy_node_name: String,
	enemy_pos: Vector3
) -> void:
	var root := Node3D.new()
	root.name = scene_path.get_file().get_basename().capitalize().replace("_", "")
	root.set_script(test_script)

	# Suelo
	var floor_body := StaticBody3D.new()
	floor_body.name = "Floor"
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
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
	dummy.collision_mask = 1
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
	var path := scene_path + ".tscn"
	ResourceSaver.save(scene, path)
	print("Creada: ", path)
