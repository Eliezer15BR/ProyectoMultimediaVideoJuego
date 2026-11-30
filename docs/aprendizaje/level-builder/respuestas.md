# Respuestas: level-builder

1. En el Inspector del nodo raíz de la escena (`@export var level_id`). Con `"nivel2"`, `_find_level` busca ese id en el JSON y se arma la arena de 70x70 m del Nivel 2.
2. `_add_marker()`. Guarda `tipo`, `comportamiento` y `zona` como metadatos (`set_meta`). Sirven para que el nivel sepa qué escena poner en cada punto (`get_meta("tipo")` da `"palo"`, `"guardia"`, etc.) sin volver a leer el JSON.
3. El largo sería `-360 - 20 = -380`: un `BoxShape3D` con tamaño negativo no funciona y los muros no detendrían al jugador.
4. Porque un `MeshInstance3D` solo se **ve**; no tiene colisión. Sin `StaticBody3D` y `CollisionShape3D`, el jugador y los enemigos caen al vacío.
5. Cubre todo el área de los límites, así no hay huecos donde las zonas no llegan (en el Nivel 1, detrás del inicio). Está 2 cm abajo para que no se dibuje en el mismo lugar que el suelo de las zonas y no parpadee.
6. No: el jugador está en la capa 2 y la máscara 1 solo ve la capa 1. Debe ser `collision_layer = 32` (capa 6, `triggers`) y `collision_mask = 2` (capa 2, `player`), según `docs/capas_colision.md`.
7. Libera el nodo nuevo y no agrega nada. Cumple "una vez generada una escena de nivel, la escena manda" (`docs/contratos.md`).
8. Una responsabilidad por script y máximo unas 150 líneas (AGENTS.md): `level_builder.gd` lee el JSON y decide dónde va cada cosa, y `level_pieces.gd` solo crea las piezas.

Práctica: 2, `N2_R01` es un refuerzo de la fase 2 (`guardia` o `mono`). 3, `COVER_COLOR` está en `level_pieces.gd`.
