# Contrato de assets (para quien hace los modelos)

El juego usa **placeholders** (formas simples) hasta que lleguen los modelos. Para que el cambio no rompa nada, los modelos deben cumplir esto.

## Formato y escala
- Formato `.glb`. Un archivo por personaje u objeto, en `assets/models/<nombre>.glb`.
- **1 unidad = 1 metro.** Orientación: el personaje mira hacia -Z.
- El **origen (pivote) del modelo va en los pies**, centrado.
- Texturas dentro del `.glb` o en `assets/textures/` con nombres en inglés y minúsculas.

## Tamaños de referencia
| Entidad | Altura aprox. | Placeholder actual |
|---|---|---|
| Jugador (Eliseo) | 1,8 m | cápsula azul |
| Enemigo común | 1,8 m | cápsula roja (palo), morada (armado/guardia) |
| Mono | 1,0 m | cápsula naranja |
| Leojobs | 2,2 m | cápsula grande negra |
| ChuChus | 2,4 m | cápsula grande negra |
| Cajas de cobertura | 1,2 m | cubo gris |
| Botiquín | 0,4 m | cubo verde |
| Docmasita | 1,0 m | cilindro amarillo |

## Animaciones (nombres exactos)
`idle`, `walk`, `run`, `shoot`, `melee`, `hit`, `die`. Los jefes además: `throw`, `phase_change`.

## Importante
- Las **colisiones no salen del modelo**: se definen en Godot con formas simples. No hace falta preocuparse de eso.
- Pocos polígonos (estilo low poly). Un personaje no debería pasar de unos 3 000 triángulos.
- Si algo del modelo no coincide con esta tabla, avisar al equipo de desarrollo antes de entregar.

## Modelos de terceros (créditos)
- `assets/models/farmer.glb` (enemigo con palo y armado): "Indian Farmer" de Hariom Singh (https://sketchfab.com/3d-models/indian-farmer-b9398d519ea7499ca844d81e2877206b), licencia **CC-BY-NC 4.0** (uso no comercial, con crédito). Reducido de 1,8 M a 3 000 triángulos en Blender, con esqueleto de Mixamo y una sola textura (`farmer_farmer_low_atlas.png`, todos los materiales horneados en uno para que dibuje rápido). Animaciones: `assets/animations/libraries/farmer.tres` (generada con `tools/build_animation_library.gd -- farmer`).
