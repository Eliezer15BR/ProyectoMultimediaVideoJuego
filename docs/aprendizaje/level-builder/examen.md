# Examen: level-builder

1. ¿Qué propiedad del Inspector del nodo raíz debes cambiar para que el constructor arme el Nivel 2 en lugar del Nivel 1, y en qué archivo vive esa propiedad?
2. ¿En qué archivo y en qué lista del JSON se cambia la posición del enemigo `N1_E01`? ¿Qué clave de ese objeto se edita?
3. ¿Qué constantes de `level_builder.gd` controlan el color del pasto y el color del cielo?
4. ¿Qué ocurre si se borra el `if has_node("N1_Z1") or has_node("N2_Z1"): return` de `_ready()` y se ejecuta una escena que ya tenía esos nodos generados?
5. ¿Qué ocurre si en el JSON de un nivel se borra la clave `"centro"` de una zona?
6. Práctica: cambia el color del pasto a un verde más claro y el cielo a un azul más oscuro en `level_builder.gd`. Ejecuta el Nivel 1 y confirma que el suelo y el fondo cambian. No modifiques otros archivos.
7. Práctica: agrega una cobertura nueva al Nivel 1 en `data/levels/niveles.json` con id `N1_Z1_C99`, posición `[-30, 0, -50]`, tamaño `[2, 1, 2]` y rotación `0`. Ejecuta el nivel y confirma que la cobertura aparece y tiene colisión. No modifiques otros archivos.
8. Práctica: haz que los montes del Nivel 1 sean más grandes cambiando el rango de tamaño dentro de `_build_jungle()` en `level_builder.gd`. Ejecuta el nivel y confirma que los montes se ven más altos. No modifiques otros archivos.
