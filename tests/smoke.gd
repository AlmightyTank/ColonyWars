extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene_path: String = ProjectSettings.get_setting("application/run/main_scene")
	var packed := load(scene_path) as PackedScene
	if packed == null:
		_fail("Main scene missing")
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	var title := scene.get_node_or_null("Center/Stack/Title") as Label
	if title == null or title.text != "COLONY WARS":
		_fail("Main scene title missing")
		return
	if ProjectSettings.get_setting("application/config/name") != "Colony Wars":
		_fail("Project name mismatch")
		return
	var terrain := scene.get_node_or_null("Battlefield/Terrain")
	var props := scene.get_node_or_null("Battlefield/Props")
	var ants := scene.get_node_or_null("Battlefield/Ants")
	if terrain == null or props == null or ants == null:
		_fail("Battlefield layers missing")
		return
	if terrain.get_child_count() < 2 or props.get_child_count() < 5 or ants.get_child_count() != 36:
		_fail("Unexpected preview layer counts")
		return
	var dirt := terrain.get_node_or_null("Dirt") as Sprite2D
	if dirt == null or dirt.texture == null or not dirt.region_enabled or dirt.region_rect.size != Vector2(1280, 720):
		_fail("Tiled ground missing")
		return
	for layer in [terrain, props]:
		for item in layer.get_children():
			var sprite := item as Sprite2D
			if sprite == null or sprite.texture == null or sprite.texture.get_width() <= 0:
				_fail("Missing environment texture")
				return
	var counts := [0, 0]
	for ant in ants.get_children():
		ant.set_process(false)
		if ant.body == null or ant.body.texture == null:
			_fail("Missing ant sprite")
			return
		var team := 0 if str(ant.name).begins_with("Team0") else 1
		counts[team] += 1
		if ant.is_soldier != (int(str(ant.name).right(2)) >= 6):
			_fail("Ant caste mismatch")
			return
		var old_frame: int = ant.frame_index
		var old_texture: Texture2D = ant.body.texture
		ant.advance(0.12)
		if ant.frame_index == old_frame or ant.body.texture == old_texture:
			_fail("Ant walk frames did not advance")
			return
	if counts != [18, 18]:
		_fail("Team count mismatch")
		return
	print("PASS: project, terrain, environment sprites, 36 ants and gait animation initialize")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
