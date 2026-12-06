class_name FadeCurtain
extends ColorRect
## Cortina negra a pantalla completa para los fundidos de las cinemáticas.
## Mientras oscurece, también baja la música. La crea FlowOverlay.

const MUSIC_BUS_NAME: String = "Music"
const MUTED_DB: float = -40.0
const MIN_FADE_SECONDS: float = 0.05

## True desde que empieza a oscurecer hasta que se limpia la cortina.
var is_fading: bool = false
var _tween: Tween = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color.BLACK
	clear()


## Espera delay, funde a negro bajando la música, espera hold_time y llama on_done.
func fade_to_black(delay: float, fade_time: float, hold_time: float, on_done: Callable) -> void:
	if is_fading:
		return
	is_fading = true
	_kill_tween()
	visible = true
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	_tween = create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if delay > 0.0:
		_tween.tween_interval(delay)
	var fade_dur: float = maxf(fade_time, MIN_FADE_SECONDS)
	_tween.tween_property(self, "modulate:a", 1.0, fade_dur)
	_tween.parallel().tween_method(_set_music_db, _get_music_db(), MUTED_DB, fade_dur)
	if hold_time > 0.0:
		_tween.tween_interval(hold_time)
	_tween.tween_callback(on_done)


## Oculta la cortina y devuelve la música a su volumen normal.
func clear() -> void:
	_kill_tween()
	is_fading = false
	visible = false
	modulate.a = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_music_db(0.0)


func _kill_tween() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


func _get_music_db() -> float:
	var idx: int = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	return AudioServer.get_bus_volume_db(idx) if idx != -1 else 0.0


func _set_music_db(volume_db: float) -> void:
	var idx: int = AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if idx != -1:
		AudioServer.set_bus_volume_db(idx, volume_db)
