extends Node2D
func _ready() -> void:
	queue_redraw()
func _draw() -> void:
	var direction: Vector2 = get_meta("direction", Vector2.RIGHT)
	draw_line(-direction * 7.0, direction * 8.0, Color("e9d7a5"), 3.0)
	draw_line(direction * 8.0, direction * 3.0 + direction.rotated(0.65) * 4.0, Color("c8c8c8"), 2.0)
	draw_line(direction * 8.0, direction * 3.0 + direction.rotated(-0.65) * 4.0, Color("c8c8c8"), 2.0)
