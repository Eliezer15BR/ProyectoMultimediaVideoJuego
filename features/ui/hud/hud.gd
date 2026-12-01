class_name GameHud
extends CanvasLayer
## Orquestador principal del HUD: transparente, sin bloquear clics y 100% desacoplado.

signal docmasita_started(duration: float)
signal docmasita_finished

const DOCMASITA_SCENE_PATH: String = "res://features/ui/components/docmasita_effect.tscn"

## Si es true, escucha automáticamente las señales del autoload Events.
@export var auto_connect_events: bool = true

var _root: Control
var _docmasita_effect: DocmasitaEffect
var _crosshair: HudCrosshair
var _boss_bar: HudBossBar
var _vital_bars: HudVitalBars
var _weapon_panel: HudWeaponPanel
var _docmasita_slot: HudDocmasitaSlot
## Última munición recibida, para volver a mostrarla al sacar el fusil.
var _ammo: Vector2i = Vector2i.ZERO


func _ready() -> void:
	layer = 10
	_build_layout()
	_docmasita_effect.effect_started.connect(func(d: float) -> void: docmasita_started.emit(d))
	_docmasita_effect.effect_finished.connect(func() -> void: docmasita_finished.emit())
	if auto_connect_events:
		_connect_events()


func set_health(current: int, maximum: int) -> void:
	_vital_bars.set_health(current, maximum)


func set_armor(current: int, maximum: int) -> void:
	_vital_bars.set_armor(current, maximum)


func set_weapon(weapon_name: String, icon_path: String = "", uses_ammo: bool = true) -> void:
	_weapon_panel.set_weapon(weapon_name, icon_path, uses_ammo)


func set_ammo(in_magazine: int, in_reserve: int) -> void:
	_ammo = Vector2i(in_magazine, in_reserve)
	_weapon_panel.set_ammo(in_magazine, in_reserve)


func start_reload(duration: float = 2.0) -> void:
	_weapon_panel.start_reload(duration)


func cancel_reload() -> void:
	_weapon_panel.cancel_reload()


func set_docmasita_available(available: bool) -> void:
	_docmasita_slot.set_available(available)


func trigger_docmasita(duration: float = 10.0) -> void:
	_docmasita_slot.start_active_countdown(duration)
	_docmasita_effect.trigger_docmasita(duration)


func show_boss_bar(boss_name: String, current: int, maximum: int) -> void:
	_boss_bar.show_boss(boss_name, current, maximum)


func update_boss_health(boss_name: String, current: int, maximum: int) -> void:
	_boss_bar.set_health(boss_name, current, maximum)


func update_boss_phase(boss_name: String, phase: int) -> void:
	_boss_bar.set_phase(boss_name, phase)


func hide_boss_bar() -> void:
	_boss_bar.hide_boss()


func set_crosshair_state(aiming: bool, moving: bool = false) -> void:
	_crosshair.set_aiming(aiming)
	_crosshair.set_moving(moving)


func trigger_shot_feedback() -> void:
	_crosshair.trigger_shot()
	_weapon_panel.play_shot_feedback()


func trigger_hitmarker(is_kill: bool = false) -> void:
	_crosshair.trigger_hitmarker(is_kill)


func show_interact_prompt(text: String) -> void:
	_crosshair.show_interact_prompt(text)


func hide_interact_prompt() -> void:
	_crosshair.hide_interact_prompt()


func _build_layout() -> void:
	_root = get_node_or_null("Root") as Control
	if _root == null:
		_root = Control.new()
		_root.name = "Root"
		_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_root)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_docmasita_effect = _root.get_node_or_null("DocmasitaEffect") as DocmasitaEffect
	if _docmasita_effect == null:
		_docmasita_effect = _create_docmasita_effect()
		_docmasita_effect.name = "DocmasitaEffect"
		_root.add_child(_docmasita_effect)
	_crosshair = HudCrosshair.new()
	_root.add_child(_crosshair)
	_boss_bar = HudBossBar.new()
	UiThemeHelper.set_box_rect(_boss_bar, Vector4(0.5, 0, 0.5, 0), Vector4(-260, 24, 260, 86))
	_root.add_child(_boss_bar)
	_vital_bars = HudVitalBars.new()
	UiThemeHelper.set_box_rect(_vital_bars, Vector4(0, 1, 0, 1), Vector4(28, -124, 338, -28))
	_root.add_child(_vital_bars)
	_build_bottom_right()


func _create_docmasita_effect() -> DocmasitaEffect:
	if ResourceLoader.exists(DOCMASITA_SCENE_PATH):
		var packed: PackedScene = load(DOCMASITA_SCENE_PATH) as PackedScene
		if packed != null:
			return packed.instantiate() as DocmasitaEffect
	return DocmasitaEffect.new()


func _build_bottom_right() -> void:
	var right_box: VBoxContainer = VBoxContainer.new()
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_box.alignment = BoxContainer.ALIGNMENT_END
	right_box.add_theme_constant_override("separation", 10)
	UiThemeHelper.set_box_rect(right_box, Vector4(1, 1, 1, 1), Vector4(-298, -246, -28, -28))
	_root.add_child(right_box)
	_docmasita_slot = HudDocmasitaSlot.new()
	_docmasita_slot.size_flags_horizontal = Control.SIZE_SHRINK_END
	_weapon_panel = HudWeaponPanel.new()
	right_box.add_child(_docmasita_slot)
	right_box.add_child(_weapon_panel)


func _connect_events() -> void:
	var events: Node = get_node_or_null("/root/Events")
	if events == null:
		return
	events.player_health_changed.connect(set_health)
	events.player_vest_changed.connect(set_armor)
	events.player_ammo_changed.connect(set_ammo)
	events.boss_health_changed.connect(update_boss_health)
	events.boss_phase_changed.connect(update_boss_phase)
	events.player_died.connect(cancel_reload)
	events.player_weapon_changed.connect(_on_weapon_changed)
	events.player_reload_started.connect(start_reload)
	events.docmasita_collected.connect(set_docmasita_available.bind(true))
	events.docmasita_activated.connect(trigger_docmasita)


## El jugador avisa "rifle" o "melee". El fusil usa balas; el cuchillo no.
func _on_weapon_changed(weapon_name: String) -> void:
	var is_rifle: bool = weapon_name == "rifle"
	set_weapon("FUSIL" if is_rifle else "CUCHILLO", "", is_rifle)
	if is_rifle:
		set_ammo(_ammo.x, _ammo.y)
