extends CharacterBody3D
## Jugador (Eliseo): caminar, correr, saltar, agacharse, vida, chaleco y armas.
## Los valores vienen de "stats" (data/player/player_stats.tres).

@export var stats: PlayerStats

var _is_crouching: bool = false
## Velocidad que llevaba al dejar el suelo: en el aire no cambia
## (no se puede empezar a correr ni frenar a caminar en pleno salto).
var _air_speed: float = 0.0
## Arma en la mano (el fusil o el cuerpo a cuerpo).
var _current_weapon: Node3D
## Distancia entre la cabeza y el pivote de la cámara (se calcula al iniciar).
var _camera_below_head: float = 0.0

@onready var _collision: CollisionShape3D = $CollisionShape3D
@onready var _camera_pivot: Node3D = $CameraPivot
@onready var _health: HealthComponent = $HealthComponent
@onready var _rifle: Rifle = $CameraPivot/Rifle
@onready var _melee: Melee = $CameraPivot/Melee
@onready var _camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D


func _ready() -> void:
	add_to_group("player")
	_camera_below_head = stats.stand_height - _camera_pivot.position.y
	_setup_health()
	_rifle.camera = _camera
	_rifle.shooter = self
	_melee.shooter = self
	_equip(_rifle)
	_add_docmasita_power()
	_add_rifle_in_hand()
	add_child(PlayerSounds.new())
	# Diferido: el HUD está más abajo en la escena y aún no escucha.
	_announce_state.call_deferred()


## Q (switch_weapon) cambia entre el fusil y el cuerpo a cuerpo.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_weapon"):
		_equip(_melee if _current_weapon == _rifle else _rifle)


## Muestra y activa solo el arma elegida; la otra se oculta y deja de leer
## los controles (set_process). Guardar el fusil cancela su recarga.
## Avisa al HUD con el nombre: "rifle" o "melee".
func _equip(weapon: Node3D) -> void:
	if weapon != _rifle:
		_rifle.cancel_reload()
	for other: Node3D in [_rifle, _melee]:
		other.visible = other == weapon
		other.set_process(other == weapon)
	_current_weapon = weapon
	Events.player_weapon_changed.emit(weapon.name.to_lower())


## Lo llama un objeto recogible. Suma su valor y devuelve true; si ya está
## al máximo, devuelve false y el objeto se queda en el suelo.
func collect(item: PickupStats) -> bool:
	match item.kind:
		PickupStats.Kind.HEALTH:
			if _health.health >= _health.max_health:
				return false
			_health.heal(item.amount)
		PickupStats.Kind.ARMOR:
			if _health.armor >= _health.max_armor:
				return false
			_health.add_armor(item.amount)
		PickupStats.Kind.AMMO:
			if _rifle.in_reserve >= _rifle.stats.max_reserve:
				return false
			_rifle.add_ammo(item.amount)
	return true


## Suma balas a la reserva del fusil sin pasar del máximo (lo usa el Nivel 2).
func add_ammo(amount: int) -> void:
	_rifle.add_ammo(amount)


## Pasa la vida y el chaleco de stats al HealthComponent y avisa sus cambios
## por Events (el HUD escucha Events, no al jugador).
func _setup_health() -> void:
	_health.max_health = stats.max_health
	_health.max_armor = stats.max_armor
	_health.start_armor = stats.start_armor
	_health.health_changed.connect(Events.player_health_changed.emit)
	_health.armor_changed.connect(Events.player_vest_changed.emit)
	_health.died.connect(_on_died)
	_health.reset()


## Al morir: avisa a todos y deja de moverse (el Game Over lo muestra la interfaz).
func _on_died() -> void:
	Events.player_died.emit()
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_update_crouch()
	_try_jump()
	_apply_movement()
	move_and_slide()


## Si está en el aire, la gravedad lo jala hacia abajo.
func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


## Salta solo si está en el suelo y de pie (no hay doble salto).
func _try_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor() and not _is_crouching:
		velocity.y = stats.jump_velocity


## Lee WASD y mueve al jugador hacia donde mira su cuerpo.
func _apply_movement() -> void:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	var speed: float = _air_speed
	if is_on_floor():
		speed = _current_speed()
		_air_speed = speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed


## Para la animación: si está agachado.
func is_crouching() -> bool:
	return _is_crouching


## Elige la velocidad: agachado, apuntando (camina), corriendo o caminando.
func _current_speed() -> float:
	if _is_crouching:
		return stats.crouch_speed
	if Input.is_action_pressed("aim"):
		return stats.walk_speed
	if Input.is_action_pressed("run"):
		return stats.run_speed
	return stats.walk_speed


## Mantener crouch agacha. Al soltar, solo se levanta si no hay techo encima.
func _update_crouch() -> void:
	var wants_crouch: bool = Input.is_action_pressed("crouch")
	if wants_crouch == _is_crouching:
		return
	if not wants_crouch and not _can_stand_up():
		return
	_is_crouching = wants_crouch
	_set_height(stats.crouch_height if _is_crouching else stats.stand_height)


## Prueba mover el cuerpo hacia arriba: si choca con algo, no cabe de pie.
func _can_stand_up() -> bool:
	var rise: Vector3 = Vector3.UP * (stats.stand_height - stats.crouch_height)
	return not test_move(global_transform, rise)


## Cambia la altura de la colisión y de la cámara (el modelo se agacha
## con la animación "crouch").
func _set_height(height: float) -> void:
	var capsule: CapsuleShape3D = _collision.shape
	capsule.height = height
	_collision.position.y = height / 2.0
	_camera_pivot.position.y = height - _camera_below_head


## Repite por Events la vida, el chaleco y el arma actuales, para que el
## HUD muestre los valores iniciales aunque se haya creado después.
func _announce_state() -> void:
	Events.player_health_changed.emit(_health.health, _health.max_health)
	Events.player_vest_changed.emit(_health.armor, _health.max_armor)
	Events.player_weapon_changed.emit(_current_weapon.name.to_lower())


## Crea el poder de la Docmasita (inmunidad) con la vida y la duración del jugador.
func _add_docmasita_power() -> void:
	var power: DocmasitaPower = DocmasitaPower.new()
	power.health = _health
	power.duration = stats.docmasita_duration
	add_child(power)


## Cambia el sonido de los pasos (lo llama cada nivel: hierba o concreto).
func set_footstep_sound(sound: SoundSet) -> void:
	($PlayerSounds as PlayerSounds).footstep_sound = sound


## Pone el modelo del fusil en la mano derecha (dentro del esqueleto del modelo).
func _add_rifle_in_hand() -> void:
	$Visual/Armature/Skeleton3D.add_child(RifleInHand.new())
