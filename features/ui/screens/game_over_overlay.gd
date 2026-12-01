class_name GameOverOverlay
extends Control
## Pantalla de Game Over: imagen de fondo y botones para reiniciar o ir al menú.
## Los nodos están en game_over_overlay.tscn; este script solo la muestra,
## pone la voz y conecta los botones. FlowOverlay decide qué hacer con cada señal.

signal restart_level_requested
signal restart_game_requested
signal menu_requested

const VOICE_SOUND: SoundSet = preload("res://data/audio/voice_game_over.tres")

var _config: ScreenFlowConfig = ScreenUiHelper.load_config()


func _ready() -> void:
	%BtnReiniciarNivel.pressed.connect(restart_level_requested.emit)
	%BtnReiniciarJuego.pressed.connect(restart_game_requested.emit)
	%BtnMenuPrincipal.pressed.connect(menu_requested.emit)


## Muestra la pantalla de Game Over con fade suave.
func open_screen() -> void:
	ScreenUiHelper.fade_in(self, _config.screen_fade_seconds)
	Sfx.play_2d(VOICE_SOUND, self)


## Oculta la pantalla de Game Over.
func close_screen() -> void:
	visible = false
