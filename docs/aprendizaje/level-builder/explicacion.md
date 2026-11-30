# Feature: level-builder

## Qué hace
El constructor de niveles lee `data/levels/niveles.json` y arma una escena de nivel en Godot a partir de esos datos. Genera el suelo de cada zona, las coberturas con colisión, un `Marker3D` por cada spawn (enemigos, botiquines, Docmasita, decorado) y los triggers. Si la escena ya fue generada y guardada, no vuelve a generar nada: la escena guardada manda sobre el JSON.

## Mapa de archivos
- `features/levels/level_builder.gd`: script del constructor. Contiene toda la lógica de lectura del JSON y creación de nodos.

## Cómo funciona (paso a paso)
1. El nodo raíz de la escena de nivel tiene el script `level_builder.gd` con `level_id` asignado (por ejemplo `"nivel1"`).
2. En `_ready()`, si ya hay nodos generados (por ejemplo `N1_Z1` o `N2_Z1`), no hace nada.
3. Si no, llama a `build()`.
4. `build()` carga el JSON con `_load_json()`, busca el nivel con `_find_level()`.
5. `_build_zonas()` crea un `MeshInstance3D` con `PlaneMesh` por cada zona.
6. `_build_coberturas()` crea un `StaticBody3D` con `CollisionShape3D` (BoxShape3D) por cada cobertura.
7. `_build_spawns()` crea un `Marker3D` por cada enemigo, refuerzo, botiquín, candidato de Docmasita y decorado.
8. `_build_triggers()` crea un `Area3D` con `CollisionShape3D` por cada trigger.
9. `_build_limites()` crea muros invisibles (`StaticBody3D`) en los límites `x` y `z`.

## Dónde viven los valores
- Todos los valores (posiciones, tamaños, rotaciones, límites) vienen de `data/levels/niveles.json`.
- El único `@export` es `level_id` en `level_builder.gd`, que selecciona qué nivel construir.

## Cómo cambiar X
1. Cambiar qué nivel construye: editar `level_id` en el Inspector del nodo raíz.
2. Mover un spawn: editar su `"pos"` en `data/levels/niveles.json`.
3. Cambiar tamaño de una cobertura: editar su `"tam"` en `data/levels/niveles.json`.
4. Cambiar rotación de una cobertura: editar su `"rot_y"` en `data/levels/niveles.json`.
5. Agregar una zona nueva: agregar un objeto en el array `"zonas"` del nivel en `data/levels/niveles.json`.
6. Cambiar límites del nivel: editar `"limites"` -> `"x"` y `"z"` en `data/levels/niveles.json`.
7. Forzar regeneración: borrar los nodos generados de la escena y volver a abrir.

## Qué pasa si se borra o rompe cada pieza
- Si se borra `level_builder.gd`: la escena no se genera automáticamente; hay que armarla a mano en el editor.
- Si se rompe `_load_json()`: no se carga el JSON y `build()` no genera nada.
- Si se borra un nodo generado de la escena: al volver a abrir se regenera desde el JSON.
- Si se cambia un valor en el JSON después de generar la escena: no se refleja, porque la escena manda.
- Si se borra el array `"zonas"`: no se genera suelo.
- Si se borra el array `"coberturas"`: no se generan coberturas.
- Si se borra el array `"triggers"`: no se generan triggers.
- Si se borra el array `"limites"`: no se generan muros.
