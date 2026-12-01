class_name HudWeaponPanel
extends PanelContainer
## Panel de armas y munición: ícono, contador grande, retroceso, alerta roja y recarga.

const ICON_RIFLE: String = "res://assets/ui_assets/weapons_img/M4AI.png"
const ICON_MELEE: String = "res://assets/ui_assets/weapons_img/combat_knife.png"
const LOW_AMMO_THRESHOLD: int = 6

var _weapon_icon: TextureRect
var _weapon_name_label: Label
var _mag_label: Label
var _reserve_label: Label
var _reload_box: VBoxContainer
var _reload_bar: ProgressBar
var _uses_ammo: bool = true
var _last_mag: int = 30
var _recoil_tween: Tween
var _low_ammo_tween: Tween
var _reload_tween: Tween
var _is_low_ammo: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(270.0, 108.0)
	add_theme_stylebox_override("panel", UiThemeHelper.make_panel_style())
	_build_ui()
	set_weapon("FUSIL", ICON_RIFLE, true)
	set_ammo(30, 90)


func set_weapon(weapon_name: String, icon_path: String = "", uses_ammo: bool = true) -> void:
	_uses_ammo = uses_ammo
	_weapon_name_label.text = weapon_name.to_upper()
	var path: String = (
		icon_path if not icon_path.is_empty() else (ICON_RIFLE if uses_ammo else ICON_MELEE)
	)
	_weapon_icon.texture = load(path) as Texture2D
	_mag_label.visible = uses_ammo
	_reserve_label.text = "/ 0" if uses_ammo else "∞ MELEE"
	if not uses_ammo:
		_set_low_ammo_blink(false)
		cancel_reload()


func set_ammo(in_magazine: int, in_reserve: int) -> void:
	var mag: int = maxi(in_magazine, 0)
	var res: int = maxi(in_reserve, 0)
	if _uses_ammo and mag < _last_mag:
		play_shot_feedback()
	_last_mag = mag
	_mag_label.text = "%02d" % mag
	_reserve_label.text = "/ %d" % res
	_set_low_ammo_blink(_uses_ammo and mag <= LOW_AMMO_THRESHOLD)


func play_shot_feedback() -> void:
	if _recoil_tween and _recoil_tween.is_valid():
		_recoil_tween.kill()
	_mag_label.pivot_offset = _mag_label.size * 0.5
	_mag_label.scale = Vector2(1.22, 1.22)
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(_mag_label, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)


## Inicia la barra visual de recarga durante `duration` segundos (por defecto 2.0s).
func start_reload(duration: float = 2.0) -> void:
	cancel_reload()
	_reload_box.visible = true
	_reload_bar.value = 0.0
	_reload_tween = create_tween()
	_reload_tween.tween_property(_reload_bar, "value", 100.0, maxf(duration, 0.1))
	_reload_tween.tween_callback(func() -> void: _reload_box.visible = false)


func cancel_reload() -> void:
	if _reload_tween and _reload_tween.is_valid():
		_reload_tween.kill()
	_reload_box.visible = false


func _build_ui() -> void:
	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_theme_constant_override("separation", 6)
	add_child(root_vbox)
	root_vbox.add_child(_build_top_row())
	_build_reload_box(root_vbox)


func _build_top_row() -> HBoxContainer:
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 12)
	_weapon_icon = UiThemeHelper.make_icon("", Vector2(88.0, 52.0))
	hbox.add_child(_weapon_icon)
	var info_vbox: VBoxContainer = VBoxContainer.new()
	info_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(info_vbox)
	_weapon_name_label = UiThemeHelper.make_label("FUSIL", 13, UiThemeHelper.MUTED_TEXT)
	_weapon_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info_vbox.add_child(_weapon_name_label)
	info_vbox.add_child(_build_ammo_row())
	return hbox


func _build_ammo_row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 6)
	_mag_label = UiThemeHelper.make_label("30", 34, UiThemeHelper.CREAM_TEXT)
	_reserve_label = UiThemeHelper.make_label(
		"/ 90", 18, UiThemeHelper.MUTED_TEXT, UiThemeHelper.FONT_CHAKRA_LIGHT
	)
	_reserve_label.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(_mag_label)
	row.add_child(_reserve_label)
	return row


func _build_reload_box(parent: VBoxContainer) -> void:
	_reload_box = VBoxContainer.new()
	_reload_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reload_box.visible = false
	_reload_box.add_theme_constant_override("separation", 2)
	parent.add_child(_reload_box)
	var lbl: Label = UiThemeHelper.make_label("RECARGANDO...", 11, UiThemeHelper.AMBER_TOP)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_reload_box.add_child(lbl)
	_reload_bar = UiThemeHelper.make_bar(UiThemeHelper.BG_TRACK, UiThemeHelper.AMBER_TOP, 0.0)
	_reload_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_reload_bar.custom_minimum_size = Vector2(0.0, 5.0)
	_reload_box.add_child(_reload_bar)


func _set_low_ammo_blink(low: bool) -> void:
	if low == _is_low_ammo:
		return
	_is_low_ammo = low
	if _low_ammo_tween and _low_ammo_tween.is_valid():
		_low_ammo_tween.kill()
	if not low:
		_mag_label.add_theme_color_override("font_color", UiThemeHelper.CREAM_TEXT)
		return
	_mag_label.add_theme_color_override("font_color", UiThemeHelper.WARNING_RED)
	_low_ammo_tween = create_tween()
	_low_ammo_tween.set_loops()
	_low_ammo_tween.tween_property(_mag_label, "modulate:a", 0.35, 0.25)
	_low_ammo_tween.tween_property(_mag_label, "modulate:a", 1.0, 0.25)
