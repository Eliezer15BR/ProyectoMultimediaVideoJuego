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
## Tamaño inicial de la explosión (fracción del radio) y su transparencia.
const BLAST_START_SCALE: float = 0.15
const BLAST_ALPHA: float = 0.45
## Nombre del modelo de cada tipo dentro de Visual (en thrown_object.tscn).
const KIND_NODES: Dictionary = {Kind.MOLOTOV: "Molotov", Kind.CRATE: "Crate", Kind.CAN: "Can"}
const EXPLOSION_SOUND: SoundSet = preload("res://data/audio/molotov_explosion.tres")

var kind: Kind = Kind.CAN
var damage: int = 10
var area_radius: float = 0.0

var _velocity: Vector3 = Vector3.ZERO
var _gravity: float = 9.8
var _lifetime: float = 0.0
var _impacted: bool = false

@onready var _visual: Node3D = $Visual
@onready var _blast: MeshInstance3D = $Blast


## Instancia un objeto al azar (molotov, caja o lata) y lo lanza hacia target_pos.
static func spawn_random(
	scene: PackedScene, parent: Node, origin: Vector3, target_pos: Vector3, stats: ChuchusStats
) -> void:
	var projectile: ThrownObject = scene.instantiate() as ThrownObject
	parent.add_child(projectile)
	projectile.global_position = origin
	projectile.launch(target_pos, ALL_KINDS.pick_random(), stats)


## Instancia específicamente un molotov rojo con daño en área.
static func spawn_molotov(
	scene: PackedScene, parent: Node, origin: Vector3, target_pos: Vector3, stats: ChuchusStats
) -> void:
	var projectile: ThrownObject = scene.instantiate() as ThrownObject
	parent.add_child(projectile)
	projectile.global_position = origin
	projectile.launch(target_pos, Kind.MOLOTOV, stats)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Configura tipo, daño, apariencia y velocidad parabólica hacia target_pos.
func launch(target_pos: Vector3, object_kind: Kind, stats: ChuchusStats) -> void:
	kind = object_kind
	_gravity = stats.throw_gravity
	_configure_damage(stats)
	for model: Node3D in _visual.get_children():
		model.visible = model.name == KIND_NODES[kind]
	_velocity = _compute_arc_velocity(global_position, target_pos, stats)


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
func _compute_arc_velocity(from: Vector3, to: Vector3, stats: ChuchusStats) -> Vector3:
	var diff: Vector3 = to - from
	var flat_dist: float = Vector2(diff.x, diff.z).length()
	var t: float = clampf(
		flat_dist / maxf(stats.throw_speed, 1.0), stats.min_flight_time, stats.max_flight_time
	)
	var vy: float = (diff.y + 0.5 * _gravity * t * t) / t
	return Vector3(diff.x / t, vy, diff.z / t)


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
	Sfx.play_3d(EXPLOSION_SOUND, global_position, self)
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		var diff: Vector3 = player.global_position - global_position
		if Vector2(diff.x, diff.z).length() <= area_radius and absf(diff.y) <= area_radius:
			_apply_damage(player)
	await _play_blast().finished
	queue_free()


func _apply_damage(body: Node3D) -> void:
	var target_health: Node = body.get_node_or_null("HealthComponent")
	if target_health != null:
		target_health.take_damage(damage)


## Muestra la esfera Blast creciendo hasta el radio de la molotov y desvaneciéndose.
func _play_blast() -> Tween:
	var material: StandardMaterial3D = _blast.material_override
	material.albedo_color.a = BLAST_ALPHA
	_blast.scale = Vector3.ONE * area_radius * BLAST_START_SCALE
	_blast.visible = true
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_blast, "scale", Vector3.ONE * area_radius, BLAST_DURATION)
	tween.tween_property(material, "albedo_color:a", 0.0, BLAST_DURATION)
	return tween
