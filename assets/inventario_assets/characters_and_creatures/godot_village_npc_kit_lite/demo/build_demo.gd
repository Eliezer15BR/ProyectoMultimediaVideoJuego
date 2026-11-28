extends SceneTree
## Builds res://demo/lite_demo.tscn (small clearing, baked navmesh, 4 wandering villagers).
##   godot --headless --path . -s res://demo/build_demo.gd

const OUT := "res://demo/lite_demo.tscn"
var vroot: Node3D
var region: NavigationRegion3D
var _done := false


func _process(_d: float) -> bool:
	if _done:
		return true
	_done = true
	_build()
	return true


func _scene(parent: Node, n: String, pos: Vector3, rot: float, s: float = 1.0) -> Node3D:
	var x: Node3D = (load("res://demo/village/%s.gltf" % n) as PackedScene).instantiate()
	x.position = pos
	x.rotation.y = deg_to_rad(rot)
	x.scale = Vector3.ONE * s
	parent.add_child(x)
	return x


func _solid(n: String, pos: Vector3, rot: float, s: float, radius: float) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	region.add_child(body)
	_scene(body, n, Vector3.ZERO, rot, s)
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radius
	sh.height = 2.0
	cs.shape = sh
	cs.position.y = 1.0
	body.add_child(cs)


func _build() -> void:
	vroot = Node3D.new()
	vroot.name = "LiteDemo"
	get_root().add_child(vroot)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.36, 0.55, 0.82)
	psm.sky_horizon_color = Color(0.75, 0.8, 0.85)
	psm.ground_horizon_color = Color(0.6, 0.62, 0.55)
	psm.ground_bottom_color = Color(0.3, 0.33, 0.25)
	sky.sky_material = psm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.45
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 0.85
	e.ssao_enabled = true
	env.environment = e
	env.name = "WorldEnvironment"
	vroot.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation = Vector3(deg_to_rad(-48), deg_to_rad(-35), 0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	vroot.add_child(sun)

	region = NavigationRegion3D.new()
	region.name = "NavigationRegion3D"
	var nm := NavigationMesh.new()
	nm.agent_radius = 0.5
	nm.agent_height = 2.0
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	region.navigation_mesh = nm
	vroot.add_child(region)

	var ground := StaticBody3D.new()
	ground.name = "Ground"
	ground.position.y = -0.5
	region.add_child(ground)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(40, 1, 40)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.31, 0.44, 0.2)
	mat.roughness = 0.95
	bm.material = mat
	mi.mesh = bm
	ground.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = bm.size
	cs.shape = bs
	ground.add_child(cs)

	# A small clearing ringed by trees.
	for i in 14:
		var a := TAU * i / 14.0
		var r := 11.0 + (i % 3) * 1.5
		if sin(a) > 0.55:
			continue  # keep the camera side open
		_solid(["CommonTree_1", "Pine_2", "CommonTree_3"][i % 3], Vector3(cos(a) * r, 0, sin(a) * r), i * 47.0, 1.0, 0.4)
	_solid("Rock_Medium_1", Vector3(3, 0, -3), 30, 1.0, 0.8)
	_solid("Barrel", Vector3(-3.5, 0, 2.5), 0, 1.0, 0.45)
	_solid("Crate_Wooden", Vector3(-4.3, 0, 2.0), 20, 1.0, 0.55)
	_solid("Bench", Vector3(1.5, 0, 4.0), 160, 1.0, 0.7)
	_scene(region, "Bucket_Wooden_1", Vector3(-3.0, 0, 3.2), 0)
	var deco := [["Bush_Common_Flowers", Vector3(6, 0, 2)], ["Bush_Common_Flowers", Vector3(-6, 0, -4)],
		["Flower_3_Group", Vector3(2, 0, -6)], ["Flower_3_Group", Vector3(-2, 0, 6.5)],
		["Grass_Common_Short", Vector3(4, 0, 5)], ["Grass_Common_Short", Vector3(-5, 0, -1)],
		["Grass_Common_Short", Vector3(0, 0, -4)], ["Grass_Common_Short", Vector3(7, 0, -5)]]
	for d in deco:
		_scene(vroot, d[0], d[1], d[1].x * 40.0)

	region.bake_navigation_mesh(false)
	print("navmesh polys: ", region.navigation_mesh.get_polygon_count())
	get_root().remove_child(vroot)

	var npcs := Node3D.new()
	npcs.name = "Villagers"
	vroot.add_child(npcs)
	var spawn := [Vector3(0, 0, 0), Vector3(3, 0, 2), Vector3(-2, 0, -2), Vector3(-1, 0, 3)]
	for i in spawn.size():
		var v: Node3D = (load("res://addons/village_npc_kit_lite/villager_lite.tscn") as PackedScene).instantiate()
		v.name = "Villager%d" % (i + 1)
		v.position = spawn[i]
		v.set("character_scene", load("res://demo/characters/villager_m1.gltf"))
		v.set("wander_radius", 7.0)
		v.set("random_seed", 11 + i * 7)
		v.set("hair_color", [Color(0.32, 0.2, 0.11), Color(0.12, 0.09, 0.07), Color(0.62, 0.42, 0.2), Color(0.45, 0.16, 0.08)][i])
		npcs.add_child(v)

	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.fov = 50
	vroot.add_child(cam)
	cam.position = Vector3(0, 7, 13)
	cam.rotation = Vector3(deg_to_rad(-26), 0, 0)
	var lbl := Label.new()
	lbl.name = "Hint"
	lbl.position = Vector2(12, 8)
	lbl.text = "Village NPC Kit Lite: idle + wander.  Full kit (work, talk, sit, flee, cower): dangalg.itch.io/village-npc-kit"
	vroot.add_child(lbl)

	_own(vroot, vroot)
	var ps := PackedScene.new()
	print("pack: ", ps.pack(vroot), "  save: ", ResourceSaver.save(ps, OUT))
	vroot.free()
	quit()


func _own(n: Node, owner_node: Node) -> void:
	for c in n.get_children():
		c.owner = owner_node
		if c.scene_file_path == "":
			_own(c, owner_node)
