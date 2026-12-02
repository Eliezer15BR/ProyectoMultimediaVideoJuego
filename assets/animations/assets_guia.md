# Guía de modelos y animaciones (`assets/`)

## Modelos (`assets/models/`)
| Archivo | Entidad | Librería de animaciones |
|---|---|---|
| `eliseo.glb` | Jugador (Eliseo) | `animations/libraries/eliseo.tres` |
| `farmer.glb` | Enemigo con palo y armado | `animations/libraries/farmer.tres` |
| `leojobs.glb` | Leojobs (minijefe del Nivel 1) | `animations/libraries/leojobs.tres` |
| `monkey.glb` | Mono | `animations/libraries/monkey.tres` |
| `chuchus.glb` | General ChuChus (jefe final) | `animations/libraries/chuchus.tres` |
| `doctormasita.glb` | Docmasita (estatua; también en el efecto del HUD) | — |

Todos usan el esqueleto de Mixamo (huesos `mixamorig_*`), salvo la Docmasita.

## Animaciones (`assets/animations/libraries/`)
Cada `.tres` es una `AnimationLibrary` con los nombres del contrato (`docs/assets_contrato.md`): `idle`, `walk`, `run`, `melee`, `hit`, `die` y los extras de cada personaje (`shoot`, `jump`, `reload` del jugador; `throw`, `phase_change` de ChuChus).

- Se asignan en el `AnimationPlayer` del nodo `Visual` de cada escena (Inspector → `Libraries`).
- Se generaron a partir de los `.fbx` de Mixamo con una herramienta de editor (`tools/build_animation_library.gd` + `tools/retarget.gd`). Los `.fbx` y la herramienta se borraron porque el juego no los usa; están en el tag de git `herramientas-respaldo` (`git checkout herramientas-respaldo -- tools/ assets/animations/`).
- Para cambiar una animación sin herramienta: abrir la librería en el editor de animaciones de Godot, o recuperar la herramienta del tag y volver a generarla.
