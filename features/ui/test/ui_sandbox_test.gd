extends Control
## Escena sandbox aislada para probar visualmente HUD, Docmasita y Menú sin gameplay.

const HUD_SCENE_PATH: String = "res://features/ui/hud/hud.tscn"

var _state: UiSandboxState


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_backdrop()
	var hud: GameHud = _setup_hud()
	_state = UiSandboxState.new(self, hud)
	_build_debug_panel()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot"):
		_state.shoot()
	elif event.is_action_pressed("reload"):
		_state.reload()
	elif event.is_action_pressed("switch_weapon"):
		_state.switch_weapon()
	elif event.is_action_pressed("use_docmasita"):
		_state.hud.trigger_docmasita(10.0)
	elif event.is_action_pressed("aim"):
		_state.toggle_ads()


func _build_backdrop() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.14, 0.17, 0.21, 1.0)
	add_child(bg)
	var hint: Label = UiThemeHelper.make_label(
		"UI SANDBOX TEST — Usa los botones o Clic/R/Q/F/ClicDer",
		14,
		UiThemeHelper.MUTED_TEXT
	)
	UiThemeHelper.set_box_rect(
		hint, Vector4(0.5, 0.0, 0.5, 0.0), Vector4(-240.0, 96.0, 240.0, 120.0)
	)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)


func _setup_hud() -> GameHud:
	var hud: GameHud = get_node_or_null("GameHud") as GameHud
	if hud == null:
		if ResourceLoader.exists(HUD_SCENE_PATH):
			var packed: PackedScene = load(HUD_SCENE_PATH) as PackedScene
			hud = packed.instantiate() as GameHud if packed != null else GameHud.new()
		else:
			hud = GameHud.new()
		hud.name = "GameHud"
		add_child(hud)
	hud.auto_connect_events = false
	return hud


func _build_debug_panel() -> void:
	var panel: PanelContainer = PanelContainer.new()
	UiThemeHelper.set_box_rect(panel, Vector4.ZERO, Vector4(14.0, 14.0, 344.0, 290.0))
	panel.add_theme_stylebox_override("panel", UiThemeHelper.make_panel_style())
	add_child(panel)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	col.add_child(UiThemeHelper.make_label("PRUEBAS UI", 14, UiThemeHelper.AMBER_TOP))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	col.add_child(grid)
	for item: Array in _button_specs():
		_add_btn(grid, item[0] as String, item[1] as Callable)


func _button_specs() -> Array[Array]:
	return [
		["Daño -20 HP", _state.apply_damage.bind(20)],
		["Daño -60 HP", _state.apply_damage.bind(60)],
		["Curar +30 HP", _state.heal],
		["Chaleco +25", _state.add_armor],
		["Disparar", _state.shoot],
		["Recargar (2s)", _state.reload],
		["Cambiar Arma", _state.switch_weapon],
		["Toggle ADS", _state.toggle_ads],
		["Hitmarker", _state.hud.trigger_hitmarker.bind(false)],
		["Toggle [E] Aviso", _state.toggle_prompt],
		["Mostrar Leojobs", _state.show_boss.bind("LEOJOBS", 500)],
		["Mostrar ChuChus", _state.show_boss.bind("GENERAL CHUCHUS", 1000)],
		["Dañar Jefe -120", _state.damage_boss],
		["Ocultar Jefe", _state.hud.hide_boss_bar],
		["Dar Docmasita", _state.hud.set_docmasita_available.bind(true)],
		["Activar Docmasita 10s", _state.hud.trigger_docmasita.bind(10.0)],
		["Abrir Menú Principal", _state.toggle_menu],
	]


func _add_btn(parent: Container, text: String, cb: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(150.0, 24.0)
	btn.add_theme_font_size_override("font_size", 12)
	btn.pressed.connect(cb)
	parent.add_child(btn)
