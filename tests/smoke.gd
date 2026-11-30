extends SceneTree
## Exercises the main scene, controls, and physics using the headless display server.


func _initialize() -> void:
	_run_checks.call_deferred()


func _run_checks() -> void:
	var project_name: String = str(ProjectSettings.get_setting("application/config/name"))
	var renderer: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	if not _check(project_name == "The Last Light" and renderer == "gl_compatibility",
		"Project name or renderer changed unexpectedly."):
		return
	var main_path: String = str(ProjectSettings.get_setting("application/run/main_scene"))
	var playable: PackedScene = load(main_path) as PackedScene
	if not _check(playable != null, "Could not load the playable main scene."):
		return

	var world: Node3D = playable.instantiate() as Node3D
	root.add_child(world)
	current_scene = world
	var player: TravelerController = world.get_node_or_null("Player") as TravelerController
	var camera: Camera3D = root.get_camera_3d()
	if not _check(player != null and camera != null and player.is_ancestor_of(camera),
		"The playable scene must provide a traveler and an active third-person camera."):
		return
	var animations: AnimationPlayer = player.get_node("Visual/Traveler/AnimationPlayer") as AnimationPlayer
	for clip: StringName in [&"idle", &"walk", &"sprint"]:
		if not _check(animations.has_animation(clip) and animations.get_animation(clip).loop_mode == Animation.LOOP_LINEAR,
			"Expected a looping %s animation." % clip):
			return
	await _physics_steps(12)
	if not _check(player.is_on_floor() and animations.current_animation == &"idle",
		"The traveler should settle on the ridge and idle."):
		return

	var start: Vector3 = player.position
	_press(KEY_W, true)
	await _physics_steps(45)
	var walk: float = start.z - player.position.z
	if not _check(walk > 1.4 and walk < 2.2 and animations.current_animation == &"walk",
		"W should walk forward and play the walk clip (moved %.2f m)." % walk):
		return
	start = player.position
	_press(KEY_SHIFT, true)
	await _physics_steps(45)
	var sprint: float = start.z - player.position.z
	var sprint_clip: StringName = animations.current_animation
	_press(KEY_SHIFT, false)
	_press(KEY_W, false)
	if not _check(sprint > walk * 1.6 and sprint_clip == &"sprint",
		"Shift should increase speed and play the sprint clip (moved %.2f m)." % sprint):
		return
	await _physics_steps(16)
	if not _check(animations.current_animation == &"idle", "Release should return the traveler to idle."):
		return

	var house: StaticBody3D = world.get_node("Hamlet/Watchhouse") as StaticBody3D
	var approach: Vector3 = house.to_global(Vector3(1.62, 0.0, 4.4))
	var pivot: Node3D = player.get_node("CameraPivot") as Node3D
	var arm: SpringArm3D = pivot.get_node("SpringArm3D") as SpringArm3D
	player.position = WatchlightTerrain.ground_position(Vector2(approach.x, approach.z)) + Vector3.UP * 0.04
	player.velocity = Vector3.ZERO
	pivot.rotation.y = house.rotation.y
	await _physics_steps(6)
	_press(KEY_W, true)
	await _physics_steps(75)
	var at_wall: bool = player.is_on_wall()
	var front: float = house.to_local(player.position).z
	_press(KEY_W, false)
	if not _check(at_wall and front > 2.85 and front < 3.15,
		"The traveler should stop at the watchhouse wall (local z %.2f m)." % front):
		return
	pivot.rotation.y += PI
	await _physics_steps(5)
	if not _check(arm.get_hit_length() < arm.spring_length * 0.5,
		"The spring arm should retract when the watchhouse enters the camera path."):
		return

	player.position = WatchlightTerrain.ground_position(Vector2(24.0, 13.65)) + Vector3.UP * 0.04
	player.velocity = Vector3.ZERO
	pivot.rotation.y = 0.0
	await _physics_steps(6)
	_press(KEY_W, true)
	await _physics_steps(100)
	_press(KEY_W, false)
	if not _check(player.position.z < 10.0 and player.is_on_floor()
		and player.position.y > WatchlightTerrain.WATER_HEIGHT + 0.4,
		"The shoreline ramp should lead onto the jetty (position %s)." % player.position):
		return

	var menu: Control = world.get_node("HUD/PauseMenu") as Control
	_press(KEY_ESCAPE, true)
	_press(KEY_ESCAPE, false)
	await process_frame
	if not _check(paused and menu.visible, "Escape should pause the game and show the menu."):
		return
	_press(KEY_ESCAPE, true)
	_press(KEY_ESCAPE, false)
	await process_frame
	if not _check(not paused and not menu.visible, "Escape should resume exploration."):
		return

	print("SMOKE_OK name=%s renderer=%s walk=%.2fm sprint=%.2fm wall camera jetty pause" % [
		project_name, renderer, walk, sprint])
	quit(0)


func _physics_steps(count: int) -> void:
	for step: int in range(count):
		await physics_frame


func _press(code: Key, pressed: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		print("SMOKE_FAIL %s" % message)
		quit(1)
	return condition
