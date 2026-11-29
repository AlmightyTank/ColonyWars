extends Control
## Input and view transform; gameplay orders are validated by the battlefield.
const FIELD := Vector2(1280, 720)
const PLAYER_TEAM := 0
const MIN_ZOOM := 1.0
const MAX_ZOOM := 2.6
const PAN_SPEED := 620.0
const DRAG_THRESHOLD := 6.0
const TOP := 93.0
const BOTTOM := 35.0
const OVERLAY = preload("res://scripts/controls/selection_overlay.gd")

@onready var battlefield = $Battlefield
@onready var status: Label = $Center/Stack/Status
var overlay = OVERLAY.new()
var selected_ids: Array[int] = []
var groups: Dictionary = {}
var camera_center := FIELD / 2.0
var zoom_level := 1.0
var view_scale := 1.0
var dragging := false
var drag_start := Vector2.ZERO
var drag_current := Vector2.ZERO
var marker_world := Vector2.ZERO
var marker_time := 0.0
var additive_drag := false
var edge_scroll := true

func _ready() -> void:
	add_child(overlay)
	resized.connect(refresh_view)
	get_window().focus_exited.connect(_cancel_drag)
	refresh_view()
	_update_status()

func play_area() -> Rect2:
	var screen := size
	return Rect2(0, TOP, maxf(screen.x, 1.0), maxf(screen.y - TOP - BOTTOM, 1.0))

func refresh_view() -> void:
	var area := play_area()
	view_scale = minf(area.size.x / FIELD.x, area.size.y / FIELD.y) * zoom_level
	var half := area.size / (2.0 * view_scale)
	var low := Vector2(minf(half.x, FIELD.x / 2.0), minf(half.y, FIELD.y / 2.0))
	var high := FIELD - low
	camera_center = camera_center.clamp(low, high)
	battlefield.scale = Vector2.ONE * view_scale
	battlefield.position = area.get_center() - camera_center * view_scale
	_refresh_overlay()

func world_to_screen(world: Vector2) -> Vector2:
	return battlefield.position + world * view_scale

func screen_to_world(screen: Vector2) -> Vector2:
	return (screen - battlefield.position) / view_scale

func zoom_at(screen: Vector2, multiplier: float) -> void:
	if multiplier <= 0.0:
		return
	var anchor := screen_to_world(screen)
	zoom_level = clampf(zoom_level * multiplier, MIN_ZOOM, MAX_ZOOM)
	refresh_view()
	camera_center += anchor - screen_to_world(screen)
	refresh_view()

func pan_by(world_delta: Vector2) -> void:
	camera_center += world_delta
	refresh_view()

func _process(delta: float) -> void:
	var motion := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT): motion.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT): motion.x += 1.0
	if Input.is_key_pressed(KEY_UP): motion.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN): motion.y += 1.0
	var mouse := get_local_mouse_position()
	var area := play_area()
	if edge_scroll and get_window().has_focus() and area.has_point(mouse) and zoom_level > MIN_ZOOM:
		if mouse.x < area.position.x + 15.0: motion.x -= 1.0
		if mouse.x > area.end.x - 15.0: motion.x += 1.0
		if mouse.y < area.position.y + 15.0: motion.y -= 1.0
		if mouse.y > area.end.y - 15.0: motion.y += 1.0
	if motion != Vector2.ZERO and not dragging:
		pan_by(motion.normalized() * PAN_SPEED * delta / view_scale)
	if marker_time > 0.0:
		marker_time = maxf(0.0, marker_time - delta)
		_refresh_overlay()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var point: Vector2 = event.position
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and play_area().has_point(point):
				dragging = true
				drag_start = point
				drag_current = point
				additive_drag = event.shift_pressed
				_refresh_overlay()
			elif not event.pressed and dragging:
				dragging = false
				var area := play_area()
				var end := point.clamp(area.position, area.end)
				if drag_start.distance_to(end) >= DRAG_THRESHOLD:
					select_box(Rect2(drag_start, end - drag_start).abs(), additive_drag)
				else:
					select_at(end, additive_drag)
				_refresh_overlay()
		elif event.pressed and play_area().has_point(point) and not dragging:
			match event.button_index:
				MOUSE_BUTTON_RIGHT:
					command_move(screen_to_world(point))
				MOUSE_BUTTON_WHEEL_UP:
					zoom_at(point, 1.15)
				MOUSE_BUTTON_WHEEL_DOWN:
					zoom_at(point, 1.0 / 1.15)
	elif event is InputEventMouseMotion and dragging:
		var area := play_area()
		drag_current = event.position.clamp(area.position, area.end)
		_refresh_overlay()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			var slot: int = event.keycode - KEY_0
			if event.ctrl_pressed:
				save_group(slot)
			else:
				recall_group(slot)
		elif event.keycode == KEY_ESCAPE:
			_cancel_drag()
			set_selection([])
		elif event.keycode == KEY_S:
			battlefield.issue_stop(PLAYER_TEAM, selected_ids)

