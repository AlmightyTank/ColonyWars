extends RefCounted
## Fixed-step world-space movement; no rendering or input dependencies.
var unit_id: int = -1
var team_id: int = 0
var position := Vector2.ZERO
var target := Vector2.ZERO
var facing := 0.0
var speed := 100.0
var moving := false

func initialize(id: int, team: int, start: Vector2, movement_speed: float) -> void:
	unit_id = id
	team_id = team
	position = start
	target = start
	speed = movement_speed

func move_to(destination: Vector2, bounds: Rect2) -> void:
	target = destination.clamp(bounds.position, bounds.end)
	moving = not position.is_equal_approx(target)

func stop() -> void:
	target = position
	moving = false

func step(delta: float) -> void:
	if not moving or delta <= 0.0:
		return
	var direction := target - position
	if direction.length_squared() > 0.0001:
		facing = direction.angle() + PI / 2.0
	position = position.move_toward(target, speed * delta)
	if position.is_equal_approx(target):
		position = target
		moving = false
