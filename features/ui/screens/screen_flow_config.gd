class_name ScreenFlowConfig
extends Resource
## Valores configurables del flujo de pantallas (data/ui/screens_flow.tres).

## Duración mínima de la pantalla de carga entre niveles, en segundos.
@export_range(0.5, 15.0, 0.5) var transition_min_seconds: float = 5.0
## Duración del fade de entrada en modales (Ayuda, Créditos, Pausa).
@export_range(0.05, 1.0, 0.05) var modal_fade_seconds: float = 0.18
## Duración del fade de entrada en pantallas completas (Carga, Game Over, Victoria).
@export_range(0.05, 1.5, 0.05) var screen_fade_seconds: float = 0.35
## Respiro breve al llegar al 100% de la pantalla de carga antes de la cinemática.
@export_range(0.0, 3.0, 0.05) var post_loading_cutscene_delay: float = 0.35
## Respiro breve al pulsar Jugar en el menú antes de fundir a negro.
@export_range(0.0, 3.0, 0.05) var menu_pre_cutscene_delay: float = 0.2
## Respiro breve al cruzar el final del Nivel 1 antes de fundir a negro.
@export_range(0.0, 3.0, 0.05) var level1_pre_cutscene_delay: float = 0.5
## Respiro dramático tras derrotar a ChuChus (permite ver su caída) antes del fundido.
@export_range(0.0, 5.0, 0.1) var victory_pre_cutscene_delay: float = 1.8
## Duración del fundido a negro de salida antes de cada cinemática.
@export_range(0.1, 2.0, 0.05) var curtain_fade_seconds: float = 0.75
## Pausa breve en negro absoluto antes de arrancar el video.
@export_range(0.0, 2.0, 0.05) var black_hold_seconds: float = 0.35
## Duración del fade-in al empezar el video.
@export_range(0.05, 1.5, 0.05) var cutscene_fade_in_seconds: float = 0.4
## Duración del fade-out al terminar u omitir el video.
@export_range(0.05, 1.5, 0.05) var cutscene_fade_out_seconds: float = 0.5
## Tiempo en segundos antes de mostrar el botón discreto de omitir.
@export_range(0.0, 5.0, 0.1) var skip_prompt_delay_seconds: float = 1.5
