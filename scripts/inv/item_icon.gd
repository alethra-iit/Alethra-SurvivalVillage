extends RefCounted
static func draw(ci: CanvasItem, c: Vector2, h: float, icon: String, col: Color) -> void:
	match icon:
		"wood":
			ci.draw_rect(Rect2(c + Vector2(-h * 0.72, -h * 0.28), Vector2(h * 1.44, h * 0.56)), col)
			ci.draw_rect(Rect2(c + Vector2(-h * 0.72, -h * 0.28), Vector2(h * 1.44, h * 0.16)), col.lightened(0.2))
			ci.draw_circle(c + Vector2(h * 0.62, 0), h * 0.27, col.lightened(0.32))
			ci.draw_circle(c + Vector2(h * 0.62, 0), h * 0.12, col.darkened(0.25))
		"stone":
			var pts = PackedVector2Array([c+Vector2(-h*0.65,h*0.35),c+Vector2(-h*0.52,-h*0.32),c+Vector2(0,-h*0.58),c+Vector2(h*0.62,-h*0.22),c+Vector2(h*0.55,h*0.42),c+Vector2(-h*0.18,h*0.52)])
			ci.draw_colored_polygon(pts, col)
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(-h*0.42,-h*0.24),c+Vector2(0,-h*0.48),c+Vector2(h*0.32,-h*0.14),c+Vector2(-h*0.08,h*0.02)]), col.lightened(0.28))
		"leather":
			var pts = PackedVector2Array([c+Vector2(-h*0.58,-h*0.52),c+Vector2(0,-h*0.32),c+Vector2(h*0.58,-h*0.52),c+Vector2(h*0.44,0),c+Vector2(h*0.62,h*0.52),c+Vector2(0,h*0.36),c+Vector2(-h*0.62,h*0.52),c+Vector2(-h*0.44,0)])
			ci.draw_colored_polygon(pts, col)
			ci.draw_line(c + Vector2(-h * 0.25, -h * 0.1), c + Vector2(h * 0.25, h * 0.1), col.darkened(0.35), 2.0)
		"food":
			ci.draw_circle(c + Vector2(0, h * 0.08), h * 0.55, Color("7c4a2d"))
			ci.draw_rect(Rect2(c + Vector2(-h * 0.62, -h * 0.05), Vector2(h * 1.24, h * 0.3)), col.lightened(0.1))
			ci.draw_arc(c + Vector2(0, -h * 0.05), h * 0.48, PI, TAU, 10, col, h * 0.32)
		"berry":
			ci.draw_circle(c + Vector2(-h * 0.28, h * 0.18), h * 0.32, col)
			ci.draw_circle(c + Vector2(h * 0.28, h * 0.18), h * 0.32, col.darkened(0.12))
			ci.draw_circle(c + Vector2(0, -h * 0.16), h * 0.3, col.lightened(0.14))
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-h*0.42),c+Vector2(h*0.36,-h*0.68),c+Vector2(h*0.44,-h*0.38)]), Color("4fa84b"))
		"herb":
			ci.draw_line(c + Vector2(0, h * 0.62), c + Vector2(0, -h * 0.3), col.darkened(0.35), 3.0)
			ci.draw_circle(c + Vector2(-h * 0.34, h * 0.02), h * 0.28, col)
			ci.draw_circle(c + Vector2(h * 0.34, h * 0.02), h * 0.28, col.darkened(0.1))
			ci.draw_circle(c + Vector2(0, -h * 0.36), h * 0.28, col.lightened(0.15))
		"bandage":
			ci.draw_rect(Rect2(c + Vector2(-h * 0.6, -h * 0.38), Vector2(h * 1.2, h * 0.76)), col)
			ci.draw_rect(Rect2(c + Vector2(-h * 0.1, -h * 0.26), Vector2(h * 0.2, h * 0.52)), Color("d94646"))
			ci.draw_rect(Rect2(c + Vector2(-h * 0.26, -h * 0.1), Vector2(h * 0.52, h * 0.2)), Color("d94646"))
		"bottle":
			ci.draw_rect(Rect2(c + Vector2(-h * 0.18, -h * 0.68), Vector2(h * 0.36, h * 0.22)), Color("9e7346"))
			ci.draw_circle(c + Vector2(0, h * 0.16), h * 0.46, Color("d5e8f0"))
			ci.draw_circle(c + Vector2(0, h * 0.2), h * 0.37, col)
		"apple":
			ci.draw_circle(c + Vector2(-h * 0.15, h * 0.1), h * 0.38, col)
			ci.draw_circle(c + Vector2(h * 0.15, h * 0.1), h * 0.38, col.darkened(0.08))
			ci.draw_line(c + Vector2(0, -h * 0.24), c + Vector2(0, -h * 0.58), Color("6b4423"), 2.5)
		"elixir":
			ci.draw_rect(Rect2(c + Vector2(-h * 0.16, -h * 0.68), Vector2(h * 0.32, h * 0.24)), Color("f2c94c"))
			var gem = PackedVector2Array([c+Vector2(0,-h*0.46),c+Vector2(h*0.54,h*0.06),c+Vector2(0,h*0.62),c+Vector2(-h*0.54,h*0.06)])
			ci.draw_colored_polygon(gem, col)
			ci.draw_polyline(PackedVector2Array([gem[0],gem[1],gem[2],gem[3],gem[0]]), Color("f2c94c"), 2.0)
		"leather_cap":
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(-h*0.6,h*0.22),c+Vector2(-h*0.48,-h*0.28),c+Vector2(-h*0.12,-h*0.58),c+Vector2(h*0.32,-h*0.42),c+Vector2(h*0.58,h*0.2)]), col)
			ci.draw_line(c + Vector2(-h * 0.62, h * 0.22), c + Vector2(h * 0.62, h * 0.22), col.lightened(0.35), 3.0)
		"hunter_vest":
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(-h*0.55,-h*0.48),c+Vector2(-h*0.18,-h*0.2),c+Vector2(0,-h*0.42),c+Vector2(h*0.18,-h*0.2),c+Vector2(h*0.55,-h*0.48),c+Vector2(h*0.48,h*0.56),c+Vector2(-h*0.48,h*0.56)]), col)
			ci.draw_line(c, c + Vector2(0, h * 0.52), col.lightened(0.35), 2.0)
		"sturdy_pants":
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(-h*0.5,-h*0.52),c+Vector2(h*0.5,-h*0.52),c+Vector2(h*0.4,h*0.55),c+Vector2(h*0.08,h*0.55),c,c+Vector2(-h*0.08,h*0.55),c+Vector2(-h*0.4,h*0.55)]), col)
		"swift_boots":
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(-h*0.42,-h*0.52),c+Vector2(h*0.2,-h*0.52),c+Vector2(h*0.28,h*0.1),c+Vector2(h*0.58,h*0.35),c+Vector2(h*0.5,h*0.55),c+Vector2(-h*0.52,h*0.55)]), col)
		"sword":
			ci.draw_line(c + Vector2(-h * 0.5, h * 0.5), c + Vector2(h * 0.42, -h * 0.48), Color("d9e2e8"), 4.0)
			ci.draw_line(c + Vector2(-h * 0.2, h * 0.12), c + Vector2(h * 0.28, h * 0.42), Color("9a6a3b"), 4.0)
			ci.draw_line(c + Vector2(-h * 0.48, h * 0.18), c + Vector2(-h * 0.12, h * 0.54), Color("e8c66a"), 3.0)
		"axe":
			ci.draw_line(c + Vector2(-h * 0.38, h * 0.55), c + Vector2(h * 0.35, -h * 0.52), Color("8a6236"), 4.0)
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(-h*0.05,-h*0.42),c+Vector2(h*0.56,-h*0.58),c+Vector2(h*0.48,h*0.05),c+Vector2(h*0.08,h*0.2)]), col)
		"shield":
			var shield_pts = PackedVector2Array([c+Vector2(-h*0.5,-h*0.5),c+Vector2(h*0.5,-h*0.5),c+Vector2(h*0.42,h*0.18),c+Vector2(0,h*0.6),c+Vector2(-h*0.42,h*0.18)])
			ci.draw_colored_polygon(shield_pts, col)
			ci.draw_polyline(PackedVector2Array([shield_pts[0],shield_pts[1],shield_pts[2],shield_pts[3],shield_pts[4],shield_pts[0]]), col.lightened(0.35), 2.0)
		"ring":
			ci.draw_arc(c, h * 0.42, 0, TAU, 24, col, h * 0.18)
			ci.draw_circle(c + Vector2(0,-h*0.38), h * 0.16, col.lightened(0.35))
		"amulet":
			ci.draw_arc(c + Vector2(0,-h*0.05), h * 0.48, PI * 0.05, PI * 0.95, 16, col.lightened(0.2), 3.0)
			ci.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-h*0.16),c+Vector2(h*0.28,h*0.18),c+Vector2(0,h*0.55),c+Vector2(-h*0.28,h*0.18)]), col)
		"charm":
			var charm_pts = PackedVector2Array([c+Vector2(0,-h*0.62),c+Vector2(h*0.18,-h*0.18),c+Vector2(h*0.6,0),c+Vector2(h*0.18,h*0.18),c+Vector2(0,h*0.62),c+Vector2(-h*0.18,h*0.18),c+Vector2(-h*0.6,0),c+Vector2(-h*0.18,-h*0.18)])
			ci.draw_colored_polygon(charm_pts, col)
		_:
			ci.draw_rect(Rect2(c - Vector2(h, h) * 0.5, Vector2(h, h)), col)
