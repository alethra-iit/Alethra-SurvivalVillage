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
	queue_redraw()

func _process(_delta):
	if visible: queue_redraw()  # jejak memanjang mengikuti jarak tempuh

func _draw():
	# Jejak angin, tidak pernah lebih panjang dari jarak yang sudah ditempuh.
	var trail: float = minf(weapon.range - left, 46.0) if weapon else 0.0
	if trail > 1.0:
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -2.5), Vector2(-10 - trail, 0), Vector2(-10, 2.5)]), Color(0.85, 0.94, 1.0, 0.55))
		for s in [-5.0, 5.0]: draw_line(Vector2(-8, s), Vector2(-8 - trail * 0.6, s), Color(1, 1, 1, 0.35), 1.0)
	draw_line(Vector2(-14, 0), Vector2(6, 0), Color("d8c39a"), 2)
	draw_colored_polygon([Vector2(11, 0), Vector2(5, -4), Vector2(5, 4)], Color("dfe3ea"))
	draw_line(Vector2(-14, -3), Vector2(-9, 0), Color.WHITE, 1.5)
	draw_line(Vector2(-14, 3), Vector2(-9, 0), Color.WHITE, 1.5)
