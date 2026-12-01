class_name SoundSet
extends Resource
## Un sonido del juego: uno o varios audios (se elige uno al azar en cada uso),
## su volumen, cuánto varía el tono y por qué bus suena.
## Cada sonido es un .tres en data/audio/ y se ajusta desde el Inspector.

## Audios posibles. Con varios, los pasos o golpes no suenan siempre iguales.
@export var streams: Array[AudioStream] = []
## Volumen en decibelios (0 = original, negativo = más bajo).
@export var volume_db: float = 0.0
## Variación al azar del tono (0.1 = entre 0,9 y 1,1).
@export var pitch_variation: float = 0.0
## Bus de audio: "SFX", "UI" o "Music" (ver default_bus_layout.tres).
@export var bus: StringName = &"SFX"


## Devuelve uno de los audios al azar (o null si no hay ninguno).
func pick_stream() -> AudioStream:
	return streams.pick_random() if not streams.is_empty() else null


## Devuelve un tono al azar dentro de la variación.
func pick_pitch() -> float:
	return 1.0 + randf_range(-pitch_variation, pitch_variation)
