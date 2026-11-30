extends AnimationPlayer
## Animaciones del jugador. Solo MIRA el estado del jugador y elige qué
## animación poner; nunca cambia el movimiento. Va dentro del modelo
## (Visual) y usa la librería assets/animations/libraries/eliseo.tres.
##
## Prioridad: die > acción (hit, melee, reload > shoot) > en el aire (jump,
## una sola vez)
## > agachado (crouch; quieto = congelado) > run / walk / idle según la velocidad.

## Por debajo de esta velocidad (m/s) está quieto.
const MOVE_THRESHOLD: float = 0.5
## Desde esta velocidad (m/s) corre (camina a 3, corre a 6).
const RUN_THRESHOLD: float = 4.5
## Segundos para mezclar una animación con la siguiente.
const BLEND_TIME: float = 0.15
## Momento más alto del salto (s): ahí se queda congelado hasta aterrizar.
const JUMP_HOLD_TIME: float = 0.27

## Animación de una sola vez que se está mostrando ("" si ninguna).
var _action: String = ""
var _dead: bool = false
var _last_health: int = 0
var _hand_attach: BoneAttachment3D
var _rifle_visual: Node3D
var _melee_visual: Node3D
var _rifle_base_basis: Basis
var _melee_base_basis: Basis

@onready var _player: CharacterBody3D = owner
@onready var _rifle: Rifle = owner.get_node("CameraPivot/Rifle")
@onready var _melee: Melee = owner.get_node("CameraPivot/Melee")
@onready var _health: HealthComponent = owner.get_node("HealthComponent")


func _ready() -> void:
	_rifle.fired.connect(_play_action.bind("shoot"))
	_melee.swung.connect(_play_action.bind("melee"))
	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_died)
	_last_health = _health.max_health
	animation_finished.connect(_on_animation_finished)
	_setup_hand_attachment()


func _process(_delta: float) -> void:
	_sync_weapons_to_hand()
	if _dead:
		return
	if _action in ["reload", "reload_still"] and not _rifle.is_reloading():
		_action = ""  # se canceló (por ejemplo, al cambiar de arma)
	if _rifle.is_reloading() and _action in ["", "shoot"]:
		# Quieto usa Reloading.fbx (reload_still); en movimiento usa Reload.fbx.
		var reload_anim: String = "reload"
		if _flat_speed() < MOVE_THRESHOLD and has_animation("reload_still"):
			reload_anim = "reload_still"
		# La animación dura más que la recarga: se acelera para que coincidan.
		_play_action(reload_anim, get_animation(reload_anim).length / _rifle.stats.reload_time)
	if _action != "":
		return
	if not _player.is_on_floor():
		_update_jump()
		return
	var anim_name: String = _locomotion()
	play(anim_name, BLEND_TIME)
	# No hay clip de "agachado quieto": se congela el de caminar agachado.
	# Se espera BLEND_TIME para que termine la mezcla y se vea agachado
	# (si se pausa enseguida, la mezcla se congela todavía de pie).
	var still: bool = _flat_speed() < MOVE_THRESHOLD
	if anim_name == "crouch" and still and current_animation_position >= BLEND_TIME:
		pause()


## El salto se pone UNA vez al dejar el suelo y se congela en su punto más
## alto (si no, al durar más de 0,6 s se repetía y parecía agacharse).
func _update_jump() -> void:
	if assigned_animation != "jump":
		play("jump", BLEND_TIME)
	elif current_animation_position >= JUMP_HOLD_TIME:
		pause()


## Elige la animación de moverse según el estado del jugador.
func _locomotion() -> String:
	if _player.is_crouching():
		return "crouch"
	var speed: float = _flat_speed()
	if speed >= RUN_THRESHOLD:
		return "run"
	if speed >= MOVE_THRESHOLD:
		return "walk"
	return "idle"


## Velocidad del jugador sin contar la caída (solo x, z).
func _flat_speed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()


## Pone una animación de una sola vez (disparo, golpe, recarga...).
func _play_action(anim_name: String, speed: float = 1.0) -> void:
	if _dead:
		return
	_action = anim_name
	play(anim_name, BLEND_TIME, speed)
	if anim_name == "shoot":
		seek(0.0, true)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == _action:
		_action = ""


## Solo cuando la vida BAJA (curarse no hace "hit").
func _on_health_changed(current: int, _maximum: int) -> void:
	if current < _last_health and current > 0:
		_play_action("hit")
	_last_health = current


func _on_died() -> void:
	_dead = true
	play("die", BLEND_TIME)


## Crea un BoneAttachment3D en la mano derecha para que el arma siga la animación.
func _setup_hand_attachment() -> void:
	var sk_nodes: Array[Node] = get_parent().find_children("*", "Skeleton3D", true, false)
	if sk_nodes.is_empty():
		return
	var sk: Skeleton3D = sk_nodes[0] as Skeleton3D
	if sk.find_bone("mixamorig_RightHand") == -1:
		return
	_hand_attach = BoneAttachment3D.new()
	_hand_attach.bone_name = "mixamorig_RightHand"
	sk.add_child(_hand_attach)
	_rifle_visual = _rifle.get_node_or_null("Visual") as Node3D
	_melee_visual = _melee.get_node_or_null("Visual") as Node3D
	if _rifle_visual != null:
		_rifle_base_basis = _rifle_visual.transform.basis
	if _melee_visual != null:
		_melee_base_basis = _melee_visual.transform.basis


func _sync_weapons_to_hand() -> void:
	if _hand_attach == null:
		return
	var hand_pos: Vector3 = _hand_attach.global_position
	var hand_basis: Basis = _hand_attach.global_basis.orthonormalized()
	if _rifle_visual != null and _rifle.visible:
		_rifle_visual.global_position = hand_pos
		if _action in ["reload", "reload_still", "hit", "die"]:
			_rifle_visual.global_basis = hand_basis * _rifle_base_basis
		else:
			_rifle_visual.global_basis = _rifle.global_basis * _rifle_base_basis
	if _melee_visual != null and _melee.visible:
		_melee_visual.global_position = hand_pos
		_melee_visual.global_basis = hand_basis * _melee_base_basis
