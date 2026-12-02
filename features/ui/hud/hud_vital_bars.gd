class_name HudVitalBars
extends PanelContainer
## Barras de Chaleco (azul) y Vida (roja) abajo a la izquierda.
## Los nodos están en hud.tscn (VitalBars). Este script solo anima:
## barra "fantasma" que baja despacio al recibir daño y pulso rojo bajo 25 %.

## Por debajo de este porcentaje de vida la fila de vida parpadea en rojo.
const LOW_HEALTH_PCT: float = 25.0

var _health_tween: Tween
var _armor_tween: Tween
var _low_pulse_tween: Tween
var _is_low_health: bool = false

@onready var _health_row: HBoxContainer = %HealthRow
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _health_ghost: ProgressBar = %HealthGhost
@onready var _health_value: Label = %HealthValue
@onready var _armor_bar: ProgressBar = %ArmorBar
@onready var _armor_ghost: ProgressBar = %ArmorGhost
@onready var _armor_value: Label = %ArmorValue


## Actualiza la barra de vida y anima la barra fantasma al recibir daño o curación.
func set_health(current: int, maximum: int) -> void:
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	_health_value.text = "%d" % maxi(current, 0)
	_health_tween = _animate_bar(_health_bar, _health_ghost, pct, _health_tween)
	_update_low_health_pulse(current > 0 and pct <= LOW_HEALTH_PCT)


## Actualiza la barra de chaleco antibalas con barra fantasma.
func set_armor(current: int, maximum: int) -> void:
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	_armor_value.text = "%d" % maxi(current, 0)
	_armor_tween = _animate_bar(_armor_bar, _armor_ghost, pct, _armor_tween)


## Si baja, la barra principal salta y la fantasma la sigue despacio; si sube, al revés.
func _animate_bar(
	main: ProgressBar, ghost: ProgressBar, target_pct: float, prev_tween: Tween
) -> Tween:
	if prev_tween and prev_tween.is_valid():
		prev_tween.kill()
	var tw: Tween = create_tween()
	if target_pct < main.value:
		main.value = target_pct
		tw.tween_property(ghost, "value", target_pct, 0.35).set_trans(Tween.TRANS_QUAD)
	else:
		ghost.value = target_pct
		tw.tween_property(main, "value", target_pct, 0.28).set_trans(Tween.TRANS_QUAD)
	return tw


func _update_low_health_pulse(low: bool) -> void:
	if low == _is_low_health:
		return
	_is_low_health = low
	if _low_pulse_tween and _low_pulse_tween.is_valid():
		_low_pulse_tween.kill()
	if not low:
		_health_row.modulate = Color.WHITE
		return
	_low_pulse_tween = create_tween()
	_low_pulse_tween.set_loops()
	_low_pulse_tween.tween_property(_health_row, "modulate", Color(1.0, 0.45, 0.45), 0.42)
	_low_pulse_tween.tween_property(_health_row, "modulate", Color.WHITE, 0.42)
