class_name GameHud
extends CanvasLayer
## HUD del juego. Todos los nodos están en hud.tscn:
##   VitalBars (vida y chaleco), WeaponPanel (arma y munición),
##   DocmasitaSlot (casilla F), BossBar (vida del jefe), Crosshair (retícula fija)
##   y DocmasitaEffect (efecto de pantalla al activar la Docmasita).
## Este script solo conecta las señales de Events con cada componente.

## Última munición recibida, para volver a mostrarla al sacar el fusil.
var _ammo: Vector2i = Vector2i.ZERO

@onready var _vital_bars: HudVitalBars = %VitalBars
@onready var _weapon_panel: HudWeaponPanel = %WeaponPanel
@onready var _docmasita_slot: HudDocmasitaSlot = %DocmasitaSlot
@onready var _boss_bar: HudBossBar = %BossBar
@onready var _docmasita_effect: DocmasitaEffect = %DocmasitaEffect


func _ready() -> void:
	Events.player_health_changed.connect(_vital_bars.set_health)
	Events.player_vest_changed.connect(_vital_bars.set_armor)
	Events.player_ammo_changed.connect(_on_ammo_changed)
	Events.player_weapon_changed.connect(_on_weapon_changed)
	Events.player_reload_started.connect(_weapon_panel.start_reload)
	Events.player_died.connect(_weapon_panel.cancel_reload)
	Events.boss_health_changed.connect(_boss_bar.set_health)
	Events.boss_phase_changed.connect(_boss_bar.set_phase)
	Events.docmasita_collected.connect(_docmasita_slot.set_available.bind(true))
	Events.docmasita_activated.connect(_on_docmasita_activated)


func _on_ammo_changed(in_magazine: int, in_reserve: int) -> void:
	_ammo = Vector2i(in_magazine, in_reserve)
	_weapon_panel.set_ammo(in_magazine, in_reserve)


## El jugador avisa "rifle" o "melee". El fusil usa balas; el cuchillo no.
func _on_weapon_changed(weapon_name: String) -> void:
	var is_rifle: bool = weapon_name == "rifle"
	_weapon_panel.set_weapon("FUSIL" if is_rifle else "CUCHILLO", is_rifle)
	if is_rifle:
		_weapon_panel.set_ammo(_ammo.x, _ammo.y)


func _on_docmasita_activated(duration: float) -> void:
	_docmasita_slot.start_active_countdown(duration)
	_docmasita_effect.trigger_docmasita(duration)
