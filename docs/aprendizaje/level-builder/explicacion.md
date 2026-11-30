# Feature: level-builder

## Qué hace

El constructor de niveles lee `data/levels/niveles.json` y arma una escena de nivel en Godot a partir de esos datos. Genera el suelo de cada zona con colisión, las coberturas, un `Marker3D` por cada spawn (enemigos, botiquines, Docmasita y decorado) y los triggers. También agrega un ambiente de día soleado con cielo azul, montes, árboles y fuertes de madera. Si la escena ya tiene nodos generados, no los vuelve a crear: la escena manda sobre el JSON.

## Mapa de archivos

- `features/levels/level_builder.gd`: script del constructor. Contiene toda la lógica para leer el JSON y crear los nodos del nivel.

No hay otros archivos nuevos ni modificados por esta feature.

## Cómo funciona, paso a paso

El recorrido empieza cuando se ejecuta una escena de nivel que tiene este script en su nodo raíz:

1. Godot llama a `_ready()`.
2. `_ready()` revisa si ya existe un nodo llamado `N1_Z1` o `N2_Z1`. Si existe, termina sin hacer nada: se entiende que la escena ya fue generada y la escena manda.
3. Si no existe, inicializa `_rng` con `hash(level_id)` para que los árboles y montes salgan siempre en posiciones parecidas.
4. Llama a `_build_environment()`: crea un `WorldEnvironment` con fondo azul (`SKY`), energía ambiental `0.6` y un `DirectionalLight3D` que hace de sol, con sombras.
5. Lee el archivo `data/levels/niveles.json` con `FileAccess.get_file_as_string()` y lo convierte con `JSON.parse_string()`.
6. Busca dentro de `niveles` el objeto cuyo `id` sea igual a `level_id`. Si no lo encuentra, muestra un error y no construye nada.
7. Llama a `_build_zonas(nivel)`, `_build_coberturas(nivel)`, `_build_spawns(nivel)`, `_build_triggers(nivel)` y `_build_jungle(nivel)`.

Cada función hace lo siguiente:

- `_build_zonas(nivel)`: por cada objeto de `zonas`, crea un `StaticBody3D` con el nombre de la zona (`N1_Z1`, `N2_Z1`, etc.). Le agrega una caja de colisión y una caja visible verde (`GRASS`) de `tam[0]` por `tam[1]`. Además, crea cuatro muros invisibles (`WALL_X_0`, `WALL_X_1`, `WALL_Z_0`, `WALL_Z_1`) usando los límites `x` y `z` del JSON.
- `_build_coberturas(nivel)`: por cada cobertura, crea un `StaticBody3D` con su ID, le pone rotación `rot_y` y una caja visible. Si el tipo es `"roca"` usa `ROCK`; si no, usa `WOOD`.
- `_build_spawns(nivel)`: recorre `enemigos`, `refuerzos_fase2`, `botiquines`, `docmasita_candidatos` y `decorado`. Por cada elemento crea un `Marker3D` con el ID como nombre y la posición `pos` del JSON.
- `_build_triggers(nivel)`: por cada trigger crea un `Area3D` con su ID. Lo pone en la capa 6 (`1 << 5`) y con máscara de la capa 2 (`1 << 1`), que es la del jugador. Si el tamaño no es cero, le agrega una caja de colisión.
- `_build_jungle(nivel)`: agrega los montes y árboles a los costados. Recorre el nivel de arriba a abajo usando `z_min` y `z_max`. Los montes son `SphereMesh` verdes y aparecen cada 26 metros. Los árboles son un `Node3D` con dos cajas: tronco marrón (`BARK`) y copa verde (`LEAF`). En el Nivel 1 también llama a `_make_fort()` dos veces para crear los fuertes de madera.
- `_make_fort(pos, rot)`: arma un fuerte con una plataforma, cuatro postes, cuatro postes altos y un techo, todo con cajas de color `WOOD`.
- `_body(node_name, pos, size)`: crea un `StaticBody3D` con una `CollisionShape3D` de tipo caja. Se usa para el suelo, las coberturas y los muros.
- `_box(parent, size, pos, color)`: crea un `MeshInstance3D` con una `BoxMesh` y un `StandardMaterial3D` del color indicado. Se usa para casi todo lo visible.

No hay señales involucradas: esta feature solo crea nodos cuando arranca la escena. Las señales y la lógica de daño, enemigos y triggers pertenecen a otras features.

## Dónde viven los valores

