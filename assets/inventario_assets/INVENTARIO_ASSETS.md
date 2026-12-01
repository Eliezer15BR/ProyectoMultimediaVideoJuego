# Inventario de Assets 3D (`assets/inventario_assets/`)

Catálogo de referencia para el equipo de **La captura del ChuChus** (Godot 4.7.2).

---

## 1. Estructura general de `assets/`

```text
assets/
├── animations/                         # 56 animaciones .fbx organizadas por categoría (ver animations/assets_guia.md)
├── audio/                              # 154 efectos de sonido y música organizados por categoría (ver audio/README.md)
├── models/                             # Personajes principales (.glb con texturas PBR)
├── ui_assets/                          # Fuentes (Black Ops One, Chakra Petch), fondos de menú/carga e íconos HUD/armas
├── placeholders/                       # Materiales/placeholders iniciales
└── inventario_assets/                  # Packs y assets 3D clasificados
    ├── weapons/                        # Armas de fuego y cuerpo a cuerpo
    ├── nature/                         # Vegetación, terreno, acantilados y campamento
    ├── structures/                     # Estructuras, casas, hacienda, cercas (lista para nuevas descargas)
    ├── props_cover/                    # Cajas, cofres, objetos de cobertura y props
    ├── pickups/                        # Modelos 3D de botiquines y chalecos antibalas (.glb)
    ├── vehicles/                       # Helicóptero y vehículos low-poly
    ├── characters_and_creatures/       # Kits de personajes base y NPCs
    ├── revisar_manual/                 # Carpeta de revisión manual (actualmente limpia)
    └── INVENTARIO_ASSETS.md            # Este inventario
```

---

## 2. Detalle por categoría

### `assets/ui_assets/` (Recursos de interfaz)
| Carpeta | Contenido | Uso en el proyecto |
|---|---|---|
| `fonts/` | `Black_Ops_One` (`BlackOpsOne-Regular.ttf`) y `Chakra_Petch` (`Bold`, `BoldItalic`, `Italic`, `Light`) | Título del menú principal y tipografía táctica del HUD |
| `images/` | `img_menu.png`, `pantalla_carga_1.jpg`, `imagen_carga_2.jpeg` | Fondo del menú principal y pantallas de carga |
| `weapons_img/` | Íconos `.png` (`cross.png`, `shield.png`, `doctormasita.png`, `M4AI.png`, `M16.png`, `SCAR.png`, `MP5.png`, `MP7.png`, `M1911.png`, `M1911tactical.png`, `combat_knife.png`, `machete.png`, `crowbar.png`, `fire_axe.png`, `hammer.png`, `katana.png`, `nail_bat.png`, `police_baton.png`, `sledge_hammer.png`, `spade.png`, `tire_iron.png`) | Indicadores de vida/escudo, slot de Docmasita e íconos de armas en el HUD |

### `assets/inventario_assets/weapons/`
| Subcarpeta | Contenido | Formatos / Texturas | Uso sugerido en el juego |
|---|---|---|---|
| `firearms/` | 7 armas de fuego: `M16.fbx`, `M1911.fbx`, `M1911Tactical.fbx`, `M4A1.fbx`, `MP5.fbx`, `MP7.fbx`, `SCAR.fbx` | `.fbx` (sin texturas externas) | Fusil de Eliseo (`M4A1`/`M16`/`SCAR`) y armas de enemigos `armado` / `guardia` |
| `melee_weapons_pack/` | 11 armas cuerpo a cuerpo seleccionadas (`Combat_Knife`, `Crowbar`, `FireAxe`, `Hammer`, `Katana`, `Machete`, `NailBat`, `PoliceBaton`, `Sledgehammer`, `Spade`, `TireIron`) | `.fbx` + texturas PBR `.png` dentro de cada subcarpeta | Palo/garrote de enemigos (`NailBat`, `PoliceBaton`), cuchillo del Mono (`Combat_Knife`), cuerpo a cuerpo de Eliseo |

### `assets/inventario_assets/nature/`
| Subcarpeta | Contenido | Formatos / Texturas | Uso sugerido en el juego |
|---|---|---|---|
| `stylized_nature_megakit/` | MegaKit de vegetación y rocas (Quaternius): árboles comunes, pinos, árboles muertos, arbustos, flores, pasto, tréboles | `.fbx`, `.obj`, `.gltf` + `Textures/` | Vegetación y selva del Chapare para los bordes y zonas del Nivel 1 |
| `low_poly_cliff_terrain/` | 13 bloques modulares de acantilados y rocas (`Clifftile_*.dae`, `Rocktile_*.dae`) + `LowPolyCliffPack.glb` | `.dae` + `Textures/Colorscheme_*.png` + `.glb` | Colinas pequeñas y bordes naturales del Nivel 1 |
| `survival_camp_pack/` | 23 props de naturaleza y campamento (`Tree`, `Tree_log`, `Tree_stump`, `Grass 1-4`, `Leaf`, `Stone`, `Stick`, `Spear`, `Bondfire`, `Tent wood halve`, `Bag`, `Fish`) | `.fbx` (`Fbx/`), `.glb` (`Glb/` con paleta embebida), `.obj` (`Obj/`) + textura compartida `mix_PNG.png` | Campamento (`N1_Z2`), fogatas, pasto, rocas y troncos |

