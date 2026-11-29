class_name HudCrosshair
extends Control
## Retícula dinámica de 4 ColorRect, hitmarker breve y aviso discreto de interacción [E].

const BASE_GAP: float = 10.0
const ADS_GAP: float = 4.0
const MOVE_EXTRA: float = 6.0

var _reticle_root: Control
var _ticks: Array[ColorRect] = []
var _hit_root: Control
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _is_aiming: bool = false
var _is_moving: bool = false
var _recoil: float = 0.0
var _current_gap: float = BASE_GAP
var _hit_tween: Tween
var _prompt_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_reticle()
	_build_hitmarker()
	_build_prompt()


func _process(delta: float) -> void:
	_recoil = maxf(_recoil - 42.0 * delta, 0.0)
	var target: float = ADS_GAP if _is_aiming else BASE_GAP
	if _is_moving:
		target += MOVE_EXTRA * (0.45 if _is_aiming else 1.0)
	_current_gap = lerpf(_current_gap, target + _recoil, clampf(16.0 * delta, 0.0, 1.0))
	_apply_gap(_current_gap)


func set_aiming(aiming: bool) -> void:
	_is_aiming = aiming


func set_moving(moving: bool) -> void:
	_is_moving = moving


func trigger_shot() -> void:
	_recoil = minf(_recoil + 7.5, 16.0)


func trigger_hitmarker(is_kill: bool = false) -> void:
	if _hit_tween and _hit_tween.is_valid():
		_hit_tween.kill()
	_hit_root.visible = true
	_hit_root.modulate = Color(1.0, 0.28, 0.28, 1.0) if is_kill else Color.WHITE
	_hit_root.scale = Vector2(1.25, 1.25)
	_hit_tween = create_tween()
	_hit_tween.set_parallel(true)
	_hit_tween.tween_property(_hit_root, "scale", Vector2.ONE, 0.14)
	_hit_tween.tween_property(_hit_root, "modulate:a", 0.0, 0.16)
	_hit_tween.chain().tween_callback(func() -> void: _hit_root.visible = false)


func show_interact_prompt(text: String) -> void:
	_prompt_label.text = text
	_prompt_panel.visible = true
	if _prompt_tween and _prompt_tween.is_valid():
		_prompt_tween.kill()
	_prompt_tween = create_tween()
	_prompt_tween.tween_property(_prompt_panel, "modulate:a", 1.0, 0.18)


func hide_interact_prompt() -> void:
	if _prompt_tween and _prompt_tween.is_valid():
		_prompt_tween.kill()
	_prompt_tween = create_tween()
	_prompt_tween.tween_property(_prompt_panel, "modulate:a", 0.0, 0.15)
	_prompt_tween.tween_callback(func() -> void: _prompt_panel.visible = false)


func _build_reticle() -> void:
	_reticle_root = Control.new()
	_reticle_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reticle_root.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	add_child(_reticle_root)
	for sz: Vector2 in [Vector2(2, 10), Vector2(2, 10), Vector2(10, 2), Vector2(10, 2)]:
		_ticks.append(_make_tick(sz))
	_apply_gap(BASE_GAP)


func _make_tick(tick_size: Vector2) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.size = tick_size
	rect.color = Color(0.95, 0.98, 1.0, 0.94)
	var border: ReferenceRect = ReferenceRect.new()
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.border_color = Color(0.0, 0.0, 0.0, 0.85)
	border.border_width = 1.0
	border.editor_only = false
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.add_child(border)
	_reticle_root.add_child(rect)
	return rect


func _apply_gap(gap: float) -> void:
	_ticks[0].position = Vector2(-1.0, -gap - 10.0)
	_ticks[1].position = Vector2(-1.0, gap)
	_ticks[2].position = Vector2(-gap - 10.0, -1.0)
	_ticks[3].position = Vector2(gap, -1.0)


func _build_hitmarker() -> void:
	_hit_root = Control.new()
	_hit_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_root.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hit_root.visible = false
	add_child(_hit_root)
	for angle: float in [45.0, 135.0, 225.0, 315.0]:
		var holder: Control = Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.rotation_degrees = angle
		var line: ColorRect = ColorRect.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.size = Vector2(2.0, 8.0)
		line.position = Vector2(-1.0, -15.0)
		holder.add_child(line)
		_hit_root.add_child(holder)


func _build_prompt() -> void:
	_prompt_panel = PanelContainer.new()
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.visible = false
	_prompt_panel.modulate.a = 0.0
	UiThemeHelper.set_box_rect(
		_prompt_panel, Vector4(0.5, 1.0, 0.5, 1.0), Vector4(-160.0, -155.0, 160.0, -118.0)
	)
	_prompt_panel.add_theme_stylebox_override("panel", UiThemeHelper.make_panel_style())
	add_child(_prompt_panel)
	_prompt_label = UiThemeHelper.make_label("[E] Recoger", 16, UiThemeHelper.CREAM_TEXT)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_panel.add_child(_prompt_label)
