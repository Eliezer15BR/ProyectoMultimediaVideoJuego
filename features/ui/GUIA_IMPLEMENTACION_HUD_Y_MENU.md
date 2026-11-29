# Guía de Implementación del HUD, Efecto Docmasita y Menú Principal

Documentación técnica para el equipo de programación de **La captura del ChuChus** (`features/ui/`).  
Todo el sistema está **100% desacoplado del gameplay** y respeta `docs/contratos.md` y `AGENTS.md` (no se tocó `core/`, `features/player/`, `project.godot` ni otras carpetas).

---

## 1. Estructura de carpetas y archivos

```text
features/ui/
├── components/
│   ├── ui_theme_helper.gd            # Fuentes, paleta táctica y fábrica de StyleBox/botones
│   ├── docmasita_stage.gd            # Escenario 3D en SubViewport transparente (doctormasita.glb)
│   ├── docmasita_effect.gd           # Orquestador del Tótem 3D + Vignette shader (10s)
│   ├── hud_docmasita_slot.gd         # Slot en HUD con doctormasita.png, [F] y cuenta regresiva
│   └── docmasita_effect.tscn         # Escena reutilizable del efecto Docmasita
├── hud/
│   ├── hud.gd                        # Clase GameHud (CanvasLayer capa 10, API pública y Events)
│   ├── hud_vital_bars.gd             # Vida (roja) + Chaleco (azul) con barra fantasma y pulso <25%
│   ├── hud_weapon_panel.gd           # Panel arma activa, munición grande, retroceso y recarga 2s
│   ├── hud_boss_bar.gd               # Barra de jefe arriba al centro (fade + slide + barra fantasma)
│   ├── hud_crosshair.gd              # Retícula dinámica (4 ColorRect), hitmarker y aviso [E]
│   └── hud.tscn                      # Escena principal del HUD
├── menu/
│   ├── main_menu.gd                  # Clase MainMenu (fondo img_menu.png, título 2 líneas, botones)
│   ├── settings_modal.gd             # Modal Configuraciones (Volumen, Sensibilidad, Fullscreen)
│   ├── settings_store.gd             # Persistencia en user://settings.cfg y aplicación al motor
│   └── main_menu.tscn                # Escena del menú principal
├── shaders/
│   ├── docmasita_vignette.gdshader   # Borde azul→morado solo en esquinas, centro 100% limpio
│   └── title_gradient.gdshader       # Degradado naranja-ámbar (#FFB74D → #F59E2D) para CHUCHUS
├── test/
│   ├── ui_sandbox_actions.gd         # Estado y acciones simuladas del sandbox
│   ├── ui_sandbox_test.gd            # Escena interactiva aislada para probar toda la UI
│   └── ui_sandbox_test.tscn          # Escena sandbox lista para ejecutar con F6
├── tools/
│   └── build_ui_scenes.gd            # EditorScript (@tool) para regenerar las 4 .tscn si hace falta
└── GUIA_IMPLEMENTACION_HUD_Y_MENU.md # Esta guía
```

---

## 2. Cómo probar toda la UI en Godot 4.7.2

Las 4 escenas `.tscn` (`docmasita_effect.tscn`, `hud.tscn`, `main_menu.tscn` y `ui_sandbox_test.tscn`) **ya están generadas e incluidas** en el repositorio.

### Probar al instante (`ui_sandbox_test.tscn`)
1. Abre el proyecto en **Godot 4.7.2**.
2. Abre `res://features/ui/test/ui_sandbox_test.tscn` y presiona **`F6`** (*Ejecutar escena actual*).
3. Usa el panel compacto en 2 columnas arriba a la izquierda (o clic izquierdo para disparar, clic derecho para ADS, `R` recargar, `Q` cambiar arma, `F` activar Docmasita) para verificar:
   - Barra fantasma al dañar chaleco/vida y pulso rojo cuando la vida baja del 25%.
   - Retroceso del contador de munición, parpadeo rojo con ≤ 6 balas y barra de recarga de 2 s.
   - Slot de Docmasita ubicado **sobre** el panel de armas (esquina inferior derecha).
   - Retícula dinámica, *hitmarker* y aviso `[E]`.
   - Barra de jefe (`Leojobs` y `General ChuChus`) con entrada suave y cambio de fase.
   - Animación 3D del modelo `doctormasita.glb` estilo Tótem + borde vignette azul/morado de 10 s (con parpadeo rápido en los últimos 2.5 s).
   - Botón **Abrir Menú Principal** para previsualizar el menú y el modal de configuraciones.

*(Nota: si alguna vez necesitas regenerar las 4 escenas `.tscn`, abre `res://features/ui/tools/build_ui_scenes.gd` en Godot y presiona `Ctrl + Shift + X`.)*

---

## 3. Cómo funciona el HUD (`hud.tscn` / `GameHud`)

