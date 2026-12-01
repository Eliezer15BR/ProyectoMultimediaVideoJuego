class_name VictoryOverlay
extends Control
## Pantalla de Victoria al derrotar al General ChuChus en el Nivel 2.
## Los nodos están en victory_overlay.tscn; este script la muestra con voz y
## música y conecta los botones. FlowOverlay decide qué hacer con cada señal.

signal play_again_requested
signal menu_requested

const VOICE_SOUND: SoundSet = preload("res://data/audio/voice_you_win.tres")
const MUSIC: SoundSet = preload("res://data/audio/music_victory.tres")

var _config: ScreenFlowConfig = ScreenUiHelper.load_config()
var _music_player: AudioStreamPlayer = null

@onready var _credits_modal: CreditsModal = %CreditsModal


func _ready() -> void:
	%BtnJugarDeNuevo.pressed.connect(play_again_requested.emit)
	%BtnCreditos.pressed.connect(_credits_modal.open_modal)
	%BtnMenu.pressed.connect(menu_requested.emit)


## Muestra la pantalla de Victoria con fade suave.
func open_screen() -> void:
	_credits_modal.visible = false
	ScreenUiHelper.fade_in(self, _config.screen_fade_seconds)
	Sfx.play_2d(VOICE_SOUND, self)
	if _music_player == null:
		_music_player = Sfx.play_loop(MUSIC, self)


## Oculta la pantalla de Victoria y el modal de créditos si estaba abierto.
func close_screen() -> void:
	_credits_modal.visible = false
	visible = false
	if _music_player != null:
		_music_player.queue_free()
		_music_player = null
