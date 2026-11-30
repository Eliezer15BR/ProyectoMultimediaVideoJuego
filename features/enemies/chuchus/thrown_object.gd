class_name ThrownObject
extends Area3D
## Objeto lanzado por General ChuChus con arco parabólico.
## Soporta 3 tipos: molotov (daño en área), caja y lata (impacto directo).
## Vive en capa enemy_projectiles (4) y detecta world (1) y player (2).

enum Kind { MOLOTOV, CRATE, CAN }

const ALL_KINDS: Array[Kind] = [Kind.MOLOTOV, Kind.CRATE, Kind.CAN]
const MAX_LIFETIME: float = 5.0
const SPIN_SPEED: float = 6.0
const BLAST_DURATION: float = 0.35
const MIN_FLIGHT_TIME: float = 0.4
const MAX_FLIGHT_TIME: float = 1.25

var kind: Kind = Kind.CAN
var damage: int = 10
var area_radius: float = 0.0

var _velocity: Vector3 = Vector3.ZERO
var _gravity: float = 9.8
var _lifetime: float = 0.0
var _impacted: bool = false

@onready var _visual: MeshInstance3D = $Visual


## Instancia un objeto al azar (molotov, caja o lata) y lo lanza hacia target_pos.
static func spawn_random(
	scene: PackedScene, parent: Node, origin: Vector3, target_pos: Vector3, stats: ChuchusStats
) -> void:
	var projectile: ThrownObject = scene.instantiate() as ThrownObject
	parent.add_child(projectile)
	projectile.global_position = origin
	projectile.launch(target_pos, ALL_KINDS.pick_random(), stats)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Configura tipo, daño, apariencia y velocidad parabólica hacia target_pos.
func launch(target_pos: Vector3, object_kind: Kind, stats: ChuchusStats) -> void:
	kind = object_kind
	_gravity = stats.throw_gravity
	_configure_damage(stats)
	_apply_visual()
	_velocity = _compute_arc_velocity(global_position, target_pos, stats.throw_speed)


func _physics_process(delta: float) -> void:
	if _impacted:
		return
	_lifetime += delta
	if _lifetime >= MAX_LIFETIME:
		queue_free()
		return
	_velocity.y -= _gravity * delta
	global_position += _velocity * delta
	_visual.rotate_x(SPIN_SPEED * delta)
	_visual.rotate_z(SPIN_SPEED * 0.5 * delta)


func _configure_damage(stats: ChuchusStats) -> void:
	match kind:
		Kind.MOLOTOV:
			damage = stats.molotov_damage
			area_radius = stats.molotov_radius
		Kind.CRATE:
			damage = stats.crate_damage
			area_radius = 0.0
		Kind.CAN:
			damage = stats.can_damage
			area_radius = 0.0


## Calcula la velocidad inicial para llegar exactamente a "to" siguiendo una parábola.
func _compute_arc_velocity(from: Vector3, to: Vector3, speed: float) -> Vector3:
	var diff: Vector3 = to - from
	var flat_dist: float = Vector2(diff.x, diff.z).length()
	var t: float = clampf(flat_dist / maxf(speed, 1.0), MIN_FLIGHT_TIME, MAX_FLIGHT_TIME)
	var vy: float = (diff.y + 0.5 * _gravity * t * t) / t
	return Vector3(diff.x / t, vy, diff.z / t)


## Cambia la forma y color del placeholder Visual según el tipo de objeto.
func _apply_visual() -> void:
	match kind:
		Kind.MOLOTOV:
			var bottle: CylinderMesh = CylinderMesh.new()
			bottle.top_radius = 0.08
			bottle.bottom_radius = 0.14
			bottle.height = 0.42
			bottle.material = _make_mat(Color(1.0, 0.3, 0.05), true)
			_visual.mesh = bottle
		Kind.CRATE:
			var crate: BoxMesh = BoxMesh.new()
			crate.size = Vector3(0.55, 0.55, 0.55)
			crate.material = _make_mat(Color(0.55, 0.35, 0.18), false)
			_visual.mesh = crate
		Kind.CAN:
			var can: CylinderMesh = CylinderMesh.new()
			can.top_radius = 0.12
			can.bottom_radius = 0.12
			can.height = 0.28
			can.material = _make_mat(Color(0.75, 0.78, 0.82), false)
			_visual.mesh = can


func _make_mat(color: Color, glowing: bool) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	if glowing:
		mat.emission_enabled = true
		mat.emission = color
	return mat


func _on_body_entered(body: Node3D) -> void:
	if _impacted:
		return
	_impacted = true
	if area_radius > 0.0:
		_explode_area()
		return
	_apply_damage(body)
	queue_free()


## Explosión de la molotov: daña al jugador si está dentro del radio y muestra el área.
func _explode_area() -> void:
	set_deferred("monitoring", false)
	_visual.visible = false
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		var diff: Vector3 = player.global_position - global_position
		if Vector2(diff.x, diff.z).length() <= area_radius and absf(diff.y) <= area_radius:
			_apply_damage(player)
	_show_blast_visual()


func _show_blast_visual() -> void:
	var blast: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = area_radius
	sphere.height = area_radius * 2.0
	var mat: StandardMaterial3D = _make_mat(Color(1.0, 0.35, 0.05, 0.45), true)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sphere.material = mat
	blast.mesh = sphere
	blast.scale = Vector3.ONE * 0.15
	add_child(blast)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(blast, "scale", Vector3.ONE, BLAST_DURATION)
	tween.tween_property(mat, "albedo_color:a", 0.0, BLAST_DURATION)
	await tween.finished
	queue_free()


func _apply_damage(body: Node3D) -> void:
	var target_health: Node = body.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(damage)