### `assets/inventario_assets/structures/`
- Actualmente **vacía**. Lista para recibir los assets de casas, hacienda, tiendas de campaña, fuertes de madera, muros y cercas.

### `assets/inventario_assets/props_cover/`
| Subcarpeta | Contenido | Formatos / Texturas | Uso sugerido en el juego |
|---|---|---|---|
| `treasure_chest/` | Cofre (`source/treasure_chest.fbx`) | `.fbx` + `textures/treasure_chest_uv.png` | Prop decorativo o contenedor |

> **Nota:** Dentro de `assets/inventario_assets/characters_and_creatures/godot_village_npc_kit_lite/demo/village/` también hay props útiles listos en `.gltf` (`Crate_Wooden.gltf`, `Barrel.gltf`, `Bench.gltf`, `Bucket_Wooden_1.gltf`).

### `assets/inventario_assets/pickups/`
| Archivo | Contenido | Formato | Uso sugerido en el juego |
|---|---|---|---|
| `first_aid_kit.glb` | Botiquín estándar | `.glb` | Recogible de vida (`data/pickups/medkit.tres` en `features/pickups/`) |
| `tactical_first_aid_kit.glb` | Botiquín táctico alternativo | `.glb` | Alternativa visual para botiquín (`medkit.tres`) |
| `military_armor_vest.glb` | Chaleco antibalas militar | `.glb` | Recogible de escudo/chaleco (`data/pickups/armor.tres` en `features/pickups/`) |
| `tactical_armor_vest.glb` | Chaleco antibalas táctico alternativo | `.glb` | Alternativa visual para chaleco (`armor.tres`) |

### `assets/inventario_assets/vehicles/`
| Subcarpeta | Contenido | Formatos / Texturas | Uso sugerido en el juego |
|---|---|---|---|
| `Training_Helicopter_Free/` | Helicóptero (`heli_trainer_lod0` / `heli_trainer_lod1` + colisión) | `.fbx`, `.glb`, `.obj` + texturas PBR (`textures/` y `heli_trainer_sheet.png`) | Helicóptero decorativo al norte de la arena del Nivel 2 |
| `Cars/` | 10 vehículos low-poly (`Air Plane_1`, `Classic Car_9`, `Hatchback Car_15`, `Military Vehicle_3`, `Monster Truck_15`, `N Van_10`, `N_Muscle Car_10`, `Pick Up_11`, `Police Car N_4`, `Sport Car_39`) + `AllCars_Showcase.tscn` | `.glb` + prefabs `.tscn` + `Textures/Color.png` | Vehículos y avioneta de ambientación. **Nota:** contiene su propio `project.godot` interno; mantener aislado en esta subcarpeta |

### `assets/inventario_assets/characters_and_creatures/`
| Subcarpeta | Contenido | Formatos / Texturas | Uso sugerido en el juego |
|---|---|---|---|
| `universal_base_characters/` | Personajes base humanoide masculino y femenino + peinados | `.gltf` (`Godot - UE`), `.fbx` (`Unity`) + `Textures/` | Base anatómica para modelar o vestir al enemigo común (`npc`) |
| `godot_village_npc_kit_lite/` | Kit completo de ejemplo para Godot 4 (`villager_m1.gltf`, animaciones `.res`, scripts y escena demo) | `.gltf`, `.tscn`, `.gd`, `.res` + texturas | Referencia/base para NPCs. **Nota:** contiene su propio `project.godot` y `addons/`; mantenerlo aislado dentro de esta subcarpeta |

---

## 3. Elementos en `assets/inventario_assets/revisar_manual/`

- Actualmente **limpia (0 archivos)**: ya se depuraron `MeleeWeaponsPack.rar` y `ue5_stoneage_weapons_incompatible/`. Queda disponible por si en el futuro llegan assets sin clasificar que requieran inspección visual.

---

## 4. Recordatorio de flujo de trabajo (`docs/flujo/assets.md`)
- Los programadores reemplazan los nodos `Visual` en sus escenas `.tscn` tomando los modelos desde estas rutas sin modificar los archivos fuente de `assets/`.
- Si algún pack supera ~50 MB (como `melee_weapons_pack/`, `universal_base_characters/` o `stylized_nature_megakit/`), avisar al equipo antes de hacer `git push` para decidir qué se sube al repositorio o qué se optimiza/filtra antes del PR.
