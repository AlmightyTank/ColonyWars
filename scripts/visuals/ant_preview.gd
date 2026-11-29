extends Node2D
## Art-only animated actor. Not an authoritative simulation entity.
const WORKER = [
	preload("res://assets/ants/worker_0.svg"), preload("res://assets/ants/worker_1.svg"),
	preload("res://assets/ants/worker_2.svg"), preload("res://assets/ants/worker_3.svg")]
const SOLDIER = [
	preload("res://assets/ants/soldier_0.svg"), preload("res://assets/ants/soldier_1.svg"),
	preload("res://assets/ants/soldier_2.svg"), preload("res://assets/ants/soldier_3.svg")]

var home := Vector2.ZERO
var team_color := Color("#78a8db")
var is_soldier := false
var phase := 0.0
var elapsed := 0.0
var frame_index := 0
var body: Sprite2D

func _ready() -> void:
	body = Sprite2D.new()
	body.scale = Vector2.ONE * (0.49 if is_soldier else 0.39)
	add_child(body)
	advance(0.0)

func _draw() -> void:
	draw_arc(Vector2.ZERO, 16.0 if is_soldier else 12.0, 0.0, TAU, 32, Color(team_color, 0.64), 1.6, true)

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	elapsed += delta
	var angle := phase + elapsed * 0.55
	position = home + Vector2(cos(angle) * 13.0, sin(angle) * 9.0)
	body.rotation = Vector2(-sin(angle) * 13.0, cos(angle) * 9.0).angle() + PI / 2.0
	frame_index = int(floor(elapsed * 9.0 + phase)) % 4
	body.texture = SOLDIER[frame_index] if is_soldier else WORKER[frame_index]
