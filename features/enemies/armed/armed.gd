extends EnemyBase
## Enemigo armado (y guardia): se queda en su posición inicial y dispara
## proyectiles al jugador. Ambos tipos ('armado' del Nivel 1 y 'guardia'
## del Nivel 2) usan esta misma escena con distinto .tres asignado a 'stats'.

## Ruta de la escena del proyectil (cargada una vez al iniciar).
const PROJECTILE_SCENE: String = "res://features/enemies/projectile/projectile.tscn"

var _projectile_scene: PackedScene = null
## Referencia al padre de la escena (donde se instancia el proyectil).
var _level_root: Node = null


func _ready() -> void:
	super._ready()
	_projectile_scene = load(PROJECTILE_SCENE)
	_level_root = get_tree().root


## Sobrescribe el ataque: en vez de golpear cuerpo a cuerpo, dispara un proyectil.
func _perform_attack(target: Node3D) -> void:
	if _projectile_scene == null or _level_root == null:
		return
	_play_anim("shoot", true)
	_play_sound(stats.attack_sound)
	var bullet: Projectile = _projectile_scene.instantiate()
	# Calcula la dirección hacia el jugador (plano XZ + algo de Y para altura).
	var origin: Vector3 = global_position + Vector3.UP * 1.0
	var target_pos: Vector3 = target.global_position + Vector3.UP * 1.0
	bullet.direction = (target_pos - origin).normalized()
	bullet.damage = stats.attack_damage
	bullet.speed = stats.projectile_speed
	bullet.global_position = origin
	_level_root.add_child(bullet)


## El armado no persigue: sobrescribe CHASE para que se quede en su sitio.
## Si es seguidor (FOLLOWER), camina hacia el jugador hasta tenerlo a tiro.
func _process_chase(player: Node3D) -> void:
	if player == null:
		_state = State.PATROL
		return
	if not _in_range(player, stats.lose_target_range):
		_state = State.PATROL
		return
	var distance: float = _flat_distance_to(player.global_position)
	if follow_mode == FollowMode.FOLLOWER and distance > stats.attack_range:
		_play_anim("run")
		_move_towards(player.global_position + _flank_offset, stats.chase_speed)
		return
	# Se queda quieto apuntando al jugador aunque esté en "CHASE".
	_stop_horizontal()
	_look_at_flat(player.global_position)
	_play_anim("idle", true)
	# Si está en rango de disparo pasa a ATTACK directamente.
	if distance <= stats.attack_range:
		_state = State.ATTACK
