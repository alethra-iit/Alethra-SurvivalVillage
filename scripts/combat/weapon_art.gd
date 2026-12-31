extends RefCounted
# Jejak serangan pemain. Senjata dan tangannya ada di sprite (tools/make_weapons.py).
# t: 0..1 selama serangan, 1 = diam.

static func paint(p, type, t):
	if t >= 1.0 or type != "sword": return  # pukulan, tombak, busur: cukup dari sprite
	var a = p.face.angle()
	p.draw_arc(Vector2(0, -6), 32, a - 1.3, a + lerpf(-0.4, 1.3, minf(t * 3.0, 1.0)), 12, Color(1, 1, 1, 0.7 * (1.0 - t)), 5)
