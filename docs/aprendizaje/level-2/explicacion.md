# Nivel 2 (La hacienda de ChuChus): explicación

## Qué hace la feature
El **Nivel 2** es la arena final, ambientada al atardecer en el Chapare. Todo lo visual y lo jugable ya está guardado en `features/levels/nivel2.tscn`: suelo, 12 coberturas, 3 botiquines, muros invisibles, marcadores (`N2_BOSS_CHUCHUS`, `N2_R01..N2_R08`, `N2_HELI`, `N2_PLANTA_1/2`), perímetro de la hacienda, helicóptero, casa, selva y cerros del horizonte. Las posiciones salen de `data/levels/niveles.json` (bloque `"nivel2"`). El script `nivel2.gd` solo agrega la lógica: instancia a General ChuChus al empezar, da balas extra y avisa cuando el nivel termina.

> La escena se generó al principio con una herramienta de editor (`tools/build_nivel2.gd`) que ya se borró. Está en el tag de git `herramientas-respaldo`. Ahora todo se cambia directamente en el editor.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/levels/nivel2.gd` | Lógica: instancia a ChuChus en `N2_BOSS_CHUCHUS`, suma `bonus_ammo` al jugador y emite `Events.level_completed("nivel2")` cuando ChuChus muere. |
| `features/levels/nivel2.tscn` | La escena completa (terreno, decorado, botiquines, `DropSpawner`, `Player` y `GameHud`). |
| `data/levels/nivel2_stats.tres` | Música, ambiente y balas extra del nivel (`LevelStats`). |

## Dónde está cada parte en `nivel2.tscn`
| Qué | Nodo |
|---|---|
| Sol de atardecer | `Sun` (`DirectionalLight3D`) |
| Cielo y niebla | `WorldEnvironment` → `Environment` |
| Cerca y portón de la hacienda | `HaciendaPerimeter` |
| Helicóptero, casa, reservas de planta, vehículos | `HaciendaProps` (`HelicopterModel`, `HaciendaHouse`, `PlantReserve*`...) |
| Selva y cerros del horizonte | `ChapareHorizon` (`DeepForest`, `NearHill*`, `FarPeak*`) |
| Marcadores de juego | `N2_*` (con `metadata/tipo` para refuerzos y reservas) |

## Cómo funciona al jugar (`nivel2.gd`)
1. En `_ready()` agrega el audio del nivel (`LevelAudio`), conecta `Events.enemy_died` a `_on_enemy_died()`, llama `_spawn_chuchus()` y deja para el final del frame `_grant_bonus_ammo()`, que suma `bonus_ammo` a la reserva del fusil con `player.add_ammo()`.
2. `_spawn_chuchus()` busca el marcador `N2_BOSS_CHUCHUS`, instancia `chuchus.tscn`, le pone la posición del marcador **antes** de `add_child()` y lo agrega a la escena.
3. Durante la pelea, los marcadores `N2_PLANTA_1/2` (`metadata/tipo = "cajas_planta"`) y `N2_R01..N2_R08` (`"guardia"` / `"mono"`) los usa ChuChus en su Fase 2.
4. Cuando ChuChus muere y emite `Events.enemy_died(self)`, `_on_enemy_died()` comprueba `enemy.is_in_group("chuchus")` y emite `Events.level_completed.emit("nivel2")` una sola vez (`_completed`).

## Dónde viven los valores
- **Posiciones de juego (coberturas, spawns, helipuerto, reservas):** los nodos `N2_*` de `nivel2.tscn`, y como referencia `data/levels/niveles.json` (bloque `"nivel2"`).
- **Luz, cielo y niebla:** nodos `Sun` y `WorldEnvironment` de `nivel2.tscn` (Inspector).
- **Balas extra, música y ambiente:** `data/levels/nivel2_stats.tres`.
- **Escena del jefe que aparece:** `features/levels/nivel2.gd` (`CHUCHUS_SCENE`).

## Cómo cambiar X
1. **Mover una cobertura o un spawn:** abrir `nivel2.tscn`, seleccionar el nodo (`N2_...`) y moverlo; actualizar su `"pos"` en `niveles.json` para que la documentación siga igual.
2. **Cambiar el color del cielo, el sol o la niebla:** `nivel2.tscn` → `Sun` (`Light Color`, `Energy`) o `WorldEnvironment` → `Environment` (`Sky`, `Fog`).
3. **Mover o escalar el helicóptero o la casa:** `nivel2.tscn` → `HaciendaProps` → `HelicopterModel` / `HaciendaHouse`.
4. **Hacer los cerros del fondo más altos:** `nivel2.tscn` → `ChapareHorizon` → nodos `FarPeak*` (escala Y).
5. **Cambiar qué pasa cuando muere ChuChus:** `features/levels/nivel2.gd` → `_on_enemy_died()`.

## Qué pasa si se borra o rompe cada pieza
- **Si se borran `N2_PLANTA_1/2` o su `metadata/tipo = "cajas_planta"`:** en Fase 2 ChuChus no encuentra sus reservas y se retira a su punto de inicio.
- **Si se borra `N2_BOSS_CHUCHUS`:** `_spawn_chuchus()` no encuentra el marcador y el jefe no aparece.
- **Si se borra `Events.level_completed.emit("nivel2")`:** al derrotar a ChuChus el jefe desaparece, pero nunca sale la pantalla de victoria.
- **Si se oculta `ChapareHorizon`:** el nivel funciona igual, pero detrás de los árboles se ve el horizonte vacío.
