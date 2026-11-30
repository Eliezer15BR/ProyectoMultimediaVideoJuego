class_name PickupStats
extends Resource
## Qué da un objeto recogible y cuánto. Hay un .tres por tipo en data/pickups/
## (medkit, ammo, armor). Los valores salen de docs/decisiones.md.

enum Kind { HEALTH, AMMO, ARMOR }

## Qué suma: vida (botiquín), balas a la reserva o chaleco (escudo).
@export var kind: Kind = Kind.HEALTH
## Cuánto suma.
@export var amount: int = 40
