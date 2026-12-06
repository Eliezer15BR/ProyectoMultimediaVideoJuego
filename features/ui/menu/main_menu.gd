class_name MainMenu
extends Control
## Menú principal de "La captura del ChuChus". Fondo, título, botones y las
## ventanas de Ayuda, Configuraciones y Créditos están en main_menu.tscn;
## este script solo conecta los botones y pone la música.

signal play_requested
signal settings_changed(settings: Dictionary)

const MUSIC: SoundSet = preload("res://data/audio/music_menu.tres")

## Si es true y el menú es la escena principal, Jugar inicia el flujo con Game.
@export var auto_start_game: bool = true

var _is_starting: bool = false

@onready var _settings_modal: SettingsModal = %SettingsModal
@onready var _help_modal: HelpModal = %HelpModal
@onready var _credits_modal: CreditsModal = %CreditsModal


func _ready() -> void:
	if get_tree().current_scene == self:
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Sfx.play_loop(MUSIC, self)
	%BtnJugar.pressed.connect(_on_play_pressed)
	%BtnAyuda.pressed.connect(_help_modal.open_modal)
	%BtnConfiguraciones.pressed.connect(_settings_modal.open_modal)
	%BtnCreditos.pressed.connect(_credits_modal.open_modal)
	%BtnSalir.pressed.connect(get_tree().quit)
	_settings_modal.settings_applied.connect(settings_changed.emit)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)


func _on_play_pressed() -> void:
	if _is_starting:
		return
	play_requested.emit()
	if not auto_start_game or get_tree().current_scene != self:
		return
	_is_starting = true
	Game.start_game()
