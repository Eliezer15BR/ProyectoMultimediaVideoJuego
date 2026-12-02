class_name SpawnLimit
extends RefCounted
## Tope de enemigos GENERADOS vivos a la vez (oleadas y refuerzos de jefes).
## Los enemigos puestos en el mapa desde el inicio no cuentan.
## Cada generador pregunta can_spawn() antes de crear uno y llama a
## register() después. Al morir, EnemyBase saca al enemigo del grupo.

## Grupo donde están los enemigos generados que siguen vivos.
const GROUP: String = "spawned"
## Máximo de enemigos generados vivos a la vez (docs/decisiones.md).
const MAX_ALIVE: int = 4


## true si todavía cabe un enemigo generado más.
static func can_spawn(tree: SceneTree) -> bool:
	return tree.get_nodes_in_group(GROUP).size() < MAX_ALIVE


## Marca al enemigo como generado (cuenta para el tope).
static func register(enemy: Node) -> void:
	enemy.add_to_group(GROUP)
