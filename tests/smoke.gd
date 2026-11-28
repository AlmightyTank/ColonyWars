extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene_path: String = ProjectSettings.get_setting("application/run/main_scene")
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("Main scene missing")
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	var title := scene.get_node_or_null("Center/Stack/Title") as Label
	if title == null or title.text != "COLONY WARS":
		push_error("Main scene title missing")
		quit(1)
		return
	if ProjectSettings.get_setting("application/config/name") != "Colony Wars":
		push_error("Project name mismatch")
		quit(1)
		return
	print("PASS: project and main scene initialize")
	quit(0)
