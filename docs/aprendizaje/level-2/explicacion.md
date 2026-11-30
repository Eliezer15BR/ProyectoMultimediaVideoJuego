# Nivel 2 (La hacienda de ChuChus): explicación

## Qué hace la feature
Convierte la arena gris del **Nivel 2** en un escenario jugable y completamente decorado ambientado al atardecer en el Chapare. Usa el constructor común (`level_builder.gd`) sobre `data/levels/niveles.json` para respetar al centímetro los límites (`70 × 70 m`), las 12 coberturas, los 3 botiquines y los marcadores (`N2_BOSS_CHUCHUS`, `N2_R01..N2_R08`, `N2_HELI`, `N2_PLANTA_1/2`). Encima aplica texturas, cielo y niebla de atardecer, perímetro de hacienda con portón sur, helicóptero real en el helipuerto, reservas de planta, casa de la hacienda, vehículos, selva densa y un horizonte 360° de cerros low-poly. Además, `nivel2.gd` instancia a General ChuChus al iniciar y emite `Events.level_completed("nivel2")` cuando cae derrotado.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/levels/nivel2.gd` | Lógica del Nivel 2 (extiende `level_builder.gd`): instancia a ChuChus en `N2_BOSS_CHUCHUS` y escucha `Events.enemy_died` para emitir `Events.level_completed("nivel2")`. |
| `features/levels/nivel2.tscn` | Escena final generada del Nivel 2 con terreno, decorado, 3 botiquines, `DropSpawner`, `Player` y `GameHud`. |
| `tools/build_nivel2.gd` | `EditorScript` (`Ctrl + Shift + X`): genera `nivel2.tscn` combinando `level_builder.gd`, `Nivel2Decor`, `Nivel2Props` y las escenas instanciadas sin editar `.tscn` a mano. |
| `tools/nivel2_decor.gd` | Decorado base (solo visual): cielo y luz de atardecer cálido, texturas de suelo y coberturas, suelo exterior `360 × 360 m`, sendero, helipuerto y cerca/portón de hacienda. |
| `tools/nivel2_props.gd` | Props 3D: helicóptero real (`heli_trainer_lod0.glb`) con colisión de caja, pilas de cajas de planta en `N2_PLANTA_1/2`, fachada de hacienda, campamento, vehículos y anillo cercano de selva. |
| `tools/nivel2_horizon.gd` | Horizonte 360°: segundo anillo denso de 36 árboles grandes (`DeepForest`) y dos anillos de cerros low-poly (`NearHill` y `FarPeak`) para eliminar el vacío en el horizonte. |

## Cómo funciona, paso a paso

### 1. Generación de la escena en el editor (`tools/build_nivel2.gd`)
1. Al ejecutar `Ctrl + Shift + X` en `tools/build_nivel2.gd`, `_load_level("nivel2")` lee el bloque `"nivel2"` de `data/levels/niveles.json`.
2. `_build_pieces("nivel2")` crea un nodo temporal con `level_builder.gd`, ejecuta `build()` (creando suelo, 12 coberturas, marcadores, triggers y muros invisibles en `±35 m`) y transfiere esos hijos a un nodo raíz `Nivel2` con `nivel2.gd`.
3. `Nivel2Decor` aplica texturas al suelo y coberturas (`skin_level()`, ocultando `N2_Z1/Visual` para evitar parpadeo z-fighting), agrega luz/cielo/niebla de atardecer (`add_environment()`), añade el suelo exterior de `360 × 360 m`, el sendero y el helipuerto (`add_ground_details()`), y construye la cerca perimetral y el portón sur (`add_perimeter()`).
4. `Nivel2Props.add_all()` coloca el helicóptero en `N2_HELI`, las pilas de cajas de planta en `N2_PLANTA_1/2`, la casa de la hacienda, los vehículos/carpas exteriores, la selva cercana y llama a `Nivel2Horizon.add_all()` para cerrar el horizonte 360° con selva profunda y cerros.
5. Finalmente instancia los 3 botiquines sobre `N2_M01..N2_M03`, `DropSpawner`, `Player` en `PlayerStart` y `GameHud`, y guarda `nivel2.tscn` cuidando en `_set_owner()` de no romper las escenas instanciadas.

### 2. Ejecución al jugar (`features/levels/nivel2.gd`)
1. En `_ready()`, llama `super._ready()` (como `PlayerStart` ya existe en la escena guardada, `level_builder.gd` respeta la escena y no la sobrescribe).
2. Conecta `Events.enemy_died` a `_on_enemy_died()` y llama `_spawn_chuchus()`.
3. `_spawn_chuchus()` busca el marcador `N2_BOSS_CHUCHUS`, instancia `chuchus.tscn`, le asigna `boss.position = marker.global_position` **antes** de `add_child(boss)` y lo agrega a la escena.
4. Durante la pelea, los marcadores `N2_PLANTA_1/2` (`metadata/tipo = "cajas_planta"`) y `N2_R01..N2_R08` (`"guardia"` / `"mono"`) siguen disponibles para que `ChuchusPhases` los use en la Fase 2.
5. Cuando ChuChus muere y emite `Events.enemy_died(self)`, `_on_enemy_died()` comprueba `enemy.is_in_group("chuchus")` y emite `Events.level_completed.emit("nivel2")` una sola vez.

## Dónde viven los valores
- **Posiciones y tamaños de juego (suelo, coberturas, spawns, muros, `N2_HELI` y `N2_PLANTA_*`):** `data/levels/niveles.json` (bloque `"nivel2"`). Tanto el helipuerto como el helicóptero y las pilas de cajas de planta se colocan leyendo esos marcadores (`Nivel2Decor.find_markers()`).
- **Luz, cielo, niebla y texturas del Nivel 2:** `tools/nivel2_decor.gd` (`add_environment()`, `skin_level()`, `FENCE_SPECS`).
- **Props exteriores y forma de helicóptero/reservas:** `tools/nivel2_props.gd` (`OUTER_PROPS`, `RESERVE_OFFSET`, `_add_helicopter()`, `_add_hacienda_house()`).
- **Densidad y altura del horizonte 360°:** `tools/nivel2_horizon.gd` (`_add_deep_forest()`, `_add_mountain_ring()`).
- **Escena del jefe que aparece:** `features/levels/nivel2.gd` (`CHUCHUS_SCENE`).

## Cómo cambiar X
1. **Cambiar posición o rotación de una cobertura o spawn:** editar `data/levels/niveles.json` (sección `"nivel2"`) y volver a ejecutar `tools/build_nivel2.gd` (`Ctrl + Shift + X`).
2. **Cambiar el color del cielo, el sol o la intensidad de la niebla:** `tools/nivel2_decor.gd` → `add_environment()` (y regenerar con `build_nivel2.gd`).
3. **Cambiar la textura del suelo o de las coberturas (`roca`, `madera`, `caja`):** `tools/nivel2_decor.gd` → `skin_level()` y `_cover_material()`.
4. **Mover, rotar o escalar el helicóptero o los camiones exteriores:** `tools/nivel2_props.gd` → `_add_helicopter()` y `OUTER_PROPS`.
5. **Hacer los cerros del fondo más altos o cambiar su color:** `tools/nivel2_horizon.gd` → `add_all()` (`min_h`, `max_h` y colores de `NearHill` / `FarPeak`).
6. **Cambiar qué pasa cuando muere ChuChus en el Nivel 2:** `features/levels/nivel2.gd` → `_on_enemy_died()`.

## Qué pasa si se borra o rompe cada pieza
- **Si no se oculta `N2_Z1/Visual` en `skin_level()`:** el plano verde liso de la zona tapa el suelo texturizado y parpadea (z-fighting) a 2 cm del suelo base.
- **Si se borran los `Marker3D` `N2_PLANTA_1/2` o su `metadata/tipo = "cajas_planta"`:** en Fase 2 ChuChus no encuentra sus reservas de planta y se retira a su punto de inicio en vez de al fondo norte.
- **Si en `_set_owner()` de `build_nivel2.gd` se cambia el `owner` dentro de escenas instanciadas (`Player`, `GameHud`, modelos `.glb`):** los nodos internos se duplican dentro de `nivel2.tscn` en vez de guardarse como referencias instanciadas, rompiendo actualizaciones futuras del jugador o del HUD.
- **Si se borra `Events.level_completed.emit("nivel2")` en `nivel2.gd`:** al derrotar a ChuChus el jefe desaparece, pero el flujo de pantallas nunca se entera de que el jugador ganó el nivel.
- **Si se quita `HORIZON.add_all(root)` de `nivel2_props.gd`:** la arena sigue funcionando igual, pero detrás de la primera fila de árboles se vuelve a ver el horizonte plano y vacío.
