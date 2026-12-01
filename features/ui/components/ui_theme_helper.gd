class_name UiThemeHelper
extends RefCounted
## Colores de la UI y dos utilidades que se usan en tiempo de juego.
## El aspecto de cada pantalla está en su .tscn (se edita en el editor).

const FONT_CHAKRA_BOLD: Font = preload(
	"res://assets/ui_assets/fonts/Chakra_Petch/ChakraPetch-Bold.ttf"
)

const BG_PANEL: Color = Color(0.06, 0.08, 0.11, 0.82)
const BORDER_SUBTLE: Color = Color(0.28, 0.34, 0.42, 0.75)
const AMBER_TOP: Color = Color(1.0, 0.718, 0.302, 1.0)
const CREAM_TEXT: Color = Color(0.961, 0.933, 0.839, 1.0)
const WARNING_RED: Color = Color(1.0, 0.25, 0.25, 1.0)
const MUTED_TEXT: Color = Color(0.68, 0.73, 0.80, 1.0)


## Estilo de panel oscuro con borde (la casilla Docmasita cambia su borde con esto).
static func make_panel_style(
	bg: Color = BG_PANEL, border: Color = BORDER_SUBTLE, radius: int = 4, border_w: int = 1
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


## Etiqueta con la fuente del juego (la usa la escena de prueba de UI).
static func make_label(text: String, font_size: int = 16, color: Color = CREAM_TEXT) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT_CHAKRA_BOLD)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


## Anclas y márgenes en una sola llamada (la usa la escena de prueba de UI).
static func set_box_rect(ctrl: Control, anchors: Vector4, offsets: Vector4) -> void:
	ctrl.anchor_left = anchors.x
	ctrl.anchor_top = anchors.y
	ctrl.anchor_right = anchors.z
	ctrl.anchor_bottom = anchors.w
	ctrl.offset_left = offsets.x
	ctrl.offset_top = offsets.y
	ctrl.offset_right = offsets.z
	ctrl.offset_bottom = offsets.w
