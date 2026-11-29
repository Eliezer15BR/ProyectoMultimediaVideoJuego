class_name SettingsStore
extends RefCounted
## Persistencia y aplicación de volumen, sensibilidad del mouse y pantalla completa.

const CONFIG_PATH: String = "user://settings.cfg"

var data: Dictionary = {
	"master_volume": 0.85,
	"mouse_sensitivity": 0.002,
	"fullscreen": false,
}


## Carga la configuración desde disco si existe y la aplica al motor.
func load_from_disk() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	for key: String in data.keys():
		data[key] = cfg.get_value("user", key, data[key])
	apply_system()


## Guarda la configuración actual en user://settings.cfg.
func save_to_disk() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	for key: String in data.keys():
		cfg.set_value("user", key, data[key])
	cfg.save(CONFIG_PATH)


## Aplica volumen maestro y modo de pantalla completa al motor.
func apply_system() -> void:
	var vol: float = clampf(float(data["master_volume"]), 0.0001, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(vol))
	var mode: DisplayServer.WindowMode = (
		DisplayServer.WINDOW_MODE_FULLSCREEN
		if bool(data["fullscreen"])
		else DisplayServer.WINDOW_MODE_WINDOWED
	)
	DisplayServer.window_set_mode(mode)
