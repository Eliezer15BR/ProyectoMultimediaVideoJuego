extends Node
## Bus de señales globales. Sirve para que partes del juego se avisen
## sin conocerse entre sí (por ejemplo, el HUD escucha al jugador).
## Solo se declaran señales aquí, no hay lógica.

signal player_health_changed(current: int, maximum: int)
signal player_vest_changed(current: int, maximum: int)
signal player_ammo_changed(in_magazine: int, in_reserve: int)
signal player_weapon_changed(weapon_name: String)
signal player_died
signal enemy_died(enemy: Node)
signal boss_health_changed(boss_name: String, current: int, maximum: int)
signal boss_phase_changed(boss_name: String, phase: int)
signal level_completed(level_id: String)
signal player_reload_started(duration: float)
signal docmasita_collected
signal docmasita_activated(duration: float)
