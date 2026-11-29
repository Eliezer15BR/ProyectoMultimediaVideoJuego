class_name HudBossBar
extends PanelContainer
## Barra de vida del jefe arriba al centro (oculta por defecto, fade+slide y barra fantasma).

var _name_label: Label
var _phase_label: Label
var _main_bar: ProgressBar
var _ghost_bar: ProgressBar
var _ghost_tween: Tween
var _vis_tween: Tween
var _is_shown: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(520.0, 62.0)
	add_theme_stylebox_override(
		"panel",
		UiThemeHelper.make_panel_style(UiThemeHelper.BG_PANEL, Color(0.85, 0.24, 0.24, 0.8), 4, 2)
	)
	_build_ui()
	visible = false
	modulate.a = 0.0


## Muestra la barra del jefe con animación suave de entrada (fade + slide).
func show_boss(boss_name: String, current: int, maximum: int) -> void:
	_name_label.text = boss_name.to_upper()
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	_main_bar.value = pct
	_ghost_bar.value = pct
	if _is_shown:
		return
	_is_shown = true
	visible = true
	modulate.a = 0.0
	var target_y: float = position.y
	position.y = target_y - 24.0
	if _vis_tween and _vis_tween.is_valid():
		_vis_tween.kill()
	_vis_tween = create_tween()
	_vis_tween.set_parallel(true)
	_vis_tween.tween_property(self, "modulate:a", 1.0, 0.30)
	_vis_tween.tween_property(self, "position:y", target_y, 0.30).set_trans(Tween.TRANS_QUAD)


## Actualiza la vida del jefe (si estaba oculta, la muestra automáticamente).
func set_health(boss_name: String, current: int, maximum: int) -> void:
	if not _is_shown:
		show_boss(boss_name, current, maximum)
		return
	_name_label.text = boss_name.to_upper()
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	if _ghost_tween and _ghost_tween.is_valid():
		_ghost_tween.kill()
	_ghost_tween = create_tween()
	if pct < _main_bar.value:
		_main_bar.value = pct
		_ghost_tween.tween_property(_ghost_bar, "value", pct, 0.35).set_trans(Tween.TRANS_QUAD)
	else:
		_ghost_bar.value = pct
		_ghost_tween.tween_property(_main_bar, "value", pct, 0.25)
	if current <= 0:
		hide_boss()


## Actualiza el indicador de fase del jefe (ej. Fase 1, 2 o 3).
func set_phase(boss_name: String, phase: int) -> void:
	_name_label.text = boss_name.to_upper()
	_phase_label.text = "FASE %d" % maxi(phase, 1)


## Oculta la barra del jefe con desvanecimiento suave.
func hide_boss() -> void:
	if not _is_shown:
		return
	_is_shown = false
	if _vis_tween and _vis_tween.is_valid():
		_vis_tween.kill()
	_vis_tween = create_tween()
	_vis_tween.tween_property(self, "modulate:a", 0.0, 0.28)
	_vis_tween.tween_callback(_set_invisible)


func _set_invisible() -> void:
	visible = false


func _build_ui() -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)
	vbox.add_child(_build_header())

	var stack: Control = Control.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.custom_minimum_size = Vector2(0.0, 14.0)
	vbox.add_child(stack)
	_ghost_bar = UiThemeHelper.make_bar(UiThemeHelper.BG_TRACK, UiThemeHelper.HEALTH_GHOST)
	_main_bar = UiThemeHelper.make_bar(Color.TRANSPARENT, UiThemeHelper.HEALTH_RED)
	stack.add_child(_ghost_bar)
	stack.add_child(_main_bar)


func _build_header() -> HBoxContainer:
	var header: HBoxContainer = HBoxContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_label = UiThemeHelper.make_label("JEFE", 16, UiThemeHelper.CREAM_TEXT)
	header.add_child(_name_label)
	var spacer: Control = Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	_phase_label = UiThemeHelper.make_label("FASE 1", 13, UiThemeHelper.AMBER_TOP)
	header.add_child(_phase_label)
	return header
