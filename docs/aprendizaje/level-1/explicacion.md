# Nivel 1: explicación

## Qué hace la feature
El **Nivel 1** ("Infiltración en el Chapare") es la primera escena jugable del juego. Contiene 4 zonas (`N1_Z1` a `N1_Z4`) con un recorrido de ~350 m, 34 coberturas, 14 enemigos comunes (8 con palo y 6 armados), 3 botiquines y 5 posibles ubicaciones de la Docmasita. La escena se construye en el editor de Godot usando el constructor de niveles (`level_builder.gd`) con `data/levels/niveles.json`. El script `nivel1.gd` gestiona los 3 triggers:
- `N1_T_START`: punto de inicio del jugador (sin lógica).
- `N1_T_LEOJOBS`: al cruzarlo aparece Leojobs (una sola vez).
- `N1_T_FIN`: al cruzarlo **solo carga el Nivel 2 si Leojobs ya fue derrotado**.

## Mapa de archivos
| Archivo | Responsabilidad |
|---|---|
| `features/levels/nivel1.gd` | Script del Nivel 1: triggers, aparición de Leojobs y transición al Nivel 2. |
| `features/levels/nivel1.tscn` | Escena completa generada en el editor (suelo, zonas, coberturas, spawns, triggers, NavigationRegion3D). |
| `data/levels/niveles.json` | Coordenadas y configuración de todo el nivel (Leonel solo edita entradas `N1_*`). |

## Cómo funciona, paso a paso
1. **Al iniciar (`_ready`):** conecta las señales `body_entered` de `N1_T_LEOJOBS` y `N1_T_FIN`, y escucha `Events.enemy_died`.
2. **Al cruzar `N1_T_LEOJOBS`:** si el cuerpo es del grupo `player` y Leojobs no ha aparecido aún, llama `_spawn_leojobs()` → instancia `leojobs.tscn` en el `Marker3D` `N1_BOSS_LEOJOBS`.
3. **Al cruzar `N1_T_FIN`:** si el jugador cruzó el trigger Y `_leojobs_defeated == true`, llama `Game.change_level("nivel2")`. Si Leojobs sigue vivo, no pasa nada.
4. **`_on_enemy_died`:** escucha todas las muertes de enemigos; si el enemigo muerto está en el grupo `leojobs`, marca `_leojobs_defeated = true`.

## Dónde viven los valores
- Posiciones de todo: `data/levels/niveles.json` (entradas `N1_*`).
- Una vez generada `nivel1.tscn`, la escena manda sobre el JSON (no se regenera).

## Cómo cambiar X
1. **Cambiar la posición de un enemigo:** editar `nivel1.tscn` directamente en Godot, mover el `Marker3D` correspondiente.
2. **Agregar un botiquín:** instanciar la escena del botiquín en `nivel1.tscn` y colocarlo.
3. **Cambiar el tamaño del trigger `N1_T_LEOJOBS`:** en `nivel1.tscn`, nodo `N1_T_LEOJOBS` → `CollisionShape3D` → ajustar la forma.
4. **Que el Nivel 2 se cargue sin condición (para pruebas):** en `nivel1.gd`, en `_on_fin_trigger_entered`, quitar el `if _leojobs_defeated`.

## Qué pasa si se borra o rompe cada pieza
- **Si falta el nodo `N1_T_FIN` en la escena:** `@onready` falla y el jugador nunca puede pasar al Nivel 2.
- **Si se borra `_leojobs_defeated = true` en `_on_enemy_died`:** Leojobs nunca se marca como muerto; el jugador no puede pasar al Nivel 2 aunque lo derrote.
- **Si falta el grupo `leojobs` en `leojobs.tscn`:** `enemy.is_in_group("leojobs")` siempre es `false` y `_leojobs_defeated` nunca se pone en `true`.
