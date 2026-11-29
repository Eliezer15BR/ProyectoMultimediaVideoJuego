class_name SettingsModal
extends Control
## Modal de configuraciones: Volumen Maestro, Sensibilidad del Mouse y Pantalla Completa.

signal settings_applied(settings: Dictionary)
signal closed

var _store: SettingsStore = SettingsStore.new()
var _volume_slider: HSlider
var _volume_val: Label
var _sens_slider: HSlider
var _sens_val: Label
var _fullscreen_check: CheckButton


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_store.load_from_disk()
	_build_ui()
	_sync_controls()


func open_modal() -> void:
	_sync_controls()
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18)

func close_modal() -> void:
	visible = false
	closed.emit()

func get_settings() -> Dictionary:
	return _store.data.duplicate()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.05, 0.78)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(460.0, 320.0)
	var st: StyleBoxFlat = UiThemeHelper.make_panel_style(
		Color(0.07, 0.09, 0.12, 0.96), UiThemeHelper.AMBER_TOP, 6, 2
	)
	panel.add_theme_stylebox_override("panel", st)
	center.add_child(panel)
	_populate_panel(panel)

func _populate_panel(panel: PanelContainer) -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)
	var title: Label = UiThemeHelper.make_label(
		"CONFIGURACIONES", 26, UiThemeHelper.AMBER_TOP, UiThemeHelper.FONT_BLACK_OPS
	)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	_build_sliders(vbox)
	_build_fullscreen_row(vbox)
	_build_buttons(vbox)

func _build_sliders(vbox: VBoxContainer) -> void:
	var vol_row: HBoxContainer = _make_slider_row("Volumen Maestro", 0.0, 1.0, 0.05)
	_volume_slider = vol_row.get_meta("slider") as HSlider
	_volume_val = vol_row.get_meta("val_label") as Label
	_volume_slider.value_changed.connect(
		func(v: float) -> void: _volume_val.text = "%d%%" % int(round(v * 100.0))
	)
	vbox.add_child(vol_row)
	var sens_row: HBoxContainer = _make_slider_row("Sensibilidad Mouse", 0.0005, 0.006, 0.0002)
	_sens_slider = sens_row.get_meta("slider") as HSlider
	_sens_val = sens_row.get_meta("val_label") as Label
	_sens_slider.value_changed.connect(
		func(v: float) -> void: _sens_val.text = "%.4f" % v
	)
	vbox.add_child(sens_row)


func _make_slider_row(title: String, min_v: float, max_v: float, step_v: float) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var lbl: Label = UiThemeHelper.make_label(title, 16, UiThemeHelper.CREAM_TEXT)
	lbl.custom_minimum_size = Vector2(165.0, 0.0)
	row.add_child(lbl)
	var slider: HSlider = HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	var val_lbl: Label = UiThemeHelper.make_label("0", 15, UiThemeHelper.MUTED_TEXT)
	val_lbl.custom_minimum_size = Vector2(64.0, 0.0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val_lbl)
	row.set_meta("slider", slider)
	row.set_meta("val_label", val_lbl)
	return row


func _build_fullscreen_row(vbox: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	var lbl: Label = UiThemeHelper.make_label("Pantalla Completa", 16, UiThemeHelper.CREAM_TEXT)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)
	_fullscreen_check = CheckButton.new()
	row.add_child(_fullscreen_check)
	vbox.add_child(row)


func _build_buttons(vbox: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var save_btn: Button = UiThemeHelper.make_tactical_button("GUARDAR", true)
	save_btn.custom_minimum_size = Vector2(160.0, 44.0)
	save_btn.pressed.connect(_on_save_pressed)
	row.add_child(save_btn)
	var close_btn: Button = UiThemeHelper.make_tactical_button("CERRAR", false)
	close_btn.custom_minimum_size = Vector2(140.0, 44.0)
	close_btn.pressed.connect(close_modal)
	row.add_child(close_btn)
	vbox.add_child(row)


func _on_save_pressed() -> void:
	_store.data["master_volume"] = _volume_slider.value
	_store.data["mouse_sensitivity"] = _sens_slider.value
	_store.data["fullscreen"] = _fullscreen_check.button_pressed
	_store.apply_system()
	_store.save_to_disk()
	settings_applied.emit(get_settings())
	close_modal()

func _sync_controls() -> void:
	_volume_slider.value = float(_store.data["master_volume"])
	_sens_slider.value = float(_store.data["mouse_sensitivity"])
	_fullscreen_check.button_pressed = bool(_store.data["fullscreen"])
	_volume_val.text = "%d%%" % int(round(_volume_slider.value * 100.0))
	_sens_val.text = "%.4f" % _sens_slider.value
