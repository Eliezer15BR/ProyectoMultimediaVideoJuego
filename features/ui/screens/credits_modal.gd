class_name CreditsModal
extends Control
## Modal de créditos del equipo de desarrollo y herramientas utilizadas.

signal closed

const PANEL_MIN_SIZE: Vector2 = Vector2(540.0, 380.0)
const FADE_DURATION: float = 0.18
const TEAM_CREDITS: Array[Array] = [
	["ELISEO", "Jugador, armas, pickups y Docmasita"],
	["LEONEL", "Enemigos base, Leojobs y Nivel 1"],
	["EDWIN", "Jefe ChuChus, Nivel 2, HUD y flujo de pantallas"],
	["JOEL", "Arte 3D, animaciones, audio y cinemáticas"],
]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


## Muestra los créditos con una transición suave.
func open_modal() -> void:
	visible = true
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "modulate:a", 1.0, FADE_DURATION)


## Oculta el modal y emite closed.
func close_modal() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.05, 0.80)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = PANEL_MIN_SIZE
	var style: StyleBoxFlat = UiThemeHelper.make_panel_style(
		Color(0.07, 0.09, 0.12, 0.96), UiThemeHelper.AMBER_TOP, 6, 2
	)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	_populate_panel(panel)


func _populate_panel(panel: PanelContainer) -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	var title: Label = UiThemeHelper.make_label(
		"CRÉDITOS", 28, UiThemeHelper.AMBER_TOP, UiThemeHelper.FONT_BLACK_OPS
	)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var subtitle: Label = UiThemeHelper.make_label(
		"LA CAPTURA DEL CHUCHUS", 15, UiThemeHelper.CREAM_TEXT
	)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)
	_build_team_list(vbox)
	_build_footer(vbox)


func _build_team_list(parent: VBoxContainer) -> void:
	var list: VBoxContainer = VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	parent.add_child(list)
	for entry: Array in TEAM_CREDITS:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		var name_lbl: Label = UiThemeHelper.make_label(
			entry[0] as String, 16, UiThemeHelper.AMBER_TOP
		)
		name_lbl.custom_minimum_size = Vector2(110.0, 0.0)
		row.add_child(name_lbl)
		var role_lbl: Label = UiThemeHelper.make_label(
			entry[1] as String, 15, UiThemeHelper.CREAM_TEXT, UiThemeHelper.FONT_CHAKRA_LIGHT
		)
		role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(role_lbl)
		list.add_child(row)


func _build_footer(parent: VBoxContainer) -> void:
	var tech: Label = UiThemeHelper.make_label(
		"Motor: Godot Engine 4.7 (GDScript) · Proyecto Multimedia",
		13,
		UiThemeHelper.MUTED_TEXT,
		UiThemeHelper.FONT_CHAKRA_LIGHT
	)
	tech.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(tech)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(row)
	var close_btn: Button = UiThemeHelper.make_tactical_button("CERRAR", true)
	close_btn.custom_minimum_size = Vector2(180.0, 42.0)
	close_btn.pressed.connect(close_modal)
	row.add_child(close_btn)
