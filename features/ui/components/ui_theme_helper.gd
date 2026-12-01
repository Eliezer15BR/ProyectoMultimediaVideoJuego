class_name UiThemeHelper
extends RefCounted
## Utilidades visuales, rutas de assets y fábrica de estilos tácticos para la UI.

const FONT_BLACK_OPS: String = (
	"res://assets/ui_assets/fonts/Black_Ops_One/BlackOpsOne-Regular.ttf"
)
const FONT_CHAKRA_BOLD: String = (
	"res://assets/ui_assets/fonts/Chakra_Petch/ChakraPetch-Bold.ttf"
)
const FONT_CHAKRA_LIGHT: String = (
	"res://assets/ui_assets/fonts/Chakra_Petch/ChakraPetch-Light.ttf"
)

const BG_PANEL: Color = Color(0.06, 0.08, 0.11, 0.82)
const BG_TRACK: Color = Color(0.11, 0.13, 0.17, 0.90)
const BORDER_SUBTLE: Color = Color(0.28, 0.34, 0.42, 0.75)
const HEALTH_RED: Color = Color(0.90, 0.22, 0.21, 1.0)
const HEALTH_GHOST: Color = Color(0.98, 0.82, 0.35, 0.92)
const ARMOR_BLUE: Color = Color(0.16, 0.71, 0.96, 1.0)
const ARMOR_GHOST: Color = Color(0.84, 0.94, 1.0, 0.92)
const AMBER_TOP: Color = Color(1.0, 0.718, 0.302, 1.0)
const AMBER_BOTTOM: Color = Color(0.961, 0.620, 0.176, 1.0)
const CREAM_TEXT: Color = Color(0.961, 0.933, 0.839, 1.0)
const WARNING_RED: Color = Color(1.0, 0.25, 0.25, 1.0)
const MUTED_TEXT: Color = Color(0.68, 0.73, 0.80, 1.0)
## Clic de todos los botones tácticos.
const CLICK_SOUND: SoundSet = preload("res://data/audio/ui_click.tres")


## Carga una fuente TTF/OTF desde disco.
static func load_font(path: String) -> Font:
	return load(path) as Font


## Crea un StyleBoxFlat para paneles oscuros semitransparentes.
static func make_panel_style(
	bg: Color = BG_PANEL,
	border: Color = BORDER_SUBTLE,
	radius: int = 4,
	border_w: int = 1
) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


## Crea un StyleBoxFlat simple para barras de progreso.
static func make_bar_style(fill_color: Color, radius: int = 2) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill_color
	style.set_corner_radius_all(radius)
	return style


## Crea un ProgressBar sin porcentaje y con estilos de fondo y relleno.
static func make_bar(bg_col: Color, fill_col: Color, val: float = 100.0) -> ProgressBar:
	var bar: ProgressBar = ProgressBar.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar.show_percentage = false
	bar.value = val
	bar.add_theme_stylebox_override("background", make_bar_style(bg_col))
	bar.add_theme_stylebox_override("fill", make_bar_style(fill_col))
	return bar


## Crea un TextureRect de ícono que mantiene proporción y no bloquea clics.
static func make_icon(path: String, min_size: Vector2) -> TextureRect:
	var icon: TextureRect = TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not path.is_empty():
		icon.texture = load(path) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = min_size
	return icon


## Crea una etiqueta con fuente Chakra Petch o Black Ops One.
static func make_label(
	text: String,
	font_size: int = 16,
	color: Color = CREAM_TEXT,
	font_path: String = FONT_CHAKRA_BOLD
) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", load_font(font_path))
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## Crea un botón táctico estilizado para menús o modales.
static func make_tactical_button(text: String, primary: bool = false) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(280.0, 52.0)
	btn.add_theme_font_override("font", load_font(FONT_CHAKRA_BOLD))
	btn.add_theme_font_size_override("font_size", 22 if primary else 18)
	var base: Color = Color(0.88, 0.54, 0.14, 0.94) if primary else Color(0.08, 0.10, 0.14, 0.88)
	var hov: Color = Color(1.0, 0.67, 0.22, 1.0) if primary else Color(0.14, 0.18, 0.25, 0.96)
	var bdr: Color = AMBER_TOP if primary else BORDER_SUBTLE
	var txt: Color = Color(0.08, 0.06, 0.04, 1.0) if primary else CREAM_TEXT
	btn.add_theme_color_override("font_color", txt)
	btn.add_theme_color_override("font_hover_color", txt)
	btn.add_theme_color_override("font_focus_color", txt)
	btn.add_theme_stylebox_override("normal", make_panel_style(base, bdr, 4, 2))
	btn.add_theme_stylebox_override("hover", make_panel_style(hov, Color.WHITE, 4, 2))
	btn.add_theme_stylebox_override("focus", make_panel_style(hov, AMBER_TOP, 4, 2))
	btn.add_theme_stylebox_override("pressed", make_panel_style(base.darkened(0.2), bdr, 4, 2))
	btn.pressed.connect(func() -> void: Sfx.play_2d(CLICK_SOUND, btn))
	return btn


## Aplica anclas y márgenes a un control en una sola llamada.
static func set_box_rect(ctrl: Control, anchors: Vector4, offsets: Vector4) -> void:
	ctrl.anchor_left = anchors.x
	ctrl.anchor_top = anchors.y
	ctrl.anchor_right = anchors.z
	ctrl.anchor_bottom = anchors.w
	ctrl.offset_left = offsets.x
	ctrl.offset_top = offsets.y
	ctrl.offset_right = offsets.z
	ctrl.offset_bottom = offsets.w
