extends Node3D
## Paisaje exterior, rejas de hacienda, vegetación densa y montañas low-poly
## alrededor del Nivel 1 (mismo estilo visual que el Nivel 2).

const NATURE: String = "res://assets/inventario_assets/nature/stylized_nature_megakit/"
const TEX_ROCK: String = NATURE + "Textures/Rocks_Diffuse.png"
const TEX_WOOD: String = NATURE + "Textures/Bark_NormalTree.png"
const TREES: Array[String] = [
	"CommonTree_1.gltf",
	"CommonTree_2.gltf",
	"CommonTree_3.gltf",
	"CommonTree_4.gltf",
	"CommonTree_5.gltf",
	"GiantPine_1.gltf",
	"GiantPine_2.gltf",
	"GiantPine_3.gltf",
]
const BUSH: String = NATURE + "glTF/Bush_Common.gltf"
const CARS_DIR: String = "res://assets/inventario_assets/vehicles/Cars/Awbmecreations/Models/"

var _rock_mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D


func _ready() -> void:
	_rock_mat = _mat(Color(0.58, 0.54, 0.48), TEX_ROCK, 0.35)
	_wood_mat = _mat(Color(0.46, 0.28, 0.15), TEX_WOOD, 0.35)
	_add_outer_ground()
	_add_perimeter_fences()
	_add_dense_vegetation()
	_add_roadside_trees_and_bushes()
	_add_camp_and_town_vehicles()
	_add_chapare_mountains()


