class_name ScreenUiHelper
extends RefCounted
## Utilidades compartidas por las pantallas de flujo (fondos, fades, modales y config).

const CONFIG_PATH: String = "res://data/ui/screens_flow.tres"
const BG_DIM: Color = Color(0.02, 0.03, 0.05, 0.78)
const BG_MODAL: Color = Color(0.07, 0.09, 0.12, 0.96)
const BG_FALLBACK_DARK: Color = Color(0.05, 0.07, 0.10, 1.0)
const BG_FALLBACK_DANGER: Color = Color(0.05, 0.03, 0.04, 0.96)
const BG_FALLBACK_VICTORY: Color = Color(0.08, 0.07, 0.04, 0.96)
const BG_CARD_DARK: Color = Color(0.05, 0.07, 0.10, 0.88)
const BG_CARD_DANGER: Color = Color(0.05, 0.05, 0.07, 0.84)
const PANEL_RADIUS: int = 6
const PANEL_BORDER_WIDTH: int = 2


## Carga la configuración editable desde data/ui/screens_flow.tres.
static func load_config() -> ScreenFlowConfig:
	var cfg: ScreenFlowConfig = load(CONFIG_PATH) as ScreenFlowConfig
	return cfg if cfg != null else ScreenFlowConfig.new()


## Agrega fondo oscuro de respaldo e imagen a pantalla completa si existe.
## Devuelve true si la imagen se cargó correctamente.
static func add_screen_background(
	parent: Control, image_path: String, fallback_color: Color
) -> bool:
	var fallback: ColorRect = ColorRect.new()
	fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fallback.color = fallback_color
	parent.add_child(fallback)
	if not ResourceLoader.exists(image_path):
		return false
	var tex: Texture2D = load(image_path) as Texture2D
	if tex == null:
		return false
	var bg: TextureRect = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	parent.add_child(bg)
	return true


## Muestra un control con transición de opacidad compatible con pausa.
static func fade_in(ctrl: Control, duration: float) -> void:
	ctrl.visible = true
	ctrl.modulate.a = 0.0
	var tw: Tween = ctrl.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(ctrl, "modulate:a", 1.0, duration)


## Crea un PanelContainer táctico con fondo, borde y radio unificados.
static func make_card_panel(bg_color: Color, border_color: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = UiThemeHelper.make_panel_style(
		bg_color, border_color, PANEL_RADIUS, PANEL_BORDER_WIDTH
	)
	panel.add_theme_stylebox_override("panel", style)
	return panel


## Construye un modal centrado con fondo atenuado y panel táctico ámbar.
static func build_centered_modal(parent: Control, min_size: Vector2) -> PanelContainer:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = BG_DIM
	parent.add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var panel: PanelContainer = make_card_panel(BG_MODAL, UiThemeHelper.AMBER_TOP)
	panel.custom_minimum_size = min_size
	center.add_child(panel)
	return panel