- `level_id`: es un `@export` del script. Se cambia desde el Inspector del nodo raíz de la escena. Por defecto vale `"nivel1"`.
- Datos del nivel: todo lo que tiene posición, tamaño o límites viene de `data/levels/niveles.json`: `zonas`, `coberturas`, `enemigos`, `refuerzos_fase2`, `botiquines`, `docmasita_candidatos`, `decorado`, `triggers` y `limites`.
- Colores: constantes al inicio de `features/levels/level_builder.gd`: `GRASS` (pasto), `ROCK` (rocas), `WOOD` (madera), `LEAF` (copas), `HILL` (montes), `BARK` (troncos) y `SKY` (cielo).
- Ambiente: los valores de luz están dentro de `_build_environment()`: energía ambiental `0.6`, rotación del sol `(-50, -35, 0)`, energía del sol `1.2`.
- Decoración: los tamaños y separaciones de montes, árboles y fuertes están escritos dentro de `_build_jungle()` y `_make_fort()`. No usan `.tres`.
- Capas de colisión: los triggers usan `1 << 5` y `1 << 1` directamente en `_build_triggers()`. El resto de cuerpos queda en la capa 1 por defecto.

Esta feature no usa archivos `.tres`.

## Cómo cambiar X

1. **Cambiar qué nivel se construye**: cambia `Level Id` en el Inspector del nodo raíz de la escena, o el valor por defecto de `level_id` en `level_builder.gd`.
2. **Mover un enemigo, botiquín o candidato de Docmasita**: edita su `"pos"` en `data/levels/niveles.json`.
3. **Cambiar una cobertura**: edita `"pos"`, `"tam"`, `"rot_y"` o `"tipo"` de esa cobertura en `data/levels/niveles.json`.
4. **Cambiar los límites y los muros**: edita `"limites"` → `"x"` y `"z"` en `data/levels/niveles.json`.
5. **Cambiar los colores del ambiente**: cambia las constantes `GRASS` (pasto), `SKY` (cielo), `ROCK`, `WOOD`, `LEAF`, `HILL` o `BARK` al inicio de `features/levels/level_builder.gd`.
6. **Hacer los montes más grandes o más chicos**: en `_build_jungle()` cambia el rango de `s` (`_rng.randf_range(7.0, 13.0)`) y/o la separación `z -= 26.0`.
7. **Cambiar la cantidad o separación de árboles**: en `_build_jungle()` cambia `z -= _rng.randf_range(9.0, 14.0)` y los tamaños de las cajas de tronco y copa.
8. **Mover o cambiar los fuertes**: en `_build_jungle()` cambia las llamadas a `_make_fort()`; para cambiar su forma, edita `_make_fort()`.

## Qué pasa si se borra o rompe cada pieza importante

- **Se borra `level_builder.gd`**: la escena de nivel queda vacía. No hay suelo, coberturas, spawns ni triggers.
- **Se borra o cambia mal `JSON_PATH`**: `FileAccess.get_file_as_string()` no encuentra el archivo, `JSON.parse_string()` devuelve un valor inválido y el script muestra `"JSON inválido"`. No se construye nada.
- **`level_id` no coincide con ningún nivel**: el script muestra `"Nivel no encontrado"` y no construye nada.
- **Se borra el `if has_node("N1_Z1") or has_node("N2_Z1")`**: si la escena ya tenía nodos generados, el script vuelve a crearlos. Godot puede renombrar los duplicados y aparecen copias encima de las originales.
- **Se borra la llamada a `_build_zonas()`**: no hay suelo ni muros. El jugador cae al vacío y no hay colisión para caminar.
- **Se borra la llamada a `_build_coberturas()`**: no aparecen las coberturas ni sus colisiones.
- **Se borra la llamada a `_build_spawns()`**: no existen los `Marker3D` con los IDs de enemigos, botiquines y Docmasita. Las features que colocan enemigos u objetos no encuentran dónde hacerlo.
- **Se borra la llamada a `_build_triggers()`**: no existen los `Area3D` de los triggers.
- **Se borra la llamada a `_build_jungle()`**: no hay montes, árboles ni fuertes, pero el nivel sigue funcionando.
- **Se borra `_body()`**: el script no compila porque `_build_zonas()` y `_build_coberturas()` la llaman. No hay colisiones.
- **Se borra `_box()`**: el script no compila porque varias funciones la llaman. No aparece ningún objeto visible.
- **Se borra `"centro"` de una zona en el JSON**: `_build_zonas()` falla al leer `z["centro"]` y la construcción se detiene.
- **Se borra `"pos"` de una cobertura, spawn o trigger**: la función correspondiente falla al leer `c["pos"]`, `item["pos"]` o `t["pos"]`.
- **Se borra `"zonas"` del JSON**: no se genera suelo, pero los muros se siguen creando con los límites.
- **Se borra `"limites"` del JSON**: se usan los valores por defecto `[-45, 45]` y `[-360, 20]`; el nivel se construye igual, pero los muros y la decoración pueden quedar mal ubicados.
