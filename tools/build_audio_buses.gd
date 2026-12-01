extends SceneTree
## Crea default_bus_layout.tres con los buses Master → Music, SFX y UI.
## Uso: godot --headless --path . -s tools/build_audio_buses.gd

const LAYOUT_PATH: String = "res://default_bus_layout.tres"
const BUSES: Array[String] = ["Music", "SFX", "UI"]


func _initialize() -> void:
	for bus_name: String in BUSES:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var index: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")
	var error: Error = ResourceSaver.save(AudioServer.generate_bus_layout(), LAYOUT_PATH)
	print("Buses guardados en %s (error %d)" % [LAYOUT_PATH, error])
	quit()
