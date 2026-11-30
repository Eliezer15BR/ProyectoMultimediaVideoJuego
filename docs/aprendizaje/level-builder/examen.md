# Examen: level-builder

Responde **sin IA**, con tus palabras. Después compara con `respuestas.md`.

1. ¿Dónde se elige qué nivel se construye y qué pasa si `level_id` vale `"nivel2"`?
2. ¿Qué función crea los `Marker3D` de los spawns y qué datos guarda en ellos? ¿Para qué sirven?
3. En el JSON, `limites.z` del Nivel 1 es `[20, -360]`. ¿Qué pasaría con los muros sin `minf`/`maxf`?
4. ¿Por qué el suelo de una zona es un `StaticBody3D` y no solo un `MeshInstance3D` con un `PlaneMesh`?
5. ¿Para qué sirve el suelo base (`Ground`)? ¿Por qué está 2 cm más abajo que las zonas?
6. Un trigger quedó con `collision_layer = 1` y `collision_mask = 1`. ¿Detecta al jugador? ¿Qué valores debe tener y por qué?
7. ¿Qué hace `_place()` si ya existe un nodo con ese ID? ¿Qué regla del contrato cumple?
8. ¿Por qué el código se dividió en `level_builder.gd` y `level_pieces.gd`?

## Práctica (en el editor, sin IA)
1. Abre `features/levels/nivel2.tscn` y comprueba que hay 12 coberturas `N2_C01`…`N2_C12`, 3 botiquines y un `PlayerStart`.
2. Selecciona `N2_R01` y mira en el Inspector (Metadatos) su `tipo`.
3. Cambia `COVER_COLOR` a rojo, borra los nodos generados de una escena de prueba, genérala otra vez y comprueba el color. Después vuelve al gris.
