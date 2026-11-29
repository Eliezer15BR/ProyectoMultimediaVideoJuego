# Village NPC Kit Lite for Godot 4

Free starter version of the **Village NPC Kit**: villagers that **idle and wander** on a navmesh,
with CC0 Quaternius Idle/Walk animations already wired up and playback matched to walking speed
(no foot sliding). Godot 4.4 or newer (tested on 4.7.2 and 4.4.1). GDScript only.

> **Want a whole living village?** The full **Village NPC Kit** adds work spots (farming, chopping,
> market, carrying), villager-to-villager conversations with a pluggable dialogue hook (canned lines or
> your own LLM), sitting on benches, daily schedules, fleeing from threats and a hand-keyed
> arms-over-head cower, a full AnimationTree with 29 clips, 6 villager models, a Quaternius medieval
> demo village and optional Look & Aim IK / Foot IK Grounder integration.
> **Get it here: https://dangalg.itch.io/village-npc-kit**

## Quick start
1. Copy `addons/village_npc_kit_lite/` into your project.
2. Add a `NavigationRegion3D` with a baked navigation mesh to your level.
3. Instance `addons/village_npc_kit_lite/villager_lite.tscn`, set **Character Scene** to a character
   on the Quaternius Universal rig (e.g. `demo/characters/villager_m1.gltf`). Press play.

Open `demo/lite_demo.tscn` for a small clearing with four wandering villagers.

## Settings (`VillagerLite`)
| Property | Meaning |
|---|---|
| `character_scene` | rigged character (Quaternius Universal rig / UE5-mannequin bone names, `Armature/Skeleton3D`) |
| `wander_radius` | wanders within this radius of its start point |
| `wander_points` | optional list of Node3D targets used instead of random points |
| `idle_time` | min/max seconds of idling between walks |
| `walk_speed` | m/s (default 1.04, the speed the Walk clip was authored at) |
| `hair_color` | tint for the light-grey Quaternius hair (alpha 0 = keep) |
| `random_seed` | 0 = random each run |

## Tests
```
godot --headless --path . res://tests/run_tests.tscn --fixed-fps 60
```

## Credits and license
Code: MIT (LICENSE.md). Animations, character and props by Quaternius, CC0 (see CREDITS.md).
No generative AI art or animation is used.
