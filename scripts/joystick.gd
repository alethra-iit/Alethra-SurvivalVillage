class_name Joystick
extends Control
const R := 90.0
const DEAD := 0.14 # zona mati: getaran jempol tidak menggerakkan karakter
var fixed := true # pangkal diam di tempat; false = muncul di bawah jempol
var value := Vector2.ZERO
var finger := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO # posisi tombol relatif terhadap pangkal, -1..1

func base() -> Vector2:
	return Vector2(170, size.y - 170)

# Mode tetap hanya menerima sentuhan di sekitar pangkal.
func accepts(at: Vector2) -> bool:
	return at.distance_to(base()) <= R * 2.0 if fixed else at.x < size.x * 0.5

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		# Indeks sama ditekan lagi = kejadian lepas sebelumnya hilang; lepaskan dulu.
		if e.pressed and e.index == finger:
			reset()
		if e.pressed and finger == -1 and is_visible_in_tree() and accepts(e.position):
			finger = e.index
			origin = base() if fixed else e.position
			drag(e.position)
		elif not e.pressed and e.index == finger:
			reset()
	elif e is InputEventScreenDrag and e.index == finger:
		drag(e.position)

func drag(at: Vector2) -> void:
	var d: Vector2 = at - origin
	# Pangkal mengikuti jempol, jadi balik arah tidak perlu menggeser jauh.
	if fixed:
		d = d.limit_length(R)
	elif d.length() > R:
		origin = at - d.limit_length(R)
		d = at - origin
	knob = d / R
	var len := knob.length()
	value = Vector2.ZERO if len <= DEAD else knob / len * minf(1.0, (len - DEAD) / (1.0 - DEAD))
	queue_redraw()

func reset() -> void:
	finger = -1
	value = Vector2.ZERO
	knob = Vector2.ZERO
	queue_redraw()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		reset()

func _draw() -> void:
	var c := origin if finger != -1 else base()
	draw_circle(c, R, Color(1, 1, 1, 0.18))
	draw_circle(c + knob * R, 38, Color(1, 0.93, 0.75, 0.75))
