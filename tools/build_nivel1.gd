@tool
extends EditorScript
## Construye la escena completa del Nivel 1 (res://features/levels/nivel1.tscn)
## leyendo las coordenadas oficiales desde res://data/levels/niveles.json
## y aplicando texturas y modelos 3D de assets/inventario_assets/.
## Uso: abrir en Godot y ejecutar con Ctrl+Shift+X (Archivo -> Ejecutar).

const NIVELES_JSON: String = "res://data/levels/niveles.json"
const OUTPUT_SCENE: String = "res://features/levels/nivel1.tscn"
const NIVEL1_SCRIPT: String = "res://features/levels/nivel1.gd"
const PLAYER_SCENE: String = "res://features/player/player.tscn"
const CLUB_SCENE: String = "res://features/enemies/club/club.tscn"
const ARMED_SCENE: String = "res://features/enemies/armed/armed.tscn"
const DOCMASITA_PICKUP_SCENE: String = "res://features/pickups/docmasita_pickup.tscn"
const HUD_SCENE: String = "res://features/ui/hud/hud.tscn"

const TEX_PATH: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/Textures/PathRocks_Diffuse.png"
const TEX_ROCK: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/Textures/Rocks_Diffuse.png"
const TEX_WOOD: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/Textures/Bark_NormalTree.png"

const NATURE_GLTF: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/glTF/"
const CAMP_GLB: String = "res://assets/inventario_assets/nature/survival_camp_pack/Glb/"


func _run() -> void:
	var data: Dictionary = _load_nivel1_data()
	if data.is_empty():
		printerr("No se pudo cargar nivel1 desde ", NIVELES_JSON)
		return

	var root := Node3D.new()
	root.name = "Nivel1"
	root.set_script(load(NIVEL1_SCRIPT))

	_add_environment(root)
	_add_terrain_and_bounds(root, data)
	_add_dirt_road(root, data)
	_add_zone_scenery(root)
	_add_hacienda_gate(root)
	_add_covers(root, data.get("coberturas", []))
	_add_triggers(root, data.get("triggers", []))
	_add_enemies(root, data.get("enemigos", []))
	_add_markers(root, "Pickups", data.get("botiquines", []), Color(0.1, 0.85, 0.25))
	_add_docmasitas(root, data.get("docmasita_candidatos", []))
	_add_player(root, data.get("inicio", [0, 0, 0]))
	_add_hud(root)

	var scene := PackedScene.new()
	scene.pack(root)
	ResourceSaver.save(scene, OUTPUT_SCENE)
	get_editor_interface().get_resource_filesystem().scan()
	print("=== LISTO: Nivel 1 creado en ", OUTPUT_SCENE, " ===")


