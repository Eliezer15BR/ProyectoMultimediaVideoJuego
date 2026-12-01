class_name HudBossBar
extends PanelContainer
## Barra de vida del jefe arriba al centro (oculta hasta que aparece un jefe).
## Los nodos están en hud.tscn (BossBar). Este script solo la muestra, la
## anima (barra fantasma) y la oculta cuando el jefe muere.

var _ghost_tween: Tween
var _vis_tween: Tween
var _is_shown: bool = false

@onready var _name_label: Label = %NameLabel
@onready var _phase_label: Label = %PhaseLabel
@onready var _main_bar: ProgressBar = %MainBar
@onready var _ghost_bar: ProgressBar = %GhostBar


## Actualiza la vida del jefe (si estaba oculta, la muestra primero).
func set_health(boss_name: String, current: int, maximum: int) -> void:
	_name_label.text = boss_name.to_upper()
	var pct: float = clampf(float(current) / float(maxi(maximum, 1)) * 100.0, 0.0, 100.0)
	if not _is_shown:
		_main_bar.value = pct
		_ghost_bar.value = pct
		_show()
		return
	if _ghost_tween and _ghost_tween.is_valid():
		_ghost_tween.kill()
	_ghost_tween = create_tween()
	if pct < _main_bar.value:
		_main_bar.value = pct
		_ghost_tween.tween_property(_ghost_bar, "value", pct, 0.35).set_trans(Tween.TRANS_QUAD)
	else:
		_ghost_bar.value = pct
		_ghost_tween.tween_property(_main_bar, "value", pct, 0.25)
	if current <= 0:
		_hide()


## Actualiza el indicador de fase del jefe (ej. Fase 1, 2 o 3).
func set_phase(boss_name: String, phase: int) -> void:
	_name_label.text = boss_name.to_upper()
	_phase_label.text = "FASE %d" % maxi(phase, 1)


## Aparece con desvanecimiento y bajando un poco desde arriba.
func _show() -> void:
	_is_shown = true
	visible = true
	modulate.a = 0.0
	var target_y: float = position.y
	position.y = target_y - 24.0
	if _vis_tween and _vis_tween.is_valid():
		_vis_tween.kill()
	_vis_tween = create_tween()
	_vis_tween.set_parallel(true)
	_vis_tween.tween_property(self, "modulate:a", 1.0, 0.30)
	_vis_tween.tween_property(self, "position:y", target_y, 0.30).set_trans(Tween.TRANS_QUAD)


## Se desvanece y queda oculta.
func _hide() -> void:
	_is_shown = false
	if _vis_tween and _vis_tween.is_valid():
		_vis_tween.kill()
	_vis_tween = create_tween()
	_vis_tween.tween_property(self, "modulate:a", 0.0, 0.28)
	_vis_tween.tween_callback(func() -> void: visible = false)
