class_name Joystick
extends Control
const R := 90.0
var value := Vector2.ZERO
var finger := -1
var origin := Vector2.ZERO

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and finger == -1 and e.position.x < size.x * 0.5:
			finger = e.index
			origin = e.position
		elif not e.pressed and e.index == finger:
			reset()
		queue_redraw()
	elif e is InputEventScreenDrag and e.index == finger:
		value = ((e.position - origin) / R).limit_length()
		queue_redraw()

func reset() -> void:
	finger = -1
	value = Vector2.ZERO
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		reset()

func _draw() -> void:
	var c := origin if finger != -1 else Vector2(170, size.y - 170)
	draw_circle(c, R, Color(1, 1, 1, 0.18))
	draw_circle(c + value * R, 38, Color(1, 0.93, 0.75, 0.75))
