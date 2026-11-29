class_name HudVitalBars
extends PanelContainer
## Barras de Chaleco (azul) y Vida (roja) con técnica de barra fantasma y pulso bajo 25%.

const ICON_HEALTH: String = "res://assets/ui_assets/weapons_img/cross.png"
const ICON_ARMOR: String = "res://assets/ui_assets/weapons_img/shield.png"

var _health_row: HBoxContainer
var _health_bar: ProgressBar
var _health_ghost: ProgressBar
var _health_value: Label
var _armor_bar: ProgressBar
var _armor_ghost: ProgressBar
var _armor_value: Label
var _health_tween: Tween
var _armor_tween: Tween
var _low_pulse_tween: Tween
var _is_low_health: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(310.0, 96.0)
	add_theme_stylebox_override("panel", UiThemeHelper.make_panel_style())
	_build_ui()
	set_armor(50, 100)
	set_health(100, 100)


## Actualiza la barra de vida y anima la barra fantasma al recibir daño o curación.
func set_health(current: int, maximum: int) -> void:
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	_health_value.text = "%d" % maxi(current, 0)
	_health_tween = _animate_bar(_health_bar, _health_ghost, pct, _health_tween)
	_update_low_health_pulse(current > 0 and pct <= 25.0)


## Actualiza la barra de chaleco antibalas con barra fantasma.
func set_armor(current: int, maximum: int) -> void:
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	_armor_value.text = "%d" % maxi(current, 0)
	_armor_tween = _animate_bar(_armor_bar, _armor_ghost, pct, _armor_tween)


func _build_ui() -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)

	var a_nodes: Dictionary = _create_row(
		ICON_ARMOR, UiThemeHelper.ARMOR_BLUE, UiThemeHelper.ARMOR_GHOST
	)
	_armor_bar = a_nodes["main"] as ProgressBar
	_armor_ghost = a_nodes["ghost"] as ProgressBar
	_armor_value = a_nodes["label"] as Label
	vbox.add_child(a_nodes["row"] as HBoxContainer)

	var h_nodes: Dictionary = _create_row(
		ICON_HEALTH, UiThemeHelper.HEALTH_RED, UiThemeHelper.HEALTH_GHOST
	)
	_health_row = h_nodes["row"] as HBoxContainer
	_health_bar = h_nodes["main"] as ProgressBar
	_health_ghost = h_nodes["ghost"] as ProgressBar
	_health_value = h_nodes["label"] as Label
	vbox.add_child(_health_row)


func _create_row(icon_path: String, main_col: Color, ghost_col: Color) -> Dictionary:
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	row.add_child(UiThemeHelper.make_icon(icon_path, Vector2(24.0, 24.0)))

	var stack: Control = Control.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.custom_minimum_size = Vector2(190.0, 18.0)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(stack)

	var ghost: ProgressBar = UiThemeHelper.make_bar(UiThemeHelper.BG_TRACK, ghost_col)
	var main: ProgressBar = UiThemeHelper.make_bar(Color.TRANSPARENT, main_col)
	stack.add_child(ghost)
	stack.add_child(main)

	var val_lbl: Label = UiThemeHelper.make_label("100", 18, UiThemeHelper.CREAM_TEXT)
	val_lbl.custom_minimum_size = Vector2(44.0, 0.0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val_lbl)
	return {"row": row, "ghost": ghost, "main": main, "label": val_lbl}


func _animate_bar(
	main: ProgressBar,
	ghost: ProgressBar,
	target_pct: float,
	prev_tween: Tween
) -> Tween:
	if prev_tween and prev_tween.is_valid():
		prev_tween.kill()
	var tw: Tween = create_tween()
	if target_pct < main.value:
		main.value = target_pct
		tw.tween_property(ghost, "value", target_pct, 0.35).set_trans(Tween.TRANS_QUAD)
	else:
		ghost.value = target_pct
		tw.tween_property(main, "value", target_pct, 0.28).set_trans(Tween.TRANS_QUAD)
	return tw


func _update_low_health_pulse(low: bool) -> void:
	if low == _is_low_health:
		return
	_is_low_health = low
	if _low_pulse_tween and _low_pulse_tween.is_valid():
		_low_pulse_tween.kill()
	if not low:
		_health_row.modulate = Color.WHITE
		return
	_low_pulse_tween = create_tween()
	_low_pulse_tween.set_loops()
	_low_pulse_tween.tween_property(_health_row, "modulate", Color(1.0, 0.45, 0.45), 0.42)
	_low_pulse_tween.tween_property(_health_row, "modulate", Color.WHITE, 0.42)
