# Respuestas: Enemigo armado y guardia

**No abrir hasta terminar el examen.**

## 1. Bala a 60 m/s
`data/enemies/armed.tres` → campo `projectile_speed` = `60.0`. Solo toca el `.tres` del armado.

## 2. Sin capa `world` en la máscara del proyectil
El `Area3D` del proyectil ya no detecta cuerpos en la capa `world` (coberturas, paredes, suelo). Las balas atraviesan toda geometría sólida y solo se destruyen al impactar al jugador (capa `player`). La cobertura deja de ser efectiva: esconderse detrás de una caja no sirve de nada.

## 3. Dónde se instancia el proyectil
En `features/enemies/armed/armed.gd`, función `_perform_attack(target)`. Se agrega al `root` de la escena (`_level_root.add_child(bullet)`) y no como hijo del enemigo para que la bala no herede la posición/rotación del enemigo y para que siga existiendo si el enemigo muere o se mueve.

## 4. Sin `queue_free()` en `_on_body_entered`
Al impactar, la bala aplica daño pero **nunca se destruye**. Continúa moviéndose hacia delante y puede impactar más veces (haciendo daño repetido cada frame), y se acumulan en memoria todas las balas disparadas, ralentizando el juego progresivamente.

## 5. Guardia con 15 de daño
`data/enemies/guard.tres` → campo `attack_damage` = `15`. No se toca `armed.tres` ni ningún `.gd`.

## Práctica 1
1. Abrir `data/enemies/armed.tres` en el Inspector.
2. Cambiar `Attack Cooldown` de `1.2` a `0.5`.
3. F6 en `armed_test.tscn`: los mensajes `"Blanco impactado"` aparecen más rápido.
4. Devolver `attack_cooldown` a `1.2`.

## Práctica 2
1. En Godot, abrir `features/enemies/projectile/projectile.tscn`.
2. Seleccionar el nodo `Visual` → `StandardMaterial3D` → `Albedo Color` → elegir rojo.
3. F6 en `armed_test.tscn`: las balas se ven rojas.
4. Deshacer el cambio de color.

Al terminar, descarta los cambios como dice `docs/flujo/examen.md`.
