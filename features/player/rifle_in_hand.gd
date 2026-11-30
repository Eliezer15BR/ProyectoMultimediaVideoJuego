class_name RifleInHand
extends BoneAttachment3D
## Modelo del fusil (M4A1) pegado a la mano derecha de Eliseo.
## Un BoneAttachment3D sigue a un hueso del esqueleto, así que el fusil se
## mueve con cada animación. Solo es visual: el disparo sale de la cámara.
## Se ve con el fusil equipado y se oculta con el cuerpo a cuerpo.

const RIGHT_HAND_BONE: String = "mixamorig_RightHand"
const MODEL_SCENE: PackedScene = preload("res://features/weapons/rifle_model.tscn")


func _ready() -> void:
	bone_name = RIGHT_HAND_BONE
	add_child(MODEL_SCENE.instantiate())
	Events.player_weapon_changed.connect(_on_weapon_changed)


## El jugador avisa "rifle" o "melee" al cambiar de arma.
func _on_weapon_changed(weapon_name: String) -> void:
	visible = weapon_name == "rifle"