- **`GameHud`** hereda de `CanvasLayer` (`layer = 10`) y su contenedor raíz tiene `mouse_filter = MOUSE_FILTER_IGNORE` en toda su jerarquía, por lo que **nunca bloquea el mouse** ni interfiere con la cámara o el disparo en 3D.
- **Conexión automática con `Events` (`auto_connect_events = true`):**
  Al instanciarse en cualquier nivel (`nivel1.tscn` o `nivel2.tscn`), el HUD escucha automáticamente estas señales de `core/events.gd`:
  - `Events.player_health_changed(current, maximum)` → actualiza barra de vida + barra fantasma.
  - `Events.player_vest_changed(current, maximum)` → actualiza barra de chaleco + barra fantasma.
  - `Events.player_ammo_changed(in_magazine, in_reserve)` → actualiza munición, retroceso y alerta roja.
  - `Events.boss_health_changed(boss_name, current, maximum)` → muestra/actualiza la barra del jefe y la oculta al llegar a 0.
  - `Events.boss_phase_changed(boss_name, phase)` → actualiza la etiqueta `FASE X`.
  - `Events.player_died` → cancela animaciones de recarga en curso.

---

## 4. API Pública del HUD (`GameHud`)

Para acciones puntuales que aún no tienen señal en `Events` (recarga, cambio de arma, mira ADS, *hitmarker*, aviso `[E]` y Docmasita), el jugador o el nivel obtienen el nodo del HUD y llaman directamente a sus métodos públicos:

| Método / Señal | Parámetros | Descripción |
|---|---|---|
| `set_health(current, maximum)` | `int, int` | Actualiza vida y dispara barra fantasma (`0.35s`) o curación |
| `set_armor(current, maximum)` | `int, int` | Actualiza chaleco y barra fantasma |
| `set_weapon(weapon_name, icon_path, uses_ammo)` | `String, String = "", bool = true` | Cambia entre `"FUSIL"` y `"CUERPO A CUERPO"` |
| `set_ammo(in_magazine, in_reserve)` | `int, int` | Actualiza `30 / 90` y alerta roja si ≤ 6 |
| `start_reload(duration)` | `float = 2.0` | Muestra la barra de recarga durante `duration` s |
| `cancel_reload()` | — | Oculta la barra de recarga |
| `set_docmasita_available(available)` | `bool` | Ilumina u oscurece el slot `[F]` de Docmasita |
| `trigger_docmasita(duration)` | `float = 10.0` | Dispara el Tótem 3D, el vignette y la cuenta regresiva |
| `show_boss_bar(boss_name, current, maximum)` | `String, int, int` | Muestra la barra del jefe con animación `fade + slide` |
| `update_boss_health(boss_name, current, maximum)` | `String, int, int` | Actualiza vida del jefe (la oculta al llegar a `0`) |
| `update_boss_phase(boss_name, phase)` | `String, int` | Cambia el texto `FASE N` |
| `hide_boss_bar()` | — | Oculta suavemente la barra del jefe |
| `set_crosshair_state(aiming, moving)` | `bool, bool = false` | Cierra la mira en ADS o la abre al moverse |
| `trigger_shot_feedback()` | — | Expande la retícula y anima el contador al disparar |
| `trigger_hitmarker(is_kill)` | `bool = false` | Destello breve en la mira (rojo si `is_kill = true`) |
| `show_interact_prompt(text)` | `String` | Muestra el aviso centro-abajo (ej. `"[E] Recoger Botiquín"`) |
| `hide_interact_prompt()` | — | Oculta suavemente el aviso `[E]` |
| **Señal** `docmasita_started(duration)` | `float` | Se emite al iniciar el efecto Docmasita |
| **Señal** `docmasita_finished` | — | Se emite al terminar los 10 s de vignette |

### Ejemplos de conexión en GDScript

#### A. En el Jugador (`player.gd` / `rifle.gd` / `melee.gd` / `docmasita.gd`)
```gdscript
# Referencia al HUD (colocado en la escena del nivel o como hijo del jugador/UI)
@onready var hud: GameHud = get_tree().get_first_node_in_group("game_hud") as GameHud
# (También puedes exportar @export var hud_path: NodePath o instanciar hud.tscn)

# 1. Vida y Chaleco (ya conectado vía Events, o directo desde HealthComponent):
#    Events.player_health_changed.emit(current, maximum)
#    Events.player_vest_changed.emit(current, maximum)

# 2. Al disparar el fusil:
func _on_rifle_fired(mag: int, reserve: int) -> void:
	Events.player_ammo_changed.emit(mag, reserve)
	if hud != null:
		hud.trigger_shot_feedback()

# 3. Al recargar (2.0 s según docs/decisiones.md):
func _on_reload_started() -> void:
	if hud != null:
		hud.start_reload(2.0)

# 4. Al cambiar de arma con Q:
func _on_weapon_switched(using_rifle: bool) -> void:
	if hud == null:
		return
	if using_rifle:
		hud.set_weapon("FUSIL", "", true)
	else:
		hud.set_weapon("CUERPO A CUERPO", "", false)

# 5. Mira dinámica e impactos:
func _update_aim_ui(is_aiming: bool, is_moving: bool) -> void:
	if hud != null:
		hud.set_crosshair_state(is_aiming, is_moving)

func _on_bullet_hit_enemy(enemy_died: bool) -> void:
	if hud != null:
		hud.trigger_hitmarker(enemy_died)

# 6. Recoger y activar Docmasita con [F]:
func _on_docmasita_picked_up() -> void:
	if hud != null:
		hud.set_docmasita_available(true)

func _on_docmasita_activated() -> void:
	if hud != null:
		hud.trigger_docmasita(10.0)
```

