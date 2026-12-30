extends Node2D
var dir = Vector2.RIGHT
var left = 0.0
var weapon

func fire(at, towards, w):
	position = at
	dir = towards
	rotation = dir.angle()
	left = w.range
	weapon = w

func _draw():
	draw_line(Vector2(-14, 0), Vector2(6, 0), Color("d8c39a"), 2)
	draw_colored_polygon([Vector2(11, 0), Vector2(5, -4), Vector2(5, 4)], Color("dfe3ea"))
	draw_line(Vector2(-14, -3), Vector2(-9, 0), Color.WHITE, 1.5)
	draw_line(Vector2(-14, 3), Vector2(-9, 0), Color.WHITE, 1.5)
