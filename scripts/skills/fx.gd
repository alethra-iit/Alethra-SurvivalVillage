extends Node2D
# Efek visual ability (digambar lewat kode) dan aura Seruan Desa.
const Skills = preload("res://scripts/skills/skills.gd")
const MAX_EFFECTS = 40
var list := []
var player
var clock := 0.0

func add(kind: String, at: Vector2, seconds: float, size: float, color := Color.WHITE) -> void:
	if list.size() >= MAX_EFFECTS: list.pop_front()
	list.append({"kind":kind, "at":at, "dur":seconds, "t":0.0, "size":size, "color":color})

func clear() -> void:
	list = []
	queue_redraw()

func _process(delta: float) -> void:
	var aura := Skills.buff("rally") > 0
	if list.is_empty() and not aura:
		if clock != 0.0:
			clock = 0.0
			queue_redraw()
		return
	clock += delta
	for e in list: e.t += delta
	list = list.filter(func(e): return e.t < e.dur)
	queue_redraw()

func _draw() -> void:
	if player != null and Skills.buff("rally") > 0:
		var r := 24.0 + sin(clock * 6.0) * 3.0
		draw_arc(player.position, r, 0, TAU, 32, Color(1, 0.83, 0.3, 0.8), 3)
	for e in list:
		var f: float = e.t / e.dur
		var fade: float = 1.0 - f
		match e.kind:
			"whirl":
				var center: Vector2 = player.position
				for k in 3:
					var a: float = f * TAU * 2.0 + k * TAU / 3.0
					draw_arc(center, e.size * (0.45 + 0.55 * f), a, a + 1.6, 16, Color(0.95, 0.97, 1, fade), 7)
				draw_circle(center, e.size, Color(1, 1, 1, 0.12 * fade))
			"hit":
				for k in 4:
					var dir := Vector2.from_angle(PI / 4 + k * PI / 2)
					draw_line(e.at + dir * (4 + 10 * f), e.at + dir * (e.size + 10 * f), Color(1, 0.9, 0.3, fade), 3)
			"heal":
				draw_arc(player.position, e.size + 20 * f, 0, TAU, 32, Color(0.4, 1, 0.5, fade), 3)
				for k in 6:
					var at: Vector2 = player.position + Vector2(-20 + k * 8, 10 - 45 * f - (k % 3) * 8)
					draw_line(at - Vector2(4, 0), at + Vector2(4, 0), Color(0.5, 1, 0.55, fade), 2)
					draw_line(at - Vector2(0, 4), at + Vector2(0, 4), Color(0.5, 1, 0.55, fade), 2)
			"rain":
				draw_circle(e.at, e.size, Color(0.35, 0.7, 1, 0.18 * fade))
				for k in 10:
					var drop: Vector2 = e.at + Vector2(-27 + k * 6, -52 + fmod(e.t * 110.0 + k * 17, 62))
					draw_line(drop, drop + Vector2(-2, 8), Color(0.55, 0.8, 1, minf(1.0, fade * 2)), 2)
			"spark":
				for k in 8:
					var at: Vector2 = e.at + Vector2.from_angle(k * TAU / 8 + 0.3) * e.size * (0.3 + f)
					draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), Color(e.color, fade))
			"ring":
				draw_arc(e.at, e.size * f, 0, TAU, 64, Color(e.color, fade), 5)
