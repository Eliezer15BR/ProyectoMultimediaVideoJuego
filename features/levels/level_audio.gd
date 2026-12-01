class_name LevelAudio
extends Node
## Audio de un nivel: música y ambiente en bucle, pasos del jugador y cambio
## de música en la Fase 3 del jefe. Todo sale del LevelStats del nivel.
## Uso en el nivel: add_child(LevelAudio.new(STATS)).

var _stats: LevelStats
var _music_player: AudioStreamPlayer = null


func _init(stats: LevelStats) -> void:
	name = "LevelAudio"
	_stats = stats


func _ready() -> void:
	_music_player = Sfx.play_loop(_stats.music, self)
	Sfx.play_loop(_stats.ambient, self)
	if _stats.boss_phase3_music != null:
		Events.boss_phase_changed.connect(_on_boss_phase_changed)
	_set_player_footsteps.call_deferred()


## Diferido: el jugador puede estar más abajo en la escena y aún no existir.
func _set_player_footsteps() -> void:
	var player: Node = get_tree().get_first_node_in_group("player")
	if player != null and _stats.footstep_sound != null:
		player.set_footstep_sound(_stats.footstep_sound)


func _on_boss_phase_changed(_boss_name: String, phase: int) -> void:
	if phase != 3:
		return
	if _music_player != null:
		_music_player.queue_free()
	_music_player = Sfx.play_loop(_stats.boss_phase3_music, self)
