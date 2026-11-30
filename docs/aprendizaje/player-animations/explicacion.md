# Animaciones del jugador: explicación

## Qué hace
La cápsula azul ahora es el **modelo de Eliseo** (`assets/models/eliseo.glb`), y se anima según lo que hace el jugador: `idle`, `walk`, `run`, `jump`, `crouch`, `shoot`, `melee`, `reload`, `hit` y `die`.

## Archivos
| Archivo | Para qué |
|---|---|
| `features/player/player.tscn` | `Visual` ahora es `eliseo.glb` (girado 180°), con un hijo `Animator`. |
| `features/player/player_animator.gd` | `Animator` (un `AnimationPlayer`): elige la animación. |
| `assets/animations/libraries/eliseo.tres` | `AnimationLibrary` con las 10 animaciones. |
| `features/weapons/rifle.gd`, `melee.gd` | Señales `fired` y `swung`. |
| `tools/build_animation_library.gd`, `tools/retarget.gd` | Herramienta del editor que crea animaciones a partir de los `.fbx` de Mixamo. No se usa al jugar. |

## Las ideas clave
1. **`AnimationPlayer` + `AnimationLibrary`.** La librería es un archivo con muchas animaciones con nombre. El `AnimationPlayer` la carga (`libraries/`) y con `play("walk")` pone una. Sus pistas apuntan a `Armature/Skeleton3D:mixamorig_Hips`, etc., contando desde su `root_node` (`..` = `Visual`).
2. **El animador solo mira, no manda.** `player_animator.gd` lee la velocidad, `is_on_floor()`, `is_crouching()`, si el fusil recarga, y las señales. **Nunca cambia el movimiento**: si borras el animador, el jugador se mueve igual.
3. **Prioridad.** (Ver también el punto 10 sobre el salto.) Primero `die` (al morir, no hace nada más). Después las **acciones** de una sola vez (`hit`, `melee`, `reload`, `shoot`): mientras se ven, no se cambia a moverse (`_action`). Si no hay acción: en el aire `jump`, agachado `crouch`, y si no, según la velocidad: menos de 0,5 → `idle`, menos de 4,5 → `walk`, más → `run`.
4. **Señales hacia arriba.** El fusil emite `fired` y el puño `swung`; el animador las escucha. El arma no sabe que hay animaciones.
5. **`hit` solo cuando baja la vida.** `_last_health` guarda la vida anterior: si la nueva es menor, `hit`. Curarse con un botiquín no hace `hit`.
6. **La recarga se acelera.** `Reload.fbx` dura 3,67 s, pero recargar tarda 2 s. `play("reload", blend, 3.67 / 2)` la pone a 1,8× para que terminen juntas.
7. **`BLEND_TIME` (0,15 s).** `play(nombre, 0.15)` mezcla la animación anterior con la nueva durante 0,15 s, así no hay saltos bruscos.
8. **Animación "en el lugar".** Las animaciones de Mixamo caminan hacia adelante. Al crearlas se quitó ese avance de la cadera: quien mueve al jugador es el `CharacterBody3D` (`velocity`), y la animación solo mueve piernas y brazos. Si no, el modelo se alejaría de su colisión.
9. **Agacharse.** Antes se aplastaba la cápsula (`scale.y`). Ahora se ve con la animación `crouch`; `_set_height` solo cambia la colisión y la cámara.

10. **El salto se pone una vez.** `Rifle_Jump` dura 0,6 s y encoge las rodillas al principio y al final. Si se llamara `play("jump")` en cada frame, con un salto más largo se repetiría y parecería que se agacha una y otra vez. Por eso `_update_jump()` lo pone una sola vez y, al llegar a `JUMP_HOLD_TIME` (0,27 s, el punto más alto), hace `pause()` hasta aterrizar. Usa `assigned_animation`, porque `current_animation` queda vacío cuando está en pausa.
11. **Por qué se cruzaban las manos.** El modelo de Eliseo tiene los brazos en otra pose de reposo que el esqueleto de Mixamo. Si se copia "cuánto giró cada hueso desde su reposo", esa diferencia se queda siempre (unos 50° en antebrazos y manos). `tools/retarget.gd` ahora hornea frame a frame haciendo que **cada hueso apunte hacia donde apunta el de Mixamo**. Las librerías de Leojobs, ChuChus y el mono se rehicieron igual.

12. **Agachado quieto.** No hay clip de "agachado quieto", así que si estás agachado y la velocidad es menor que 0,5 se pone `crouch` y, pasados `BLEND_TIME` (0,15 s, para que termine la mezcla desde estar de pie), se hace `pause()`: el modelo se queda agachado sin moverse. Si se pausara enseguida, la mezcla se congelaría todavía de pie. Al caminar, `play()` lo reanuda.

## Cómo probar
En `player_test.tscn`, con F6: camina, corre (Shift), salta, agáchate (Ctrl), dispara, recarga (R), cambia a melee (Q) y golpea, y pisa la trampa roja (`hit`, y si mueres, `die`).
