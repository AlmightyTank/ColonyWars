extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene
	if packed == null:
		_fail("Main scene missing")
		return
	var scene = packed.instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	var field = scene.get_node("Battlefield")
	field.set_physics_process(false)
	scene.size = Vector2(1280, 720)
	scene.refresh_view()
	var title := scene.get_node_or_null("Center/Stack/Title") as Label
	if title == null or title.text != "COLONY WARS" or ProjectSettings.get_setting("application/config/name") != "Colony Wars":
		_fail("Project or title mismatch")
		return
	var terrain := field.get_node_or_null("Terrain") as Node2D
	var props := field.get_node_or_null("Props") as Node2D
	var ants := field.get_node_or_null("Ants") as Node2D
	if terrain == null or props == null or ants == null or terrain.get_child_count() < 2 or props.get_child_count() < 5 or ants.get_child_count() != 36:
		_fail("Battlefield layers missing")
		return
	var dirt := terrain.get_node_or_null("Dirt") as Sprite2D
	if dirt == null or not dirt.region_enabled or dirt.region_rect.size != Vector2(1280, 720):
		_fail("Tiled ground missing")
		return
	for layer in [terrain, props]:
		for item in layer.get_children():
			var sprite := item as Sprite2D
			if sprite == null or sprite.texture == null or sprite.texture.get_width() <= 0:
				_fail("Environment texture missing")
				return
	if field.friendly_ids(0).size() != 18 or field.friendly_ids(1).size() != 18:
		_fail("Team counts wrong")
		return
	for id in field.units:
		var ant = field.units[id]
		if ant.body == null or ant.body.texture == null or ant.is_soldier != (id % 18 >= 6):
			_fail("Ant sprite or caste mismatch")
			return
	var friendly = field.units[0]
	var enemy = field.units[18]
	var origin: Vector2 = friendly.state.position
	var enemy_origin: Vector2 = enemy.state.position
	var screen: Vector2 = scene.world_to_screen(origin)
	if scene.screen_to_world(screen).distance_to(origin) > 0.01:
		_fail("World/screen conversion failed")
		return
	# Real input event path: click selects friendly, enemy click clears.
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = screen
	click.pressed = true
	scene._input(click)
	click.pressed = false
	scene._input(click)
	if scene.selected_ids != [0] or not friendly.selected:
		_fail("Friendly click selection failed")
		return
	scene.select_at(scene.world_to_screen(enemy_origin))
	if not scene.selected_ids.is_empty() or enemy.selected:
		_fail("Enemy selection permitted")
		return
	scene.select_box(scene.play_area())
	if scene.selected_ids.size() != 18:
		_fail("Box selection must select all and only friendly ants")
		return
	scene.save_group(1)
	scene.set_selection([0, 18, 0, -1])
	if scene.selected_ids != [0]:
		_fail("Selection validation failed")
		return
	scene.recall_group(1)
	if scene.selected_ids.size() != 18:
		_fail("Control group recall failed")
		return
	scene.set_selection([0])
	scene.select_at(scene.world_to_screen(field.units[1].state.position), true)
	if scene.selected_ids.size() != 2:
		_fail("Shift addition failed")
		return
	scene.select_at(scene.world_to_screen(field.units[1].state.position), true)
	if scene.selected_ids != [0]:
		_fail("Shift toggle failed")
		return
	var target := origin + Vector2(150, 0)
	var right := InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	right.position = scene.world_to_screen(target)
	right.pressed = true
	scene._input(right)
	if friendly.state.target.distance_to(target) > 0.01 or not friendly.state.moving:
		_fail("Right-click order failed")
		return
	var before: Vector2 = friendly.state.position
	field.step_units(0.12)
	var first_frame: int = friendly.frame_index
	field.step_units(0.12)
	if friendly.state.position.distance_to(target) >= before.distance_to(target) or friendly.frame_index == first_frame:
		_fail("Movement or gait failed")
		return
	if enemy.state.position != enemy_origin or enemy.state.moving:
		_fail("Enemy moved on friendly order")
		return
	var malicious: Array[int] = [18, 0, 0, -1]
	if field.issue_move(0, malicious, Vector2(-999, 9999)) != 1 or friendly.state.target != Vector2(20, 700):
		_fail("Order validation or clamp failed")
		return
	if field.issue_move(0, malicious, Vector2(INF, 0)) != 0:
		_fail("Non-finite order accepted")
		return
	field.issue_stop(0, malicious)
	if friendly.state.moving:
		_fail("Stop failed")
		return
	field.issue_move(0, scene.selected_ids, friendly.state.position + Vector2(2, 0))
	field.step_units(1.0)
	if friendly.state.moving or friendly.state.position != friendly.state.target:
		_fail("Arrival failed")
		return
	scene.zoom_at(scene.play_area().get_center(), 100.0)
	if not is_equal_approx(scene.zoom_level, 2.6):
		_fail("Zoom upper limit failed")
		return
	scene.pan_by(Vector2(99999, -99999))
	var half: Vector2 = scene.play_area().size / (2.0 * scene.view_scale)
	if scene.camera_center.x > 1280.01 - half.x or scene.camera_center.y < half.y - 0.01:
		_fail("Camera bounds failed")
		return
	scene.zoom_at(scene.play_area().get_center(), 0.001)
	if not is_equal_approx(scene.zoom_level, 1.0):
		_fail("Zoom lower limit failed")
		return
	print("PASS: art, team ownership, click/box/shift selection, groups, move/stop, gait, arrival, camera and bounds")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
