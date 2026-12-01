# Respuestas: modelos de las armas del jugador

1. Un `BoneAttachment3D`, puesto como hijo de un `Skeleton3D`, copia cada frame la posición y el giro del hueso indicado en `bone_name`. `RifleInHand` usa `mixamorig_RightHand` (`rifle_in_hand.gd` línea 13). Como el modelo es su hijo, sigue a la mano en cada animación.
2. `Visual` es una instancia de `eliseo.glb`. Godot no deja añadir hijos dentro de una escena importada sin activar "hijos editables", y eso rompe fácil al reimportar el modelo. Por eso `player.gd` `_add_rifle_in_hand()` (línea 185) lo añade en `_ready()`, igual que `_add_docmasita_power()`.
3. `player.gd` `_unhandled_input()` → `_equip(_melee)` → emite `Events.player_weapon_changed("melee")` (línea 54). `RifleInHand._on_weapon_changed()` ejecuta `visible = weapon_name == "rifle"` (línea 20), que da `false`, y el M4A1 se oculta.
4. Sí. El disparo lo hace `rifle.gd`, en el nodo `CameraPivot/Rifle`: lanza el rayo desde el centro de la cámara y el trazo sale de `Rifle/Muzzle`. El modelo es solo visual. Eso sí, el juego daría error al cargar, porque `rifle_in_hand.gd` hace `preload` de esa escena.
5. En la primera versión se quitó el movimiento del cubo porque el golpe se mostraba con la animación. La versión actual volvió a añadir `_play_punch()` para avanzar el cuchillo 0,3 m y devolverlo; sigue siendo visual y no cambia el alcance ni el daño del rayo.

## Práctica
1. En `rifle_model.tscn` → nodo `Visual` → Inspector → Transform → Position. Los valores están en unidades del hueso (~0,018 m cada una): para mover 1 cm, cambia ~0,5.
2. Selecciona `Visual`, clic derecho → "Cambiar tipo"/reemplaza la instancia por `SCAR.fbx` (o borra `Visual` e instancia `SCAR.fbx` con el mismo nombre). Ajusta escala, giro y posición hasta que quede en la mano.
