extends RefCounted
# Gambar Penguasa Retakan beserta penanda hantaman dan cincinnya.

static func paint(e) -> void:
	var d: Dictionary = e.d.boss
	if e.ring_t > 0.0:
		# Cincin terisi: aman di dalam lingkaran kecil atau di luar lingkaran besar.
		var f := 1.0 - clampf(e.ring_t / float(d.ring_windup), 0, 1)
		var mid := (float(d.ring_inner) + float(d.ring_outer)) / 2.0
		var width := float(d.ring_outer) - float(d.ring_inner)
		e.draw_arc(Vector2.ZERO, mid, 0, TAU, 64, Color(0.75, 0.3, 1.0, 0.15 + 0.3 * f), width)
		for radius in [float(d.ring_inner), float(d.ring_outer)]:
			e.draw_arc(Vector2.ZERO, radius, 0, TAU, 64, Color("d98cff"), 3)
	if e.slam_t > 0.0:
		var at: Vector2 = e.slam_at - e.position
		var f := 1.0 - clampf(e.slam_t / float(d.slam_windup), 0, 1)
		e.draw_circle(at, float(d.slam_radius), Color(1, 0.2, 0.5, 0.15 + 0.25 * f))
		e.draw_arc(at, float(d.slam_radius) * f, 0, TAU, 32, Color("ff4a9a"), 3)
		e.draw_arc(at, float(d.slam_radius), 0, TAU, 32, Color("ff4a9a"), 2)
