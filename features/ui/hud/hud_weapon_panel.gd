class_name HudWeaponPanel
extends PanelContainer
## Panel de arma y munición abajo a la derecha: ícono, cargador/reserva,
## alerta roja con poca munición y barra de recarga.
## Los nodos están en hud.tscn (WeaponPanel). Este script solo los actualiza.

const ICON_RIFLE: Texture2D = preload("res://assets/ui_assets/weapons_img/M4AI.png")
const ICON_MELEE: Texture2D = preload("res://assets/ui_assets/weapons_img/combat_knife.png")
## Con estas balas o menos en el cargador, el número parpadea en rojo.
const LOW_AMMO_THRESHOLD: int = 6

var _uses_ammo: bool = true
var _last_mag: int = 30
var _recoil_tween: Tween
var _low_ammo_tween: Tween
var _reload_tween: Tween
var _is_low_ammo: bool = false

@onready var _weapon_icon: TextureRect = %WeaponIcon
@onready var _weapon_name_label: Label = %WeaponNameLabel
@onready var _mag_label: Label = %MagLabel
@onready var _reserve_label: Label = %ReserveLabel
@onready var _reload_box: VBoxContainer = %ReloadBox
@onready var _reload_bar: ProgressBar = %ReloadBar


## Cambia entre fusil (usa balas) y cuchillo (sin balas).
func set_weapon(weapon_name: String, uses_ammo: bool) -> void:
	_uses_ammo = uses_ammo
	_weapon_name_label.text = weapon_name.to_upper()
	_weapon_icon.texture = ICON_RIFLE if uses_ammo else ICON_MELEE
	_mag_label.visible = uses_ammo
	_reserve_label.text = "/ 0" if uses_ammo else "∞ MELEE"
	if not uses_ammo:
		_set_low_ammo_blink(false)
		cancel_reload()


## Muestra cargador y reserva; si bajó el cargador, el número "salta" (disparo).
func set_ammo(in_magazine: int, in_reserve: int) -> void:
	var mag: int = maxi(in_magazine, 0)
	if _uses_ammo and mag < _last_mag:
		_play_shot_feedback()
	_last_mag = mag
	_mag_label.text = "%02d" % mag
	_reserve_label.text = "/ %d" % maxi(in_reserve, 0)
	_set_low_ammo_blink(_uses_ammo and mag <= LOW_AMMO_THRESHOLD)


## Llena la barra de recarga en "duration" segundos y luego la oculta.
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


func _play_shot_feedback() -> void:
	if _recoil_tween and _recoil_tween.is_valid():
		_recoil_tween.kill()
	_mag_label.pivot_offset = _mag_label.size * 0.5
	_mag_label.scale = Vector2(1.22, 1.22)
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(_mag_label, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)


func _set_low_ammo_blink(low: bool) -> void:
	if low == _is_low_ammo:
		return
	_is_low_ammo = low
	if _low_ammo_tween and _low_ammo_tween.is_valid():
		_low_ammo_tween.kill()
	if not low:
		_mag_label.add_theme_color_override("font_color", UiThemeHelper.CREAM_TEXT)
		_mag_label.modulate.a = 1.0
		return
	_mag_label.add_theme_color_override("font_color", UiThemeHelper.WARNING_RED)
	_low_ammo_tween = create_tween()
	_low_ammo_tween.set_loops()
	_low_ammo_tween.tween_property(_mag_label, "modulate:a", 0.35, 0.25)
	_low_ammo_tween.tween_property(_mag_label, "modulate:a", 1.0, 0.25)
