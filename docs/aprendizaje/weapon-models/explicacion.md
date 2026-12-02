# Feature: modelos de las armas del jugador

## Qué hace
- **Fusil:** la caja gris que flotaba delante de la cámara se cambió por el modelo real **M4A1**, que va **en la mano derecha** de Eliseo y se mueve con cada animación (idle, correr, disparar, recargar).
- **Cuerpo a cuerpo:** el cubo se reemplazó por un cuchillo `Combat_Knife`, unido a la mano derecha. El golpe se ve con la animación `melee` del personaje.
- Al cambiar de arma con Q, el M4A1 se oculta (cuerpo a cuerpo) o vuelve a aparecer (fusil).

El cálculo del daño no depende de los modelos: el fusil sigue disparando desde el centro de la cámara y el golpe sigue siendo un rayo corto desde el pecho.

## Mapa de archivos
- `features/weapons/rifle_model.tscn`: escena solo visual. Raíz `RifleModel` con un hijo `Visual` (instancia de `assets/inventario_assets/weapons/firearms/M4A1.fbx`). El `transform` de `Visual` decide dónde queda el arma en la mano.
- `features/player/rifle_in_hand.gd` (`class_name RifleInHand`, extiende `BoneAttachment3D`): pega `rifle_model.tscn` al hueso `mixamorig_RightHand` y lo oculta o muestra según el arma.
- `features/player/player.gd`: `_add_rifle_in_hand()` crea el componente dentro de `Visual/Armature/Skeleton3D` en `_ready()`.
- `features/weapons/rifle.tscn`: conserva la lógica y el punto de disparo; el modelo M4A1 lo gestiona `RifleInHand`.
- `features/weapons/melee.tscn`: instancia el cuchillo como `Visual`; `player_animator.gd` lo une al hueso `mixamorig_RightHand`.
- `features/weapons/melee.gd`: se quitó `_play_punch()` (movía el cubo hacia delante al golpear).
- `rifle_model.tscn` se generó con una herramienta de editor que ya se borró (está en el tag de git `herramientas-respaldo`); ahora se edita directo en el editor.

## Cómo funciona, paso a paso
1. `player.gd` `_ready()` llama `_add_rifle_in_hand()`, que hace `$Visual/Armature/Skeleton3D.add_child(RifleInHand.new())`.
   - Se crea por código porque `Visual` es una instancia de `eliseo.glb`: en el editor no se le pueden añadir hijos sin activar "hijos editables". Es el mismo patrón que `_add_docmasita_power()`.
2. `RifleInHand._ready()` pone `bone_name = "mixamorig_RightHand"`. Un `BoneAttachment3D` copia cada frame la posición y el giro de ese hueso, así que todo lo que tenga dentro sigue a la mano.
3. Después instancia `rifle_model.tscn` como hijo: el M4A1 aparece en la mano.
4. Se conecta a `Events.player_weapon_changed`. `player.gd` `_equip()` emite `"rifle"` o `"melee"`; `_on_weapon_changed()` hace `visible = weapon_name == "rifle"`.
5. Para melee, `player_animator.gd` crea otro `BoneAttachment3D` en el mismo hueso y reparenta el cuchillo bajo él, así sigue la mano en cada animación. Se muestra solo con el arma `melee` (`_on_player_weapon_changed()`).

## Por qué el `transform` de `Visual` tiene números raros
El M4A1 viene con escalas internas grandes (mide unas 10 unidades) y el hueso de la mano de Mixamo está escalado a ~0,018. El `transform` de `Visual` en `rifle_model.tscn` combina tres cosas:
- **Escala** (~4,3 respecto al hueso): el arma queda en ~0,8 m reales.
- **Giro**: con la pose `shoot`, el cañón apunta hacia delante.
- **Posición**: la empuñadura queda en la palma.

Se calculó una vez con la pose `shoot` y está guardado en la escena. Si el agarre no te convence, ábrelo en el editor y retócalo en el Inspector (Transform de `Visual`). **No hace falta tocar código.**

## Decisiones
- **Solo visual:** el disparo y el trazo de la bala no dependen del modelo. El trazo sigue saliendo de `Rifle/Muzzle` (en `CameraPivot`), no de la punta del M4A1.
- **Señal en vez de llamada:** `RifleInHand` escucha `player_weapon_changed`, la misma señal que usa el HUD. Así `_equip()` no necesita saber que existe el modelo.
- **Componente aparte:** `player.gd` ya pasaba de 150 líneas. La lógica del modelo vive en `rifle_in_hand.gd` (unas 20 líneas).