func _load_nivel1_data() -> Dictionary:
	var file := FileAccess.open(NIVELES_JSON, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return {}
	for lvl in parsed.get("niveles", []):
		if lvl.get("id", "") == "nivel1":
			return lvl
	return {}


func _make_mat(color: Color, tex_path: String = "", triplanar: bool = true) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	if tex_path != "" and ResourceLoader.exists(tex_path):
		mat.albedo_texture = load(tex_path)
		if triplanar:
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3(0.35, 0.35, 0.35)
	return mat


func _add_environment(root: Node3D) -> void:
	var light := DirectionalLight3D.new()
	light.name = "DirectionalLight3D"
	light.rotation_degrees = Vector3(-50.0, 35.0, 0.0)
	light.position = Vector3(0.0, 40.0, -150.0)
	light.shadow_enabled = true
	light.light_energy = 1.2
	root.add_child(light)
	light.owner = root

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	root.add_child(world_env)
	world_env.owner = root


func _add_terrain_and_bounds(root: Node3D, _data: Dictionary) -> void:
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	root.add_child(terrain)
	terrain.owner = root

	# Suelo principal: X [-45, 45] (90m), Z [20, -360] (380m), centro en (0, -0.5, -170)
	var floor_mat := _make_mat(Color(0.24, 0.44, 0.18), TEX_ROCK)
	_create_box_body(root, terrain, "Ground", Vector3(0.0, -0.5, -170.0), Vector3(90.0, 1.0, 380.0), 0.0, floor_mat)

	# Muros invisibles en los bordes
	_create_invisible_wall(root, terrain, "WallWest", Vector3(-45.5, 5.0, -170.0), Vector3(1.0, 10.0, 380.0))
	_create_invisible_wall(root, terrain, "WallEast", Vector3(45.5, 5.0, -170.0), Vector3(1.0, 10.0, 380.0))
	_create_invisible_wall(root, terrain, "WallSouth", Vector3(0.0, 5.0, 20.5), Vector3(92.0, 10.0, 1.0))
	_create_invisible_wall(root, terrain, "WallNorth", Vector3(0.0, 5.0, -360.5), Vector3(92.0, 10.0, 1.0))


func _add_dirt_road(root: Node3D, data: Dictionary) -> void:
	var road_group := Node3D.new()
	road_group.name = "DirtRoad"
	root.add_child(road_group)
	road_group.owner = root

	var points: Array = data.get("camino_tierra", [])
	var width: float = float(data.get("ancho_camino", 8.0))
	var road_mat := _make_mat(Color(0.55, 0.42, 0.28), TEX_PATH)

	for i in range(points.size() - 1):
		var a := Vector3(points[i][0], 0.0, points[i][2])
		var b := Vector3(points[i + 1][0], 0.0, points[i + 1][2])
		var seg_len: float = a.distance_to(b) + 1.5
		var mid: Vector3 = (a + b) * 0.5
		mid.y = 0.015

		var seg := MeshInstance3D.new()
		seg.name = "RoadSeg_%d" % i
		var mesh := BoxMesh.new()
		mesh.size = Vector3(width, 0.03, seg_len)
		mesh.material = road_mat
		seg.mesh = mesh
		seg.position = mid
		seg.rotation.y = atan2(b.x - a.x, b.z - a.z)
		road_group.add_child(seg)
		seg.owner = root


func _add_zone_scenery(root: Node3D) -> void:
	var scenery := Node3D.new()
	scenery.name = "Scenery"
	root.add_child(scenery)
	scenery.owner = root

	# Árboles y arbustos laterales en todo el mapa (X entre ±28 y ±42)
	var tree_files: Array[String] = [
		"CommonTree_1.gltf", "CommonTree_2.gltf", "CommonTree_3.gltf",
		"CommonTree_4.gltf", "CommonTree_5.gltf"
	]
	for idx in range(28):
		var z_pos: float = -10.0 - float(idx) * 12.0
		var side: float = -1.0 if idx % 2 == 0 else 1.0
		var x_pos: float = side * (29.0 + float((idx * 7) % 12))
		var tree_path: String = NATURE_GLTF + tree_files[idx % tree_files.size()]
		_spawn_prop(root, scenery, "Tree_%d" % idx, tree_path, Vector3(x_pos, 0.0, z_pos), Vector3(1.8, 1.8, 1.8), float((idx * 47) % 360))
		if idx % 3 == 0:
			_spawn_prop(root, scenery, "Bush_%d" % idx, NATURE_GLTF + "Bush_Common.gltf", Vector3(-x_pos * 0.85, 0.0, z_pos - 4.0), Vector3(1.5, 1.5, 1.5), float((idx * 29) % 360))

	# Z2 Campamento (-100 a -200): tiendas, fogatas y troncos
	var camp_props := [
		["Tent_1", "Tent wood halve.glb", Vector3(-25.0, 0.0, -135.0), Vector3(2.2, 2.2, 2.2), 35.0],
		["Tent_2", "Tent wood halve.glb", Vector3(28.0, 0.0, -165.0), Vector3(2.2, 2.2, 2.2), -140.0],
		["Bondfire_1", "Bondfire + flame.glb", Vector3(-18.0, 0.0, -142.0), Vector3(1.5, 1.5, 1.5), 0.0],
		["Bondfire_2", "Bondfire + flame.glb", Vector3(22.0, 0.0, -170.0), Vector3(1.5, 1.5, 1.5), 25.0],
		["Log_1", "Tree log 1.glb", Vector3(-20.0, 0.0, -145.0), Vector3(1.5, 1.5, 1.5), 70.0]
	]
	for p in camp_props:
		_spawn_prop(root, scenery, p[0], CAMP_GLB + p[1], p[2], p[3], p[4])

	# Z3 Pueblo (-200 a -290): cabañas simples de madera con colisión
	var wood_mat := _make_mat(Color(0.55, 0.38, 0.22), TEX_WOOD)
	var roof_mat := _make_mat(Color(0.35, 0.20, 0.14), TEX_ROCK)
	var house_positions := [
		Vector3(-28.0, 0.0, -218.0), Vector3(28.0, 0.0, -230.0),
		Vector3(-28.0, 0.0, -262.0), Vector3(28.0, 0.0, -274.0)
	]
	for i in range(house_positions.size()):
		var hp: Vector3 = house_positions[i]
		_create_box_body(root, scenery, "House_%d" % i, hp + Vector3(0.0, 2.0, 0.0), Vector3(7.0, 4.0, 8.0), 0.0, wood_mat)
		_create_box_body(root, scenery, "HouseRoof_%d" % i, hp + Vector3(0.0, 4.3, 0.0), Vector3(8.0, 0.6, 9.0), 0.0, roof_mat)


func _add_hacienda_gate(root: Node3D) -> void:
	var gate := Node3D.new()
	gate.name = "HaciendaGate"
	root.add_child(gate)
	gate.owner = root

	var stone_mat := _make_mat(Color(0.65, 0.62, 0.58), TEX_ROCK)
	var wood_mat := _make_mat(Color(0.45, 0.28, 0.14), TEX_WOOD)
	_create_box_body(root, gate, "PillarLeft", Vector3(-6.0, 3.0, -353.0), Vector3(2.0, 6.0, 2.0), 0.0, stone_mat)
	_create_box_body(root, gate, "PillarRight", Vector3(6.0, 3.0, -353.0), Vector3(2.0, 6.0, 2.0), 0.0, stone_mat)
	_create_box_body(root, gate, "GateBeam", Vector3(0.0, 6.5, -353.0), Vector3(15.0, 1.5, 2.2), 0.0, wood_mat)
	_create_box_body(root, gate, "GateDoor", Vector3(0.0, 2.75, -353.2), Vector3(10.0, 5.5, 0.6), 0.0, wood_mat)


func _add_covers(root: Node3D, covers: Array) -> void:
	var covers_group := Node3D.new()
	covers_group.name = "Covers"
	root.add_child(covers_group)
	covers_group.owner = root

	var rock_mat := _make_mat(Color(0.60, 0.58, 0.55), TEX_ROCK)
	var wood_mat := _make_mat(Color(0.58, 0.40, 0.24), TEX_WOOD)
	var crate_mat := _make_mat(Color(0.70, 0.50, 0.30), TEX_WOOD)

	for c in covers:
		var pos := Vector3(c["pos"][0], float(c["tam"][1]) * 0.5, c["pos"][2])
		var tam := Vector3(c["tam"][0], c["tam"][1], c["tam"][2])
		var rot_y: float = float(c.get("rot_y", 0.0))
		var tipo: String = c.get("tipo", "caja")
		var mat: StandardMaterial3D = rock_mat if tipo == "roca" else (wood_mat if tipo == "madera" else crate_mat)
		_create_box_body(root, covers_group, c["id"], pos, tam, rot_y, mat)


func _add_triggers(root: Node3D, triggers: Array) -> void:
	for t in triggers:
		var area := Area3D.new()
		area.name = t["id"]
		area.position = Vector3(t["pos"][0], float(t["tam"][1]) * 0.5, t["pos"][2])
		area.collision_layer = 32  # capa triggers (6)
		area.collision_mask = 2    # capa player (2)
		root.add_child(area)
		area.owner = root

		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var shape := BoxShape3D.new()
		shape.size = Vector3(t["tam"][0], t["tam"][1], t["tam"][2])
		col.shape = shape
		area.add_child(col)
		col.owner = root


func _add_enemies(root: Node3D, enemies: Array) -> void:
	var enemies_group := Node3D.new()
	enemies_group.name = "Enemies"
	root.add_child(enemies_group)
	enemies_group.owner = root

	var club_packed: PackedScene = load(CLUB_SCENE)
	var armed_packed: PackedScene = load(ARMED_SCENE)

	for e in enemies:
		var pos := Vector3(e["pos"][0], e["pos"][1], e["pos"][2])
		var tipo: String = e.get("tipo", "palo")
		if tipo == "leojobs":
			var marker := Marker3D.new()
			marker.name = e["id"]  # N1_BOSS_LEOJOBS (hijo directo de Nivel1)
			marker.position = pos
			root.add_child(marker)
			marker.owner = root
			continue
		var packed: PackedScene = armed_packed if tipo == "armado" else club_packed
		if packed != null:
			var inst: Node3D = packed.instantiate()
			inst.name = e["id"]
			inst.position = pos
			enemies_group.add_child(inst)
			inst.owner = root


func _add_markers(root: Node3D, group_name: String, items: Array, color: Color) -> void:
	var group := Node3D.new()
	group.name = group_name
	root.add_child(group)
	group.owner = root

	var mat := _make_mat(color)
	for item in items:
		var marker := Marker3D.new()
		marker.name = item["id"]
		marker.position = Vector3(item["pos"][0], item["pos"][1], item["pos"][2])
		group.add_child(marker)
		marker.owner = root

		var vis := MeshInstance3D.new()
		vis.name = "Placeholder"
		var box := BoxMesh.new()
		box.size = Vector3(0.6, 0.6, 0.6)
		box.material = mat
		vis.mesh = box
		vis.position = Vector3(0.0, 0.4, 0.0)
		marker.add_child(vis)
		vis.owner = root


## Instancia docmasita_pickup.tscn en cada posición candidata.
## Si la escena no está disponible, usa el cubo amarillo de placeholder.
func _add_docmasitas(root: Node3D, items: Array) -> void:
	var group := Node3D.new()
	group.name = "DocmasitaCandidates"
	root.add_child(group)
	group.owner = root

	var docmasita_packed: PackedScene = null
	if ResourceLoader.exists(DOCMASITA_PICKUP_SCENE):
		docmasita_packed = load(DOCMASITA_PICKUP_SCENE)

	for item in items:
		var marker := Marker3D.new()
		marker.name = item["id"]
		marker.position = Vector3(item["pos"][0], item["pos"][1], item["pos"][2])
		group.add_child(marker)
		marker.owner = root

		if docmasita_packed != null:
			# Modelo 3D giratorio de Docmasita con lógica de pickup.
			var inst: Node3D = docmasita_packed.instantiate()
			inst.name = "DocmasitaPickup"
			inst.position = Vector3(0.0, 0.9, 0.0)
			marker.add_child(inst)
			inst.owner = root
		else:
			# Fallback: cubo amarillo si la escena no está importada aún.
			var vis := MeshInstance3D.new()
			vis.name = "Placeholder"
			var box := BoxMesh.new()
			box.size = Vector3(0.6, 0.6, 0.6)
			box.material = _make_mat(Color(1.0, 0.8, 0.1))
			vis.mesh = box
			vis.position = Vector3(0.0, 0.4, 0.0)
			marker.add_child(vis)
			vis.owner = root


func _add_player(root: Node3D, inicio: Array) -> void:
	var player_packed: PackedScene = load(PLAYER_SCENE)
	if player_packed == null:
		return
	var player: Node3D = player_packed.instantiate()
	player.name = "Player"
	player.position = Vector3(inicio[0], float(inicio[1]) + 0.1, inicio[2])
	root.add_child(player)
	player.owner = root


func _add_hud(root: Node3D) -> void:
	if not ResourceLoader.exists(HUD_SCENE):
		return
	var hud_packed: PackedScene = load(HUD_SCENE)
	if hud_packed == null:
		return
	var hud: Node = hud_packed.instantiate()
	hud.name = "GameHud"
	root.add_child(hud)
	hud.owner = root


func _create_box_body(root: Node3D, parent: Node3D, node_name: String, pos: Vector3,
		size: Vector3, rot_y_deg: float, mat: StandardMaterial3D) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation_degrees.y = rot_y_deg
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	body.owner = root

	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	col.owner = root

	var vis := MeshInstance3D.new()
	vis.name = "MeshInstance3D"
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	vis.mesh = mesh
	body.add_child(vis)
	vis.owner = root


func _create_invisible_wall(root: Node3D, parent: Node3D, node_name: String, pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	body.owner = root

	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	col.owner = root


func _spawn_prop(root: Node3D, parent: Node3D, node_name: String, scene_path: String,
		pos: Vector3, prop_scale: Vector3, rot_y_deg: float) -> void:
	if not ResourceLoader.exists(scene_path):
		return
	var packed: PackedScene = load(scene_path)
	if packed == null:
		return
	var inst: Node3D = packed.instantiate()
	inst.name = node_name
	inst.position = pos
	inst.scale = prop_scale
	inst.rotation_degrees.y = rot_y_deg
	parent.add_child(inst)
	inst.owner = root
