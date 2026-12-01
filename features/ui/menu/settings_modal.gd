class_name SettingsModal
extends Control
## Ventana de configuraciones: volumen, sensibilidad del mouse y pantalla completa.
## Los nodos están en settings_modal.tscn; este script lee y guarda los valores
## con SettingsStore. La usan el menú principal y el menú de pausa.

signal settings_applied(settings: Dictionary)
signal closed

var _store: SettingsStore = SettingsStore.new()

@onready var _volume_slider: HSlider = %VolumeSlider
@onready var _volume_val: Label = %VolumeVal
@onready var _sens_slider: HSlider = %SensSlider
@onready var _sens_val: Label = %SensVal
@onready var _fullscreen_check: CheckButton = %FullscreenCheck


func _ready() -> void:
	_store.load_from_disk()
	_volume_slider.value_changed.connect(_update_value_labels.unbind(1))
	_sens_slider.value_changed.connect(_update_value_labels.unbind(1))
	%BtnGuardar.pressed.connect(_on_save_pressed)
	%BtnCerrar.pressed.connect(close_modal)
	_sync_controls()


func open_modal() -> void:
	_sync_controls()
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18)


func close_modal() -> void:
	visible = false
	closed.emit()


func get_settings() -> Dictionary:
	return _store.data.duplicate()


func _on_save_pressed() -> void:
	_store.data["master_volume"] = _volume_slider.value
	_store.data["mouse_sensitivity"] = _sens_slider.value
	_store.data["fullscreen"] = _fullscreen_check.button_pressed
	_store.apply_system()
	_store.save_to_disk()
	settings_applied.emit(get_settings())
	close_modal()


## Pone en los controles los valores guardados.
func _sync_controls() -> void:
	_volume_slider.value = float(_store.data["master_volume"])
	_sens_slider.value = float(_store.data["mouse_sensitivity"])
	_fullscreen_check.button_pressed = bool(_store.data["fullscreen"])
	_update_value_labels()


func _update_value_labels() -> void:
	_volume_val.text = "%d%%" % int(round(_volume_slider.value * 100.0))
	_sens_val.text = "%.4f" % _sens_slider.value
