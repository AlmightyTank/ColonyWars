extends Node2D
## Owns the battlefield and fixed-step unit command boundary.
const DIRT = preload("res://assets/terrain/dirt.svg")
const MOSS = preload("res://assets/terrain/moss.svg")
const ROCK = preload("res://assets/props/rock.svg")
const LEAF = preload("res://assets/props/leaf.svg")
const TWIG = preload("res://assets/props/twig.svg")
const SEEDS = preload("res://assets/props/seeds.svg")
const BERRY = preload("res://assets/props/berry.svg")
const NEST = preload("res://assets/props/nest.svg")
const ANT = preload("res://scripts/visuals/ant_preview.gd")
const FIELD_SIZE := Vector2(1280, 720)
const MOVE_BOUNDS := Rect2(20, 20, 1240, 680)
var units: Dictionary = {}
const TEAM_COLORS := [Color("#77b0ec"), Color("#e86e53")]

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 37281
	var terrain := Node2D.new()
	terrain.name = "Terrain"
	add_child(terrain)
	var dirt := Sprite2D.new()
	dirt.name = "Dirt"
	dirt.texture = DIRT
	dirt.centered = false
	dirt.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	dirt.region_enabled = true
	dirt.region_rect = Rect2(Vector2.ZERO, FIELD_SIZE)
	terrain.add_child(dirt)
	for i in range(57):
		var p := Vector2(rng.randf_range(-40, 1320), rng.randf_range(80, 760))
		# Keep the main lane open for legibility.
		if absf(p.y - (360.0 + sin(p.x / 240.0) * 65.0)) < 115.0:
			continue
		_stamp(terrain, MOSS, p, rng.randf_range(0.45, 1.35), rng.randf_range(0, TAU))
	var props := Node2D.new()
	props.name = "Props"
	add_child(props)
	for i in range(32):
		var p := Vector2(rng.randf_range(25, 1255), rng.randf_range(100, 700))
		if absf(p.y - 385.0) < 130.0:
			continue
		var art: Texture2D = [ROCK, LEAF, TWIG][i % 3]
		_stamp(props, art, p, rng.randf_range(0.35, 0.9), rng.randf_range(0, TAU))
	_stamp(props, NEST, Vector2(180, 365), 1.45)
	_stamp(props, NEST, Vector2(1100, 390), 1.45, PI)
	_stamp(props, SEEDS, Vector2(365, 240), 0.75, 0.5)
	_stamp(props, SEEDS, Vector2(905, 535), 0.75, -0.6)
	_stamp(props, BERRY, Vector2(650, 250), 1.05, 0.7)
	var ants := Node2D.new()
	ants.name = "Ants"
	ants.y_sort_enabled = true
	add_child(ants)
	for team in range(2):
		for i in range(18):
			var ant = ANT.new()
			ant.name = "Team%dAnt%02d" % [team, i]
			ant.unit_id = team * 18 + i
			ant.team_id = team
			ant.is_soldier = i >= 6
			ant.team_color = TEAM_COLORS[team]
			ant.phase = rng.randf_range(0, TAU)
			var column := i % 6
			var row := int(i / 6.0)
			var x := 305.0 + column * 47.0 if team == 0 else 975.0 - column * 47.0
			ant.home = Vector2(x + rng.randf_range(-7, 7), 340.0 + row * 54.0 + rng.randf_range(-8, 8))
			ants.add_child(ant)
			units[ant.unit_id] = ant

func _stamp(parent: Node2D, art: Texture2D, at: Vector2, size: float, angle: float = 0.0) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = art
	sprite.position = at
	sprite.rotation = angle
	sprite.scale = Vector2.ONE * size
	parent.add_child(sprite)

func _physics_process(delta: float) -> void:
	step_units(delta)

func step_units(delta: float) -> void:
	for ant in units.values():
		ant.state.step(delta)
		ant.sync_visual(delta)

func friendly_ids(team: int) -> Array[int]:
	var ids: Array[int] = []
	for id in units:
		if units[id].state.team_id == team:
			ids.append(id)
	ids.sort()
	return ids

func issue_move(team: int, ids: Array[int], destination: Vector2) -> int:
	if not destination.is_finite():
		return 0
	var accepted := 0
	var seen: Dictionary = {}
	for id in ids:
		if seen.has(id) or not units.has(id):
			continue
		seen[id] = true
		var ant = units[id]
		if ant.state.team_id != team:
			continue
		ant.state.move_to(destination, MOVE_BOUNDS)
		accepted += 1
	return accepted

func issue_stop(team: int, ids: Array[int]) -> void:
	for id in ids:
		if units.has(id) and units[id].state.team_id == team:
			units[id].state.stop()
