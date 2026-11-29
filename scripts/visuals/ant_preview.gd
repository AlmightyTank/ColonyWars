extends Node2D
## Presentation of a simulation unit; selection is visual only.
const WORKER = [
	preload("res://assets/ants/worker_0.svg"), preload("res://assets/ants/worker_1.svg"),
	preload("res://assets/ants/worker_2.svg"), preload("res://assets/ants/worker_3.svg")]
const SOLDIER = [
	preload("res://assets/ants/soldier_0.svg"), preload("res://assets/ants/soldier_1.svg"),
	preload("res://assets/ants/soldier_2.svg"), preload("res://assets/ants/soldier_3.svg")]

const STATE = preload("res://scripts/simulation/unit_state.gd")
var home := Vector2.ZERO
var team_color := Color("#78a8db")
var team_id := 0
var unit_id := -1
var is_soldier := false
var phase := 0.0
var elapsed := 0.0
var frame_index := 0
var body: Sprite2D
var state = STATE.new()
var selected := false

func _ready() -> void:
	state.initialize(unit_id, team_id, home, 82.0 if is_soldier else 112.0)
	state.facing = PI / 2.0 if team_id == 0 else -PI / 2.0
	body = Sprite2D.new()
	body.scale = Vector2.ONE * (0.49 if is_soldier else 0.39)
	add_child(body)
	sync_visual(0.0)

func _draw() -> void:
	var radius := 16.0 if is_soldier else 12.0
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(team_color, 0.72), 1.5, true)
	if selected:
		draw_arc(Vector2.ZERO, radius + 4.0, 0.0, TAU, 40, Color("#b6f77c"), 2.4, true)

func set_selected(value: bool) -> void:
	if selected != value:
		selected = value
		queue_redraw()

func sync_visual(delta: float) -> void:
	position = state.position
	body.rotation = state.facing
	if state.moving:
		elapsed += delta
		frame_index = int(floor(elapsed * 9.0 + phase)) % 4
	else:
		frame_index = 0
	body.texture = SOLDIER[frame_index] if is_soldier else WORKER[frame_index]
