@tool
extends Node3D
## Constructor de niveles a partir de data/levels/niveles.json.
## Lee un nivel del JSON y genera: el inicio del jugador (PlayerStart), un
## suelo base en todo el área de los límites, el suelo de cada zona, las
## coberturas, un Marker3D por spawn (con su ID como nombre), los
## disparadores y los muros invisibles. Las piezas salen de level_pieces.gd.
## Si la escena ya tiene esos nodos guardados, la escena manda y no se regenera.
## Las claves del JSON están en español porque son datos (docs/niveles.md).
## Es @tool para que tools/build_nivel1.gd pueda llamar a build() desde el
## editor; al abrir una escena en el editor no hace nada solo.

const JSON_PATH: String = "res://data/levels/niveles.json"
const WALL_HEIGHT: float = 4.0
## El suelo base queda 2 cm por debajo de las zonas (para que no parpadeen).
const GROUND_DROP: float = 0.02
const ZONE_COLOR: Color = Color(0.35, 0.55, 0.3)
const GROUND_COLOR: Color = Color(0.28, 0.44, 0.24)
## Listas del JSON que se convierten en Marker3D.
const MARKER_LISTS: Array[String] = [
	"enemigos", "refuerzos_fase2", "botiquines", "docmasita_candidatos", "decorado"
]
## Datos que se copian al marcador como metadatos (marker.get_meta("tipo")).
const MARKER_META: Array[String] = ["tipo", "comportamiento", "zona"]

@export var level_id: String = "nivel1"


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Si la escena ya trae nodos generados, no se sobrescribe.
	if has_node("PlayerStart"):
		return
	build()


## Construye el nivel indicado en level_id.
func build() -> void:
	var level: Dictionary = _find_level(_load_json(), level_id)
	if level.is_empty():
		push_error("Nivel no encontrado en JSON: " + level_id)
		return
	var limits: Array[float] = _limits_box(level.get("limites", {}))
	_add_player_start(level)
	_add_ground(limits)
	for zone in level.get("zonas", []):
		_add_zone(zone)
	for cover in level.get("coberturas", []):
		_add_cover(cover)
	for list_name in MARKER_LISTS:
		for entry in level.get(list_name, []):
			_add_marker(entry)
	for trigger in level.get("triggers", []):
		_add_trigger(trigger)
	_add_walls(limits)


func _load_json() -> Dictionary:
	var file: FileAccess = FileAccess.open(JSON_PATH, FileAccess.READ)
	if file == null:
		push_error("No se pudo abrir " + JSON_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("JSON inválido")
		return {}
	return parsed


func _find_level(data: Dictionary, id: String) -> Dictionary:
	for level in data.get("niveles", []):
		if level.get("id", "") == id:
			return level
	return {}


func _to_vec3(values: Array) -> Vector3:
	return Vector3(float(values[0]), float(values[1]), float(values[2]))


## Los límites del JSON pueden venir de mayor a menor (z: [20, -360]).
## Devuelve [x_min, x_max, z_min, z_max].
func _limits_box(limits: Dictionary) -> Array[float]:
	var xs: Array = limits.get("x", [-45, 45])
	var zs: Array = limits.get("z", [20, -360])
	return [minf(xs[0], xs[1]), maxf(xs[0], xs[1]), minf(zs[0], zs[1]), maxf(zs[0], zs[1])]


## Agrega "node" con ese nombre y posición, salvo que ya exista (la escena manda).
func _place(node: Node3D, id: String, pos: Vector3) -> void:
	if has_node(id):
		node.free()
		return
	node.name = id
	node.position = pos
	add_child(node)


func _add_player_start(level: Dictionary) -> void:
	_place(Marker3D.new(), "PlayerStart", _to_vec3(level.get("inicio", [0, 0, 0])))


## Suelo en todo el área de los límites, para que no queden huecos donde
## las zonas no llegan (por ejemplo, detrás del inicio del Nivel 1).
func _add_ground(box: Array[float]) -> void:
	var size: Vector2 = Vector2(box[1] - box[0], box[3] - box[2])
	var center: Vector3 = Vector3((box[0] + box[1]) / 2.0, -GROUND_DROP, (box[2] + box[3]) / 2.0)
	_place(LevelPieces.floor_piece(size, GROUND_COLOR), "Ground", center)


func _add_zone(zone: Dictionary) -> void:
	var size: Array = zone.get("tam", [10, 10])
	var piece: StaticBody3D = LevelPieces.floor_piece(Vector2(size[0], size[1]), ZONE_COLOR)
	_place(piece, zone.get("id", ""), _to_vec3(zone.get("centro", [0, 0, 0])))


func _add_cover(cover: Dictionary) -> void:
	var piece: StaticBody3D = LevelPieces.cover_piece(_to_vec3(cover.get("tam", [1, 1, 1])))
	piece.rotation_degrees.y = float(cover.get("rot_y", 0))
	_place(piece, cover.get("id", ""), _to_vec3(cover.get("pos", [0, 0, 0])))


## Punto de aparición. Guarda "tipo", "comportamiento" y "zona" como
## metadatos, para que el nivel sepa qué escena poner en cada uno.
func _add_marker(entry: Dictionary) -> void:
	var marker: Marker3D = Marker3D.new()
	for key in MARKER_META:
		if entry.has(key):
			marker.set_meta(key, entry[key])
	_place(marker, entry.get("id", ""), _to_vec3(entry.get("pos", [0, 0, 0])))


func _add_trigger(trigger: Dictionary) -> void:
	var piece: Area3D = LevelPieces.trigger_piece(_to_vec3(trigger.get("tam", [1, 1, 1])))
	_place(piece, trigger.get("id", ""), _to_vec3(trigger.get("pos", [0, 0, 0])))


## Cuatro muros invisibles en los bordes de los límites.
func _add_walls(box: Array[float]) -> void:
	var center_x: float = (box[0] + box[1]) / 2.0
	var center_z: float = (box[2] + box[3]) / 2.0
	var up: float = WALL_HEIGHT / 2.0
	var along_z: Vector3 = Vector3(1.0, WALL_HEIGHT, box[3] - box[2])
	var along_x: Vector3 = Vector3(box[1] - box[0], WALL_HEIGHT, 1.0)
	_place(LevelPieces.static_box(along_z), "WALL_X_0", Vector3(box[0], up, center_z))
	_place(LevelPieces.static_box(along_z), "WALL_X_1", Vector3(box[1], up, center_z))
	_place(LevelPieces.static_box(along_x), "WALL_Z_0", Vector3(center_x, up, box[2]))
	_place(LevelPieces.static_box(along_x), "WALL_Z_1", Vector3(center_x, up, box[3]))
