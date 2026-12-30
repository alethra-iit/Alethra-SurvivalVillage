extends RefCounted
const Sprites = preload("res://scripts/art/sprites.gd")
# Gambar monster lewat kode.
const RiftArt = preload("res://scripts/story/rift_art.gd")

static func paint(e):
	var d = e.d
	var r = float(d.size)
	# Ancang-ancang: lingkaran merah yang membesar = serangan akan datang.
	if e.state == "attack":
		var f = 1.0 - clampf(e.windup / d.windup, 0, 1)
		e.draw_circle(Vector2.ZERO, d.range, Color(1, 0.2, 0.1, 0.12 + 0.2 * f))
		e.draw_arc(Vector2.ZERO, d.range * f, 0, TAU, 24, Color(1, 0.3, 0.2), 2)
	var m := Sprites.motion(e.get_instance_id(), e.position)
	var tint := Color.WHITE
	if e.kind == "crystal_golem":
		_boss(e, r)
		if e.enraged(): tint = Color("ff9ab8")
	elif e.kind == "rift_lord":
		RiftArt.paint(e)
		if e.enraged(): tint = Color("ff8098")
	Sprites.monster(e, e.kind, r, m[0], m[1], tint)
	e.draw_rect(Rect2(-14, -r - 9, 28.0 * max(e.hp, 0) / e.max_hp, 4), Color.RED)
	if e.show_ai:
		e.draw_string(ThemeDB.fallback_font, Vector2(-30, r + 14), e.state, HORIZONTAL_ALIGNMENT_CENTER, 60, 11)
		e.draw_arc(Vector2.ZERO, e.sight(), 0, TAU, 48, Color(1, 1, 0, 0.25), 1)

static func _boss(e, _r: float):
	if e.slam_t > 0.0:
		var at: Vector2 = e.slam_at - e.position
		var reach := float(e.d.boss.slam_radius)
		var f := 1.0 - clampf(e.slam_t / float(e.d.boss.slam_windup), 0, 1)
		e.draw_circle(at, reach, Color(1, 0.2, 0.5, 0.15 + 0.25 * f))
		e.draw_arc(at, reach * f, 0, TAU, 32, Color("ff4a9a"), 3)
		e.draw_arc(at, reach, 0, TAU, 32, Color("ff4a9a"), 2)
