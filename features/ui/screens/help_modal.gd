class_name HelpModal
extends Control
## Modal de ayuda con controles (docs/controles.md) y objetivos de los 2 niveles.

signal closed

const PANEL_MIN_SIZE: Vector2 = Vector2(580.0, 470.0)
const FADE_DURATION: float = 0.18
const CONTROLS_LIST: Array[Array] = [
	["WASD / Stick Izq.", "Moverse"],
	["Shift / L3", "Correr"],
	["Espacio / A", "Saltar"],
	["Ctrl / B", "Agacharse"],
	["Clic Izq. / RT", "Disparar o golpear"],
	["Clic Der. / LT", "Apuntar"],
	["R / X", "Recargar fusil"],
	["Q / Y", "Cambiar arma (Fusil / Cuerpo a cuerpo)"],
	["E / LB", "Recoger objeto"],
	["F / RB", "Activar Docmasita"],
	["Esc / Start", "Pausar partida"],
]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()


## Abre el modal con un fade suave.
func open_modal() -> void:
	visible = true
	modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "modulate:a", 1.0, FADE_DURATION)


## Oculta el modal y avisa al contenedor.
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
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	var title: Label = UiThemeHelper.make_label(
		"AYUDA Y CONTROLES", 26, UiThemeHelper.AMBER_TOP, UiThemeHelper.FONT_BLACK_OPS
	)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	_build_controls_grid(vbox)
	_build_mission_notes(vbox)
	_build_close_row(vbox)


func _build_controls_grid(parent: VBoxContainer) -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 4)
	parent.add_child(grid)
	for entry: Array in CONTROLS_LIST:
		var key_lbl: Label = UiThemeHelper.make_label(
			entry[0] as String, 14, UiThemeHelper.AMBER_TOP
		)
		key_lbl.custom_minimum_size = Vector2(180.0, 0.0)
		grid.add_child(key_lbl)
		var desc_lbl: Label = UiThemeHelper.make_label(
			entry[1] as String, 14, UiThemeHelper.CREAM_TEXT, UiThemeHelper.FONT_CHAKRA_LIGHT
		)
		desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(desc_lbl)


func _build_mission_notes(parent: VBoxContainer) -> void:
	var header: Label = UiThemeHelper.make_label(
		"OBJETIVO DE LA OPERACION", 15, UiThemeHelper.AMBER_TOP
	)
	parent.add_child(header)
	var text: String = (
		"Nivel 1 (Chapare): abre paso entre los enemigos, derrota a Leojobs y llega a la salida.\n"
		+ "Nivel 2 (Campamento): enfrenta al General ChuChus en sus 3 fases hasta capturarlo."
	)
	var body: Label = UiThemeHelper.make_label(
		text, 14, UiThemeHelper.MUTED_TEXT, UiThemeHelper.FONT_CHAKRA_LIGHT
	)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(body)


func _build_close_row(parent: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(row)
	var close_btn: Button = UiThemeHelper.make_tactical_button("CERRAR", true)
	close_btn.custom_minimum_size = Vector2(180.0, 42.0)
	close_btn.pressed.connect(close_modal)
	row.add_child(close_btn)
