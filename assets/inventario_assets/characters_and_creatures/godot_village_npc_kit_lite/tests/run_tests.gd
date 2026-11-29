extends Node
## Headless checks:  godot --headless --path . res://tests/run_tests.tscn
var _fails := 0
var _n := 0


func _check(ok: bool, what: String) -> void:
	_n += 1
	if not ok:
		_fails += 1
	print(("PASS " if ok else "FAIL ") + what)


func _ready() -> void:
	var lib := load(VillagerLite.LIBRARY_PATH) as AnimationLibrary
	_check(lib != null, "lite animation library loads")
	for c in [&"Idle", &"Walk"]:
		_check(lib.has_animation(c), "library has " + c)
		_check(lib.get_animation(c).loop_mode == Animation.LOOP_LINEAR, c + " loops")
	var demo := (load("res://demo/lite_demo.tscn") as PackedScene).instantiate()
	add_child(demo)
	var region := demo.get_node("NavigationRegion3D") as NavigationRegion3D
	_check(region.navigation_mesh.get_polygon_count() > 0, "demo navmesh is baked")
	var vs := demo.get_node("Villagers").get_children()
	_check(vs.size() == 4, "demo has 4 villagers")
	var v := vs[0] as VillagerLite
	_check(v.model != null and v.anim != null, "villager model + AnimationPlayer set up")
	_check(v.anim.current_animation == &"Idle", "starts in Idle")
	var start := v.global_position
	var walked := false
	for i in 600:
		await get_tree().physics_frame
		if v.state == VillagerLite.State.WANDER:
			walked = true
	_check(walked, "villager switches to Wander")
	_check(v.global_position.distance_to(start) > 0.5, "villager moved on the navmesh (%.2f m)" % v.global_position.distance_to(start))
	_check(v.global_position.y > -0.2, "villager stays on the ground")
	print("RESULT %d/%d passed" % [_n - _fails, _n])
	get_tree().quit(1 if _fails else 0)