#### B. En los Jefes (`leojobs.gd` y `chuchus.gd`)
Gracias a `auto_connect_events = true`, basta con emitir las señales ya definidas en `core/events.gd`:
```gdscript
# Al iniciar la pelea con Leojobs (500 HP) o ChuChus (1000 HP):
Events.boss_health_changed.emit("LEOJOBS", 500, 500)
# Al recibir daño:
Events.boss_health_changed.emit("GENERAL CHUCHUS", current_hp, max_hp)
# Al cambiar a Fase 2 o Fase 3:
Events.boss_phase_changed.emit("GENERAL CHUCHUS", 2)
```

---

## 5. Cómo funciona el Efecto Docmasita (`docmasita_effect.tscn`)

1. Puede usarse **dentro del HUD** (ya viene integrado en `hud.tscn`) o instanciarse aparte en cualquier escena llamando a `docmasita_effect.trigger_docmasita(10.0)`.
2. Renderiza el modelo real `res://assets/models/doctormasita.glb` (con texturas PBR) en un `SubViewport` con `transparent_bg = true` e iluminación propia (`WorldEnvironment` + `DirectionalLight3D` + `OmniLight3D`).
   - El `SubViewport` permanece en `UPDATE_DISABLED` cuando no está activo para no consumir GPU durante el resto de la partida.
   - Usa dos nodos separados: `_pivot` controla la posición, escala y tambaleo lateral en pantalla (`rotation.z`), y `_spin_node` controla el giro en Y (`rotation.y`).
   - **Coreografía continua (2.35 s):** sube suave desde abajo (`0.55 s`, girando `-10° → +10°` con tambaleo creciente), permanece `1.00 s` en el centro (`+10° → +40°`, tambaleándose y reduciendo levemente escala `1.00 → 0.86`) y sale hacia la izquierda (`0.80 s`, girando `+40° → +310°` mientras el tambaleo decae a `0` en los primeros `0.60 s`).
3. Simultáneamente activa `docmasita_vignette.gdshader` en los bordes de la pantalla (azul → morado, centro 100% libre) con respiración suave y parpadeo de advertencia durante los últimos `2.5 s`.

---

## 6. Cómo conectar el Menú Principal (`main_menu.tscn`) y Configuraciones

### Conectar el botón **Jugar**
Tienes dos formas limpias según cómo Edwin configure `screens-flow`:
1. **Desde el Inspector (sin código):** En `main_menu.tscn`, marca **`auto_start_game = true`**. Al pulsar **JUGAR**, `MainMenu` llamará automáticamente a `Game.restart_game()` (carga `nivel1.tscn`).
2. **Por señal (recomendado si antes va la cinemática 1):** Deja `auto_start_game = false` y conecta la señal **`play_requested`** desde el controlador de flujo o la escena raíz:
   ```gdscript
   main_menu.play_requested.connect(_on_play_requested)
   ```

### Conectar **Configuraciones** con la sensibilidad del jugador
El modal `SettingsModal` aplica en vivo el **Volumen Maestro** (`AudioServer` bus 0) y **Pantalla Completa** (`DisplayServer`), y guarda todo en `user://settings.cfg` bajo la sección `[user]`:
- `master_volume` (`float`, `0.0` a `1.0`)
- `mouse_sensitivity` (`float`, `0.0005` a `0.006`, por defecto `0.002`)
- `fullscreen` (`bool`)

Para que `features/player/player_camera.gd` use la sensibilidad guardada cuando arranque un nivel:
```gdscript
var cfg: ConfigFile = ConfigFile.new()
if cfg.load("user://settings.cfg") == OK:
	stats.mouse_sensitivity = float(cfg.get_value("user", "mouse_sensitivity", 0.002))
```
También puedes escuchar en vivo la señal `main_menu.settings_changed(settings: Dictionary)` si la necesitas en el gestor de pantallas.
