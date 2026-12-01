class_name ScreenFlowConfig
extends Resource
## Valores configurables del flujo de pantallas (data/ui/screens_flow.tres).

## Duración mínima de la pantalla de carga entre niveles, en segundos.
@export_range(0.5, 15.0, 0.5) var transition_min_seconds: float = 5.0
## Duración del fade de entrada en modales (Ayuda, Créditos, Pausa).
@export_range(0.05, 1.0, 0.05) var modal_fade_seconds: float = 0.18
## Duración del fade de entrada en pantallas completas (Carga, Game Over, Victoria).
@export_range(0.05, 1.5, 0.05) var screen_fade_seconds: float = 0.35