func _mat(color: Color, tex: String, uv_scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.92
	if ResourceLoader.exists(tex):
		m.albedo_texture = load(tex)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * uv_scale
	return m


func _add_outer_ground() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(420.0, 0.1, 640.0)
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = Vector3(0.0, -0.15, -175.0)
	inst.material_override = _mat(Color(0.18, 0.32, 0.15), TEX_ROCK, 0.10)
	add_child(inst)


## Cercas de piedra y madera rodeando los 4 bordes del mapa (X=±45.2, Z=15.2/-365.2).
func _add_perimeter_fences() -> void:
	_fence_line(Vector3(-45.2, 0.0, -365.0), Vector3.BACK, 380.0)
	_fence_line(Vector3(45.2, 0.0, -365.0), Vector3.BACK, 380.0)
	_fence_line(Vector3(-45.0, 0.0, 15.2), Vector3.RIGHT, 90.0)
	_fence_line(Vector3(-45.0, 0.0, -365.2), Vector3.RIGHT, 90.0)


func _fence_line(start: Vector3, axis: Vector3, length: float) -> void:
	var steps: int = int(length / 10.0) + 1
	for i: int in steps:
		var p: Vector3 = start + axis * minf(float(i) * 10.0, length)
		_box(p + Vector3(0.0, 1.3, 0.0), Vector3(0.8, 2.6, 0.8), _rock_mat)
	var mid: Vector3 = start + axis * (length * 0.5)
	var sz: Vector3 = (
		Vector3(length, 0.28, 0.25) if axis == Vector3.RIGHT else Vector3(0.25, 0.28, length)
	)
	_box(mid + Vector3(0.0, 0.9, 0.0), sz, _wood_mat)
	_box(mid + Vector3(0.0, 1.85, 0.0), sz, _wood_mat)


## Densa selva interior (arbustos/árboles laterales) y doble anillo exterior.
func _add_dense_vegetation() -> void:
	var tree_scenes: Array[PackedScene] = []
	for f: String in TREES:
		var path: String = NATURE + "glTF/" + f
		if ResourceLoader.exists(path):
			tree_scenes.append(load(path) as PackedScene)
	var bush_scene: PackedScene = load(BUSH) as PackedScene if ResourceLoader.exists(BUSH) else null
	if tree_scenes.is_empty():
		return
	# Anillo interno: X 26–38, cada 3.8 m a lo largo de los 380 m del nivel
	for i: int in 100:
		var z: float = 12.0 - float(i) * 3.8
		for side: float in [-1.0, 1.0]:
			# Anillo 1 (cerca del camino)
			var x_inner: float = side * (27.0 + float((i * 7) % 11))
			_spawn(tree_scenes[i % tree_scenes.size()], Vector3(x_inner, 0.0, z),
				2.0 + float(i % 4) * 0.3, float((i * 47) % 360))
			# Anillo 2 (a mitad)
			var x_mid: float = side * (40.0 + float((i * 11) % 12))
			_spawn(tree_scenes[(i + 1) % tree_scenes.size()], Vector3(x_mid, 0.0, z - 1.8),
				2.4 + float(i % 3) * 0.4, float((i * 73) % 360))
			# Anillo 3 (exterior profundo)
			var x_outer: float = side * (55.0 + float((i * 13) % 18))
			_spawn(tree_scenes[(i + 2) % tree_scenes.size()], Vector3(x_outer, 0.0, z - 3.5),
				2.8 + float(i % 4) * 0.45, float((i * 59) % 360))
			# Arbustos entre anillos
			if bush_scene != null:
				var bx1: float = side * (22.0 + float((i * 5) % 14))
				_spawn(bush_scene, Vector3(bx1, 0.0, z - 0.9), 1.5 + float(i % 2) * 0.4, float((i * 31) % 360))
				var bx2: float = side * (33.0 + float((i * 9) % 10))
				_spawn(bush_scene, Vector3(bx2, 0.0, z - 2.2), 1.3 + float(i % 3) * 0.3, float((i * 43) % 360))


## Árboles con colisión sólida junto/en el camino y montones de arbustos.
func _add_roadside_trees_and_bushes() -> void:
	var tree_scenes: Array[PackedScene] = []
	for f: String in TREES:
		var path: String = NATURE + "glTF/" + f
		if ResourceLoader.exists(path):
			tree_scenes.append(load(path) as PackedScene)
	var bush_scene: PackedScene = load(BUSH) as PackedScene if ResourceLoader.exists(BUSH) else null
	if tree_scenes.is_empty():
		return
	var road_trees: Array[Vector3] = [
		Vector3(-9.5, 0, -22),  Vector3(10.5, 0, -34),  Vector3(-7.5, 0, -52),
		Vector3(8.0,  0, -68),  Vector3(-11.0, 0, -88), Vector3(7.0,  0, -104),
		Vector3(-8.5, 0, -126), Vector3(11.5, 0, -142), Vector3(-7.0, 0, -162),
		Vector3(9.0,  0, -184), Vector3(-10.5, 0, -204),Vector3(7.5,  0, -224),
		Vector3(-8.0, 0, -246), Vector3(10.5, 0, -268), Vector3(-9.0, 0, -288),
		Vector3(8.5,  0, -308), Vector3(-11.0, 0, -328),Vector3(11.0, 0, -338),
		# Segunda ola — más árboles sobre los caminos para sensación de selva
		Vector3(-6.5, 0, -15),  Vector3(12.0, 0, -44),  Vector3(-10.0, 0, -62),
		Vector3(6.5,  0, -78),  Vector3(-12.0, 0, -98), Vector3(9.5,  0, -116),
		Vector3(-7.0, 0, -136), Vector3(10.0, 0, -154), Vector3(-9.5, 0, -172),
		Vector3(7.0,  0, -194), Vector3(-8.5, 0, -214), Vector3(11.0, 0, -234),
		Vector3(-9.0, 0, -256), Vector3(8.0,  0, -278), Vector3(-10.0, 0, -298),
		Vector3(9.5,  0, -318), Vector3(-7.5, 0, -342), Vector3(12.5, 0, -352),
	]
	for i: int in road_trees.size():
		var p: Vector3 = road_trees[i]
		_spawn_solid_tree(tree_scenes[i % tree_scenes.size()], p, 1.55 + float(i % 3) * 0.25, float((i * 53) % 360))
		if bush_scene != null:
			_spawn(bush_scene, p + Vector3(1.6 if p.x < 0 else -1.6, 0, 1.2), 1.35, float(i * 37))
	if bush_scene != null:
		for j: int in 65:
			var bz: float = -8.0 - float(j) * 5.2
			var side: float = -1.0 if j % 2 == 0 else 1.0
			var bx: float = side * (9.5 + float((j * 9) % 24))
			_spawn(bush_scene, Vector3(bx, 0, bz), 1.2 + float(j % 3) * 0.35, float((j * 61) % 360))


func _spawn_solid_tree(scene: PackedScene, pos: Vector3, s: float, rot_y: float) -> void:
	_spawn(scene, pos, s, rot_y)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0.0, 2.2, 0.0)
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.55
	cyl.height = 4.4
	col.shape = cyl
	body.add_child(col)
	add_child(body)