func _cancel_drag() -> void:
	dragging = false
	_refresh_overlay()

func set_selection(ids: Array[int]) -> void:
	var valid: Array[int] = []
	for id in ids:
		if battlefield.units.has(id) and battlefield.units[id].state.team_id == PLAYER_TEAM and not valid.has(id):
			valid.append(id)
	for id in selected_ids:
		if battlefield.units.has(id):
			battlefield.units[id].set_selected(false)
	selected_ids = valid
	for id in selected_ids:
		battlefield.units[id].set_selected(true)
	_update_status()

func select_at(screen: Vector2, additive: bool = false) -> void:
	var hit := -1
	var distance := INF
	for id in battlefield.friendly_ids(PLAYER_TEAM):
		var ant = battlefield.units[id]
		var d: float = world_to_screen(ant.state.position).distance_to(screen)
		var radius := maxf(13.0, (18.0 if ant.is_soldier else 14.0) * view_scale)
		if d <= radius and d < distance:
			distance = d
			hit = id
	var result: Array[int] = []
	if additive:
		result.assign(selected_ids)
	if hit >= 0:
		if additive and result.has(hit):
			result.erase(hit)
		else:
			result.append(hit)
	set_selection(result)

func select_box(screen_rect: Rect2, additive: bool = false) -> void:
	var result: Array[int] = []
	if additive:
		result.assign(selected_ids)
	for id in battlefield.friendly_ids(PLAYER_TEAM):
		if screen_rect.has_point(world_to_screen(battlefield.units[id].state.position)) and not result.has(id):
			result.append(id)
	set_selection(result)

func command_move(world: Vector2) -> int:
	var accepted: int = battlefield.issue_move(PLAYER_TEAM, selected_ids, world)
	if accepted > 0:
		marker_world = world.clamp(battlefield.MOVE_BOUNDS.position, battlefield.MOVE_BOUNDS.end)
		marker_time = 0.75
		_refresh_overlay()
	return accepted

func save_group(slot: int) -> void:
	if slot >= 1 and slot <= 9:
		groups[slot] = selected_ids.duplicate()

func recall_group(slot: int) -> void:
	if groups.has(slot):
		var ids: Array[int] = []
		ids.assign(groups[slot])
		set_selection(ids)

func _update_status() -> void:
	status.text = "v0.1C — %d friendly ants selected" % selected_ids.size()

func _refresh_overlay() -> void:
	overlay.dragging = dragging and drag_start.distance_to(drag_current) >= DRAG_THRESHOLD
	overlay.start = drag_start
	overlay.finish = drag_current
	overlay.marker_visible = marker_time > 0.0 and play_area().has_point(world_to_screen(marker_world))
	overlay.marker = world_to_screen(marker_world)
	overlay.queue_redraw()
