class_name HudDocmasitaSlot
extends PanelContainer
## Casilla de la Docmasita en el HUD: VACÍO (gris), LISTA (borde azul, tecla F)
## o ACTIVA (borde morado con cuenta regresiva).
## Los nodos están en hud.tscn (DocmasitaSlot). Este script solo cambia su estado.

const COLOR_READY_BORDER: Color = Color(0.32, 0.72, 1.0, 0.95)
const COLOR_ACTIVE_BORDER: Color = Color(0.68, 0.34, 1.0, 1.0)

var _is_active: bool = false
var _remaining: float = 0.0
var _duration: float = 10.0
var _pulse_tween: Tween

@onready var _icon: TextureRect = %Icon
@onready var _key_label: Label = %KeyLabel
@onready var _status_label: Label = %StatusLabel
@onready var _timer_bar: ProgressBar = %TimerBar


func _ready() -> void:
	set_available(false)


func _process(delta: float) -> void:
	if not _is_active:
		return
	_remaining = maxf(_remaining - delta, 0.0)
	_timer_bar.value = (_remaining / maxf(_duration, 0.01)) * 100.0
	_status_label.text = "%.1fs" % _remaining
	if _remaining <= 0.0:
		_is_active = false
		set_available(false)


## Cambia entre bloqueado (gris) y disponible (iluminado, parpadeando).
func set_available(available: bool) -> void:
	if _is_active:
		return
	_stop_pulse()
	_timer_bar.visible = false
	if available:
		_apply_ready_visual()
	else:
		_apply_locked_visual()


## Inicia la barra y el contador regresivo cuando el jugador activa la Docmasita.
func start_active_countdown(duration: float = 10.0) -> void:
	_stop_pulse()
	_is_active = true
	_duration = maxf(duration, 0.1)
	_remaining = _duration
	_timer_bar.visible = true
	_timer_bar.value = 100.0
	_icon.modulate = Color.WHITE
	_status_label.text = "%.1fs" % _remaining
	_status_label.add_theme_color_override("font_color", Color(0.75, 0.60, 1.0))
	_set_border(COLOR_ACTIVE_BORDER, 2)


func _apply_ready_visual() -> void:
	_icon.modulate = Color.WHITE
	_key_label.modulate = Color.WHITE
	_status_label.text = "LISTA"
	_status_label.add_theme_color_override("font_color", Color(0.45, 0.88, 1.0))
	_set_border(COLOR_READY_BORDER, 2)
	_pulse_tween = create_tween()
	_pulse_tween.set_loops()
	_pulse_tween.tween_property(_icon, "modulate:a", 0.72, 0.65)
	_pulse_tween.tween_property(_icon, "modulate:a", 1.0, 0.65)


func _apply_locked_visual() -> void:
	_icon.modulate = Color(0.38, 0.40, 0.44, 0.45)
	_key_label.modulate = Color(0.55, 0.55, 0.55, 0.55)
	_status_label.text = "VACÍO"
	_status_label.add_theme_color_override("font_color", UiThemeHelper.MUTED_TEXT)
	_set_border(UiThemeHelper.BORDER_SUBTLE, 1)


func _set_border(color: Color, width: int) -> void:
	add_theme_stylebox_override(
		"panel", UiThemeHelper.make_panel_style(UiThemeHelper.BG_PANEL, color, 6, width)
	)


func _stop_pulse() -> void:
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
