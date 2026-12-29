extends Node2D
const KINDS = ["", "farm", "house", "tower", "wall"]
var build = 0
var shots = []

func pos(t): return Vector2(t.x, t.y)

func nearest(p, reach):
	var best = null
	for t in Game.s.things:
		var d = p.distance_to(pos(t))
		if d < reach:
			reach = d
			best = t
	return best

func blocked(p):
	for t in Game.s.things:
		if t.k != "farm" and p.distance_to(pos(t)) < 24: return true
	return false

func can_place(p):
	return p.length() < 420 and nearest(p, 52) == null

func interact(p, front):
	if build > 0:
		var k = KINDS[build]
		if not can_place(front):
			Game.msg = "Lokasi tidak valid (bangun di dalam desa)"
		elif Game.pay(Game.buildings[k].cost):
			Game.s.things.append({"k":k,"x":front.x,"y":front.y,"hp":Game.buildings[k].hp,"g":-1.0})
			build = 0
		return
	var t = nearest(p, 60)
	if t == null: return
	var st = Game.stats()
	if t.k == "tree" or t.k == "rock":
		t.hp -= 1
		Game.add("wood" if t.k == "tree" else "stone", 3 if randf() < float(st.extra_loot) else 2)
		if t.k == "tree" and randf() < minf(1.0, 0.2 * float(st.drop_mult)):
			Game.add("berry", 1)
		elif t.k == "rock" and randf() < minf(1.0, 0.12 * float(st.drop_mult)):
			Game.add("iron_ore", 1)
		if t.hp <= 0: Game.s.things.erase(t)
	elif t.k == "farm":
		if t.g < 0:
			t.g = 0.0
			Game.msg = "Benih ditanam, siram dengan AKSI"
		elif t.g >= 1:
			t.g = -1.0
			Game.add("food", 4 if randf() < float(st.extra_loot) else 3)
			Game.gain(8)
		else:
			t.g = min(1.0, t.g + 0.15)
			Game.msg = "Disiram"
	elif t.hp < Game.buildings[t.k].hp and Game.pay(Game.recipes.repair.cost):
		t.hp = min(Game.buildings[t.k].hp, t.hp + Game.recipes.repair.hp)

func tick(delta, enemies):
	for t in Game.s.things:
		if t.k == "farm" and t.g >= 0: t.g = min(1.0, t.g + delta / 60.0)
		if t.k == "tower":
			t.cd = t.get("cd", 0.0) - delta
			if t.cd <= 0:
				for e in enemies:
					if e.position.distance_to(pos(t)) < 220:
						e.hurt(8)
						shots.append([pos(t), e.position, 0.15])
						t.cd = 1.0
						break
	for sh in shots: sh[2] -= delta
	shots = shots.filter(func(sh): return sh[2] > 0)
	queue_redraw()

func box(p, w, h, c): draw_rect(Rect2(p - Vector2(w, h) / 2, Vector2(w, h)), c)

func _draw():
	box(Vector2.ZERO, 2400, 1600, Color("3f7a3a"))
	draw_circle(Vector2.ZERO, 420, Color("5c8f45"))
	for t in Game.s.things:
		var p = pos(t)
		match t.k:
			"tree":
				box(p + Vector2(0,10), 8, 18, Color("6b4423"))
				draw_circle(p - Vector2(0,8), 18, Color("1f5c2a"))
			"rock": draw_circle(p, 15, Color("8d8d96"))
			"farm":
				box(p, 40, 40, Color("6e4b2a"))
				if t.g >= 0: draw_circle(p, 4 + 10 * t.g, Color("e8c547") if t.g >= 1 else Color("8fd14f"))
			"house":
				box(p + Vector2(0,6), 40, 28, Color("b98a5a"))
				draw_colored_polygon([p+Vector2(-26,-8), p+Vector2(0,-30), p+Vector2(26,-8)], Color("a33b32"))
				var walk = Vector2(sin(Game.s.t * 40 + p.x) * 34, 34)
				draw_circle(p + walk, 7, Color("e8b48c"))
			"tower":
				box(p, 24, 44, Color("77716a"))
				box(p - Vector2(0,24), 34, 10, Color("4d4842"))
			"wall": box(p, 44, 24, Color("8a6236"))
	if build > 0:
		var pl = get_parent().player
		var f = pl.position + pl.face * 56
		box(f, 40, 40, Color(0,1,0,0.4) if can_place(f) else Color(1,0,0,0.4))
	for sh in shots: draw_line(sh[0], sh[1], Color.YELLOW, 2)
