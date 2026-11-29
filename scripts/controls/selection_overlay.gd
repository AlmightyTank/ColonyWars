extends Node2D
var dragging := false
var start := Vector2.ZERO
var finish := Vector2.ZERO
var marker := Vector2.ZERO
var marker_visible := false

func _draw() -> void:
	if dragging:
		var box := Rect2(start, finish - start).abs()
		draw_rect(box, Color(0.65, 0.94, 0.43, 0.12))
		draw_rect(box, Color("#b6f77c"), false, 1.5)
	if marker_visible:
		draw_arc(marker, 11.0, 0.0, TAU, 32, Color("#c5ff92"), 2.0, true)
		draw_line(marker - Vector2(15, 0), marker + Vector2(15, 0), Color("#c5ff92"), 1.5)
		draw_line(marker - Vector2(0, 15), marker + Vector2(0, 15), Color("#c5ff92"), 1.5)
