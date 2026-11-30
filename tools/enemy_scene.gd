class_name EnemyScene
extends RefCounted
## Escena de un enemigo: CharacterBody3D con colisión, Visual y HealthComponent.
## La usa tools/create_enemy_scenes.gd (separada para no pasar de 200 líneas).


# --- Crea una escena de enemigo CharacterBody3D con Visual, CollisionShape3D y HealthComponent ---
static func make(
	scene_path: String,
	script: Script,
	stats_res: Resource,
	hc_script: Script,
	max_hp: int,
	color: Color,
	r: float,
	h: float,
	model_path: String = "",
	anim_lib_path: String = ""
) -> void:
	var root := CharacterBody3D.new()
	root.name = scene_path.get_file().get_basename().capitalize()
	root.collision_layer = 4  # capa enemies (3)
	root.collision_mask = 3  # world (1) + player (2)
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
	var path := scene_path + ".tscn"
	ResourceSaver.save(scene, path)
	print("Creada: ", path)
