extends Node3D
## Constructor de niveles a partir de data/levels/niveles.json.
## Lee un nivel del JSON y genera suelo/zonas, coberturas, Marker3D por spawn
## (enemigos, botiquines, Docmasita) con su ID como nombre, y triggers.
## Si la escena ya tiene esos nodos guardados, la escena manda y no se regenera.

const JSON_PATH: String = "res://data/levels/niveles.json"

@export var level_id: String = "nivel1"


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Si la escena ya trae nodos generados, no sobrescribimos.
	if has_node("N1_Z1") or has_node("N2_Z1"):
		return
	build()


## Construye el nivel indicado en level_id.
func build() -> void:
	var data: Dictionary = _load_json()
	var nivel: Dictionary = _find_level(data, level_id)
	if nivel.is_empty():
		push_error("Nivel no encontrado en JSON: " + level_id)
		return

	_build_zonas(nivel)
	_build_coberturas(nivel)
	_build_spawns(nivel)
	_build_triggers(nivel)
	_build_limites(nivel)


func _load_json() -> Dictionary:
	var file: FileAccess = FileAccess.open(JSON_PATH, FileAccess.READ)
	if file == null:
		push_error("No se pudo abrir " + JSON_PATH)
		return {}
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("JSON inválido")
		return {}
	return parsed


func _find_level(data: Dictionary, id: String) -> Dictionary:
	for n in data.get("niveles", []):
		if n.get("id", "") == id:
			return n
	return {}


func _to_vec3(arr: Array) -> Vector3:
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


func _build_zonas(nivel: Dictionary) -> void:
	for z in nivel.get("zonas", []):
		var id: String = z.get("id", "")
		if has_node(id):
			continue
		var zona: MeshInstance3D = MeshInstance3D.new()
		zona.name = id
		var mesh: PlaneMesh = PlaneMesh.new()
		var tam: Array = z.get("tam", [10, 10])
		mesh.size = Vector2(float(tam[0]), float(tam[1]))
		zona.mesh = mesh
		zona.position = _to_vec3(z.get("centro", [0, 0, 0]))
		add_child(zona)


func _build_coberturas(nivel: Dictionary) -> void:
	for c in nivel.get("coberturas", []):
		var id: String = c.get("id", "")
		if has_node(id):
			continue
		var body: StaticBody3D = StaticBody3D.new()
		body.name = id
		var shape_node: CollisionShape3D = CollisionShape3D.new()
		var box: BoxShape3D = BoxShape3D.new()
		var tam: Array = c.get("tam", [1, 1, 1])
		box.size = Vector3(float(tam[0]), float(tam[1]), float(tam[2]))
		shape_node.shape = box
		body.add_child(shape_node)
		body.position = _to_vec3(c.get("pos", [0, 0, 0]))
		body.rotation_degrees.y = float(c.get("rot_y", 0))
		add_child(body)


func _build_spawns(nivel: Dictionary) -> void:
	# Enemigos (y refuerzos de nivel 2) y jefe.
	for e in nivel.get("enemigos", []):
		var id: String = e.get("id", "")
		if has_node(id):
			continue
		var m: Marker3D = Marker3D.new()
		m.name = id
		m.position = _to_vec3(e.get("pos", [0, 0, 0]))
		add_child(m)
	for r in nivel.get("refuerzos_fase2", []):
		var id: String = r.get("id", "")
		if has_node(id):
			continue
		var m: Marker3D = Marker3D.new()
		m.name = id
		m.position = _to_vec3(r.get("pos", [0, 0, 0]))
		add_child(m)
	# Botiquines.
	for b in nivel.get("botiquines", []):
		var id: String = b.get("id", "")
		if has_node(id):
			continue
		var m: Marker3D = Marker3D.new()
		m.name = id
		m.position = _to_vec3(b.get("pos", [0, 0, 0]))
		add_child(m)
	# Docmasita: candidatos.
	for d in nivel.get("docmasita_candidatos", []):
		var id: String = d.get("id", "")
		if has_node(id):
			continue
		var m: Marker3D = Marker3D.new()
		m.name = id
		m.position = _to_vec3(d.get("pos", [0, 0, 0]))
		add_child(m)
	# Decorado (helicoptero, cajas de planta) como Marker3D de referencia.
	for dec in nivel.get("decorado", []):
		var id: String = dec.get("id", "")
		if has_node(id):
			continue
		var m: Marker3D = Marker3D.new()
		m.name = id
		m.position = _to_vec3(dec.get("pos", [0, 0, 0]))
		add_child(m)


func _build_triggers(nivel: Dictionary) -> void:
	for t in nivel.get("triggers", []):
		var id: String = t.get("id", "")
		if has_node(id):
			continue
		var area: Area3D = Area3D.new()
		area.name = id
		var shape_node: CollisionShape3D = CollisionShape3D.new()
		var box: BoxShape3D = BoxShape3D.new()
		var tam: Array = t.get("tam", [1, 1, 1])
		box.size = Vector3(float(tam[0]), float(tam[1]), float(tam[2]))
		shape_node.shape = box
		area.add_child(shape_node)
		area.position = _to_vec3(t.get("pos", [0, 0, 0]))
		add_child(area)


func _build_limites(nivel: Dictionary) -> void:
	var lim: Dictionary = nivel.get("limites", {})
	var xs: Array = lim.get("x", [-45, 45])
	var zs: Array = lim.get("z", [-360, 20])
	# Muros invisibles en X.
	for i in range(2):
		var wall: StaticBody3D = StaticBody3D.new()
		wall.name = "WALL_X_" + str(i)
		var cs: CollisionShape3D = CollisionShape3D.new()
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(1.0, 4.0, float(zs[1] - zs[0]))
		cs.shape = box
		wall.add_child(cs)
		wall.position = Vector3(float(xs[i]), 2.0, (float(zs[0]) + float(zs[1])) / 2.0)
		add_child(wall)
	# Muros invisibles en Z.
	for i in range(2):
		var wall: StaticBody3D = StaticBody3D.new()
		wall.name = "WALL_Z_" + str(i)
		var cs: CollisionShape3D = CollisionShape3D.new()
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(float(xs[1] - xs[0]), 4.0, 1.0)
		cs.shape = box
		wall.add_child(cs)
		wall.position = Vector3((float(xs[0]) + float(xs[1])) / 2.0, 2.0, float(zs[i]))
		add_child(wall)
