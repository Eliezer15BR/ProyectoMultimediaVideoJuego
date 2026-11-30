# Examen: level-builder

1. ¿Qué archivo controla el valor `level_id` y qué nivel se construye si vale `"nivel2"`?
2. ¿Qué función de `level_builder.gd` se encarga de crear los `Marker3D` de los spawns?
3. Si borras la línea `if has_node(id): continue` dentro de `_build_spawns`, ¿qué problema aparece al reabrir una escena ya generada?
4. ¿Qué ocurre si en `_ready()` se elimina la condición que evita regenerar cuando ya existen nodos?
5. Práctica: Agrega una nueva cobertura al Nivel 1 editando solo `data/levels/niveles.json` (un nuevo objeto en `"coberturas"` con id `N1_Z1_C99`, posición `[0, 0, -50]`, tamaño `[2, 1, 2]`, rotación `0`). Verifica que al abrir la escena sin nodos generados aparezca. No uses IA.
6. Práctica: Cambia `level_id` del nodo raíz de `nivel1.tscn` a `"nivel2"` y verifica que se genere la arena del Nivel 2. No uses IA.
