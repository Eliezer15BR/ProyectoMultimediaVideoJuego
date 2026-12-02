class_name UiSandboxState
extends RefCounted
## Estado y acciones simuladas para ui_sandbox_test.gd (sin depender del gameplay).
## Cada acción emite la misma señal de Events que emitiría el juego.

const MENU_SCENE_PATH: String = "res://features/ui/menu/main_menu.tscn"

var hud: GameHud
var host: Control
var menu_preview: MainMenu
var health: int = 100
var armor: int = 50
var mag: int = 30
var reserve: int = 90
var is_rifle: bool = true
var boss_hp: int = 1000
var boss_max: int = 1000
var boss_name: String = "GENERAL CHUCHUS"


func _init(p_host: Control, p_hud: GameHud) -> void:
	host = p_host
	hud = p_hud


func apply_damage(amount: int) -> void:
	var absorbed: int = mini(armor, amount)
	armor -= absorbed
	health = maxi(health - (amount - absorbed), 0)
	Events.player_vest_changed.emit(armor, 100)
	Events.player_health_changed.emit(health, 100)


func heal() -> void:
	health = mini(health + 30, 100)
	Events.player_health_changed.emit(health, 100)


func add_armor() -> void:
	armor = mini(armor + 25, 100)
	Events.player_vest_changed.emit(armor, 100)


func shoot() -> void:
	if is_rifle and mag > 0:
		mag -= 1
		Events.player_ammo_changed.emit(mag, reserve)


func reload() -> void:
	Events.player_reload_started.emit(2.0)
	mag = 30
	reserve = maxi(reserve - 15, 0)
	Events.player_ammo_changed.emit(mag, reserve)


func switch_weapon() -> void:
	is_rifle = not is_rifle
	Events.player_weapon_changed.emit("rifle" if is_rifle else "melee")


func show_boss(b_name: String, max_hp: int) -> void:
	boss_name = b_name
	boss_max = max_hp
	boss_hp = max_hp
	Events.boss_health_changed.emit(boss_name, boss_hp, boss_max)
	Events.boss_phase_changed.emit(boss_name, 1)


func damage_boss() -> void:
	boss_hp = maxi(boss_hp - 120, 0)
	Events.boss_health_changed.emit(boss_name, boss_hp, boss_max)
	if boss_name == "GENERAL CHUCHUS" and boss_hp <= 500:
		Events.boss_phase_changed.emit(boss_name, 2)


func toggle_menu() -> void:
	if menu_preview != null:
		menu_preview.queue_free()
		menu_preview = null
		return
	if ResourceLoader.exists(MENU_SCENE_PATH):
		var packed: PackedScene = load(MENU_SCENE_PATH) as PackedScene
		menu_preview = packed.instantiate() as MainMenu if packed != null else MainMenu.new()
	else:
		menu_preview = MainMenu.new()
	menu_preview.play_requested.connect(toggle_menu)
	host.add_child(menu_preview)
