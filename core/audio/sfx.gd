class_name Sfx
extends RefCounted
## Reproduce sonidos de un solo uso. Crea un reproductor, lo hace sonar y lo
## borra cuando termina. No es un autoload: se llama con Sfx.play_3d(...).


## Sonido con posición (enemigos, explosiones): se oye más fuerte de cerca.
static func play_3d(sound: SoundSet, position: Vector3, parent: Node) -> void:
	if sound == null or parent == null or not parent.is_inside_tree():
		return
	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	player.stream = sound.pick_stream()
	player.volume_db = sound.volume_db
	player.pitch_scale = sound.pick_pitch()
	player.bus = sound.bus
	player.finished.connect(player.queue_free)
	var scene: Node = parent.get_tree().current_scene
	if scene == null:
		return
	scene.add_child(player)
	player.global_position = position
	player.play()


## Sonido sin posición (interfaz, jugador): se oye igual en todas partes.
## Cuelga de la raíz del árbol para que no se corte al cambiar de escena.
## Devuelve el reproductor por si hay que cortarlo antes (por ejemplo, la recarga).
static func play_2d(sound: SoundSet, parent: Node) -> AudioStreamPlayer:
	if sound == null or parent == null or not parent.is_inside_tree():
		return null
	var player: AudioStreamPlayer = _make_player(sound)
	# Sigue sonando con el juego en pausa (clics del menú de pausa, voces).
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(player.queue_free)
	parent.get_tree().root.add_child(player)
	player.play()
	return player


## Sonido en bucle (música, viento) como hijo de parent: se detiene cuando
## parent sale de la escena y se pausa si parent se pausa. Al terminar, vuelve a empezar.
static func play_loop(sound: SoundSet, parent: Node) -> AudioStreamPlayer:
	if sound == null or parent == null:
		return null
	var player: AudioStreamPlayer = _make_player(sound)
	player.finished.connect(player.play)
	parent.add_child(player)
	player.play()
	return player


static func _make_player(sound: SoundSet) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = sound.pick_stream()
	player.volume_db = sound.volume_db
	player.pitch_scale = sound.pick_pitch()
	player.bus = sound.bus
	return player
