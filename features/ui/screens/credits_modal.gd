class_name CreditsModal
extends Control
## Modal de créditos del equipo de desarrollo y herramientas utilizadas.

signal closed

const PANEL_MIN_SIZE: Vector2 = Vector2(540.0, 380.0)
const NAME_COL_WIDTH: float = 110.0
const CLOSE_BTN_SIZE: Vector2 = Vector2(180.0, 42.0)
const TEAM_CREDITS: Array[Array] = [
	["ELISEO", "Jugador, armas, pickups y Docmasita"],
	["LEONEL", "Enemigos base, Leojobs y Nivel 1"],
	["EDWIN", "Jefe ChuChus, Nivel 2, HUD y flujo de pantallas"],
	["JOEL", "Arte 3D, animaciones, audio y cinemáticas"],
]

var _config: ScreenFlowConfig


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_config = ScreenUiHelper.load_config()
	var panel: PanelContainer = ScreenUiHelper.build_centered_modal(self, PANEL_MIN_SIZE)
	_populate_panel(panel)


## Muestra los créditos con una transición suave.
func open_modal() -> void:
	ScreenUiHelper.fade_in(self, _config.modal_fade_seconds)


## Oculta el modal y emite closed.
func close_modal() -> void:
	visible = false
	closed.emit()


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
		name_lbl.custom_minimum_size = Vector2(NAME_COL_WIDTH, 0.0)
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
	close_btn.custom_minimum_size = CLOSE_BTN_SIZE
	close_btn.pressed.connect(close_modal)
	row.add_child(close_btn)
