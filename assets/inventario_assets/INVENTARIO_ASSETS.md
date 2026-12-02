# Inventario de assets 3D (`assets/inventario_assets/`)

Solo quedan los assets que el juego usa. El resto de los packs (personajes base, vehículos, armas sin usar, vegetación sin usar) se borró en la refactorización para que el proyecto pese menos y sea fácil de recorrer; siguen en el historial de git.

## Estructura de `assets/`
```text
assets/
├── animations/libraries/   # Librerías de animación .tres (ver animations/assets_guia.md)
├── audio/                  # Música, ambiente, efectos y voces
├── models/                 # Personajes (.glb): eliseo, farmer, leojobs, monkey, chuchus, doctormasita
├── ui_assets/              # Fuentes, fondos de menú/carga e íconos del HUD
└── inventario_assets/      # Assets de packs externos que usan los niveles
```

## Qué hay y quién lo usa
| Carpeta | Qué queda | Lo usa |
|---|---|---|
| `nature/stylized_nature_megakit/` (Quaternius) | `glTF/`: árboles `CommonTree_1..5`, `Bush_Common` y sus texturas; `Textures/`: `Rocks_Diffuse`, `Bark_NormalTree`, `PathRocks_Diffuse` | Selva del Nivel 1 (`nivel1_vegetation.gd`, `nivel1_landscape.gd`) y árboles de los niveles |
| `nature/survival_camp_pack/Glb/` | Fogata, tienda, tronco, tocón, hoja | Campamento del Nivel 1 y decorado del Nivel 2 |
| `vehicles/Training_Helicopter_Free/` | `heli_trainer_lod0.glb` + texturas | Helicóptero del Nivel 2 (`N2_HELI`) |
| `weapons/firearms/M4A1.fbx` | Fusil | Fusil en la mano de Eliseo y de los armados (`rifle_model.tscn`) |
| `weapons/melee_weapons_pack/Combat_Knife/` | Cuchillo + texturas | Cuerpo a cuerpo de Eliseo (`melee.tscn`) |
| `pickups/` | `first_aid_kit.glb`, `tactical_armor_vest.glb` + texturas | Botiquín y chaleco recogibles (`pickup_model.gd`) |

## Reglas
- Antes de agregar un pack grande (más de ~50 MB), avisar al equipo.
- Si un asset deja de usarse, borrarlo para que no estorbe al buscar.
- Modelos de terceros con licencia que pide crédito: anotarlos en `docs/assets_contrato.md` (sección créditos).
