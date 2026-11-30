# Feature: level-builder

## Qué hace
El constructor de niveles lee `data/levels/niveles.json` y arma una escena de nivel en Godot a partir de esos datos. Genera:
- el inicio del jugador (`PlayerStart`)
- un suelo base y el suelo de cada zona, con colisión
- las coberturas, con colisión y una caja gris visible
- un `Marker3D` por cada spawn (enemigos, refuerzos, botiquines, Docmasita, decorado)
- los disparadores (triggers)
- los muros invisibles

Si la escena ya fue generada y guardada, no vuelve a generar nada: la escena guardada manda sobre el JSON.

## Mapa de archivos
| Archivo | Para qué |
|---|---|
| `features/levels/level_builder.gd` | Lee el JSON y decide **dónde** va cada cosa. |
| `features/levels/level_pieces.gd` | `LevelPieces`: crea las **piezas** (suelo, cobertura, disparador, caja de colisión). |
| `features/levels/nivel2.tscn` | Arena del Nivel 2, ya generada y guardada. También trae `DropSpawner` y un botiquín (`pickup.tscn`) en cada `N2_M0*`. |

## Cómo funciona (paso a paso)
1. El nodo raíz de la escena de nivel tiene `level_builder.gd` con `level_id` (`"nivel1"` o `"nivel2"`).
2. En `_ready()`, si ya existe `PlayerStart`, la escena ya fue generada y no hace nada.
3. Si no, `build()` carga el JSON (`_load_json`) y busca el nivel (`_find_level`).
4. `_limits_box()` ordena los límites. En el JSON vienen de mayor a menor (`"z": [20, -360]`), así que se usan `minf`/`maxf`. Si no, los muros tendrían tamaño negativo y no funcionarían.
5. `_add_player_start()` pone un `Marker3D` en `inicio`.
6. `_add_ground()` pone un suelo en **todo** el área de los límites, 2 cm más abajo. En el Nivel 1 las zonas no cubren detrás del inicio (de z = 0 a z = 20), y sin este suelo el jugador se caía al retroceder.
7. `_add_zone()` crea el suelo de cada zona: un `StaticBody3D` en la capa 1 (`world`) con colisión, para que se pueda caminar encima, y su `Visual`.
8. `_add_cover()` crea cada cobertura apoyada en el suelo (capa 1) con su `Visual` gris.
9. `_add_marker()` crea un `Marker3D` por spawn y guarda `tipo`, `comportamiento` y `zona` como **metadatos**. El nivel lee `marker.get_meta("tipo")` para saber si pone un `palo`, un `armado`, etc.
10. `_add_trigger()` crea un `Area3D` en la **capa 6 (`triggers`)** con **máscara 2 (`player`)**: solo detecta al jugador (`docs/capas_colision.md`).
11. `_add_walls()` pone cuatro muros invisibles en los bordes.
12. Todo pasa por `_place()`: si ya existe un nodo con ese ID no lo duplica ("la escena manda").

## Dónde viven los valores
- Posiciones, tamaños, rotaciones y límites: `data/levels/niveles.json`.
- Colores, grosor del suelo y altura de los muros: constantes al inicio de `level_builder.gd` y `level_pieces.gd`.
- `level_id`: en el Inspector del nodo raíz.

## Cómo cambiar X
1. Construir otro nivel: cambiar `level_id` en el Inspector del nodo raíz.
2. Mover un spawn o cambiar una cobertura: editar su `"pos"`, `"tam"` o `"rot_y"` en el JSON, borrar los nodos generados de la escena y volver a generar.
3. Cambiar el color de las coberturas: `COVER_COLOR` en `level_pieces.gd`.
4. Cambiar la altura de los muros: `WALL_HEIGHT` en `level_builder.gd`.

## Qué pasa si se borra o rompe cada pieza
- Si se borra `PlayerStart` de una escena generada: al abrirla se vuelve a ejecutar `build()`, que solo agrega lo que falta, porque `_place` no duplica.
- Si las zonas o el suelo base no tienen colisión: el jugador cae al vacío.
- Si un trigger queda en la capa 1 con máscara 1: no detecta al jugador (que está en la capa 2).
- Si se quita `minf`/`maxf` en `_limits_box`: los muros quedan con tamaño negativo.

## Fuera de alcance
- `camino_tierra` del Nivel 1: lo arma Leonel en la feature 12.
- Malla de navegación para los enemigos.