## Autos y camionetas con colisión sólida en los campamentos (Z2) y el pueblo (Z3).
func _add_camp_and_town_vehicles() -> void:
	var placements: Array[Array] = [
		# Campamentos (Z2: -130 a -178) — visibles junto al camino y carpas
		["Military Vehicle_3.glb", Vector3(-9.5, 0.0, -136.0),  28.0],
		["Pick Up_11.glb",         Vector3(10.5, 0.0, -154.0), -145.0],
		["N Van_10.glb",           Vector3(-11.0, 0.0, -170.0), 110.0],
		# Pueblo (Z3: -212 a -278) — visibles junto al camino y cabañas
		["Police Car N_4.glb",     Vector3(-9.5, 0.0, -218.0),  18.0],
		["Hatchback Car_15.glb",   Vector3(10.0, 0.0, -236.0), -165.0],
		["Pick Up_11.glb",         Vector3(-10.5, 0.0, -254.0), -25.0],
		["Classic Car_9.glb",      Vector3(9.5, 0.0, -270.0),  155.0],
	]
	for item: Array in placements:
		var path: String = CARS_DIR + String(item[0])
		if not ResourceLoader.exists(path):
			continue
		var scene: PackedScene = load(path) as PackedScene
		if scene != null:
			_spawn_solid_vehicle(scene, item[1], item[2])


func _spawn_solid_vehicle(scene: PackedScene, pos: Vector3, rot_y: float) -> void:
	var inst := scene.instantiate() as Node3D
	if inst == null:
		return
	var raw_aabb: AABB = _compute_mesh_aabb(inst, Transform3D.IDENTITY)
	var max_horiz: float = maxf(raw_aabb.size.x, raw_aabb.size.z)
	var target_len: float = 4.6
	var s: float = target_len / max_horiz if max_horiz > 0.01 else 1.0
	var scaled_size: Vector3 = raw_aabb.size * s
	var bottom_y: float = raw_aabb.position.y * s
	var center_xz: Vector2 = Vector2(
		(raw_aabb.position.x + raw_aabb.size.x * 0.5) * s,
		(raw_aabb.position.z + raw_aabb.size.z * 0.5) * s
	)

	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees.y = rot_y
	body.collision_layer = 1
	body.collision_mask = 0

	# Envolver inst en Visual para preservar la escala interna del GLB.
	var visual := Node3D.new()
	visual.scale = Vector3.ONE * s
	visual.position = Vector3(-center_xz.x, -bottom_y, -center_xz.y)
	visual.add_child(inst)
	body.add_child(visual)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(
		maxf(scaled_size.x, 1.8),
		maxf(scaled_size.y, 1.5),
		maxf(scaled_size.z, 1.8)
	)
	col.shape = box
	col.position = Vector3(0.0, box.size.y * 0.5, 0.0)
	body.add_child(col)
	add_child(body)


func _compute_mesh_aabb(node: Node, parent_xform: Transform3D) -> AABB:
	var xform: Transform3D = parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	var result := AABB()
	var has_aabb := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			result = xform * mi.mesh.get_aabb()
			has_aabb = true
	for child: Node in node.get_children():
		var sub: AABB = _compute_mesh_aabb(child, xform)
		if sub.size != Vector3.ZERO:
			result = result.merge(sub) if has_aabb else sub
			has_aabb = true
	return result


## Anillo de montañas low-poly facetadas alrededor del valle del Chapare.
func _add_chapare_mountains() -> void:
	var near_mat := _mat(Color(0.18, 0.32, 0.17), TEX_ROCK, 0.06)
	var far_mat := _mat(Color(0.24, 0.32, 0.27), TEX_ROCK, 0.04)
	_mountain_ring(28, 105.0, 210.0, 22.0, 40.0, near_mat)
	_mountain_ring(30, 145.0, 260.0, 36.0, 62.0, far_mat)


func _mountain_ring(
	count: int, rx: float, rz: float, min_h: float, max_h: float, mat: StandardMaterial3D
) -> void:
	for i: int in count:
		var ang: float = (float(i) / float(count)) * TAU + float(i % 2) * 0.1
		var h: float = lerpf(min_h, max_h, float((i * 5) % 7) / 6.0)
		var base_r: float = h * 1.15
		var mesh := CylinderMesh.new()
		mesh.top_radius = base_r * 0.16
		mesh.bottom_radius = base_r
		mesh.height = h
		mesh.radial_segments = 6 + (i % 2)
		mesh.rings = 1
		var peak := MeshInstance3D.new()
		peak.mesh = mesh
		peak.position = Vector3(cos(ang) * rx, h * 0.45, -175.0 + sin(ang) * rz)
		peak.rotation_degrees.y = float((i * 43) % 360)
		peak.material_override = mat
		add_child(peak)


func _box(pos: Vector3, size: Vector3, mat: StandardMaterial3D) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	add_child(inst)


func _spawn(scene: PackedScene, pos: Vector3, s: float, rot_y: float) -> void:
	var inst := scene.instantiate() as Node3D
	inst.position = pos
	inst.scale = Vector3.ONE * s
	inst.rotation_degrees.y = rot_y
	add_child(inst)
