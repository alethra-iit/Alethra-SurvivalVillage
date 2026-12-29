extends Node2D
const BuildingSystem = preload("res://scripts/building_system.gd")
const KINDS = ["", "farm", "house", "tower", "wall", "workbench", "blacksmith", "chicken_coop", "cow_barn", "warehouse"]
var build = 0
var selected_kind := ""
var build_rotation := 0.0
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
			var def: Dictionary = Game.buildings[k]
			var duration := float(def.get("build_time", 0.0))
			Game.s.things.append({"k":k,"x":front.x,"y":front.y,"hp":0.0,"g":-1.0,"level":1,"constructing":duration > 0.0,"build_left":duration,"rotation":build_rotation})
			Game.msg = "%s mulai dibangun (%d detik)" % [k.capitalize(), roundi(duration)]
			build = 0
			selected_kind = ""
		return
	var t = nearest(p, 60)
	if t == null: return
	if bool(t.get("constructing", false)):
		Game.msg = "Bangunan masih dalam konstruksi"
		return
	if t.k in Game.resources:
		if float(t.get("hp", 0.0)) <= 0.0:
			Game.msg = "Sumber daya pulih dalam %.0f dtk" % float(t.get("respawn", 0.0)); return
		var req = str(Game.resources[t.k].get("tool", ""))
		var has_tool = req == "" or Game.tool_type() == req
		if req in ["axe", "pickaxe"] and not has_tool and t.k in ["copper_vein", "iron_vein", "coal_vein"]:
			Game.msg = "Bijih memerlukan %s" % ("Kapak" if req == "axe" else "Beliung"); return
		# Tangan kosong masih dapat mengumpulkan kayu/batu, tetapi jauh lebih lambat.
		t.hp = float(t.get("hp", 3.0)) - (1.0 if has_tool else 0.5)
		if t.hp <= 0:
			var data: Dictionary = Game.resources[t.k]
			var rng = RandomNumberGenerator.new(); rng.randomize()
			var amount = rng.randi_range(int(data.min), int(data.max)) if has_tool else 1
			Game.add(str(data.item), amount)
			t.respawn = float(data.respawn)
			Game.msg = "+%d %s · sumber daya akan muncul kembali" % [amount, Game.items[data.item].name]
		else:
			Game.msg = "Mengumpulkan %s (%d/3)" % [Game.items[Game.resources[t.k].item].name, 3 - int(t.hp)]
	elif t.k == "farm":
		const Farming = preload("res://scripts/farming.gd")
		if not bool(t.get("tilled", false)):
			Farming.interact(t)
		elif str(t.get("crop", "")) == "" and str(Game.s.get("selected_seed", "")) != "":
			Farming.plant(t, str(Game.s.selected_seed))
		else:
			Farming.interact(t)
	elif t.k in ["workbench", "blacksmith"]:
		Game.msg = "Buka TEMPA untuk melihat resep %s" % t.k.capitalize()
	elif t.hp < Game.buildings[t.k].hp and Game.pay(Game.recipes.repair.cost):
		t.hp = min(Game.buildings[t.k].hp, t.hp + Game.recipes.repair.hp)

func tick(delta, enemies):
	for t in Game.s.things:
		if bool(t.get("constructing", false)):
			t.build_left = maxf(0.0, float(t.get("build_left", 0.0)) - delta)
			if t.build_left <= 0.0:
				BuildingSystem.complete(t)
				Game.ensure_inventory_capacity()
			continue
		if t.k in Game.resources and float(t.get("hp", 0.0)) <= 0.0:
			t.respawn = maxf(0.0, float(t.get("respawn", 0.0)) - delta)
			if t.respawn <= 0.0:
				t.hp = 3.0
				Game.msg = "Sumber daya %s telah pulih" % t.k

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
				if t.hp > 0:
					box(p + Vector2(0,10), 8, 18, Color("6b4423")); draw_circle(p - Vector2(0,8), 18, Color("1f5c2a"))
			"rock":
				if t.hp > 0: draw_circle(p, 15, Color("8d8d96"))
			"copper_vein":
				if t.hp > 0: draw_circle(p, 17, Color("9b684b")); draw_circle(p + Vector2(-4,-3), 5, Color("d68a52"))
			"iron_vein":
				if t.hp > 0: draw_circle(p, 17, Color("737d88")); draw_circle(p + Vector2(-4,-3), 5, Color("c4cbd2"))
			"coal_vein":
				if t.hp > 0: draw_circle(p, 16, Color("30343a"))
			"fiber_plant":
				if t.hp > 0: draw_line(p + Vector2(0,8), p + Vector2(-7,-10), Color("a5b76b"), 4); draw_line(p + Vector2(0,8), p + Vector2(8,-12), Color("a5b76b"), 4)
			"herb_plant":
				if t.hp > 0: draw_circle(p, 9, Color("6fae55")); draw_circle(p + Vector2(-5,-5), 4, Color("b4d879"))
			"farm":
				box(p, 40, 40, Color("6e4b2a"))
				if str(t.get("crop", "")) != "":
					var grown = float(t.get("growth", 0.0)) / 3.0
					draw_circle(p, 4 + 10 * clampf(grown, 0.0, 1.0), Color("e8c547") if grown >= 1.0 else Color("8fd14f"))
			"chicken_coop":
				box(p, 48, 34, Color("b88b55")); box(p + Vector2(0,-18), 54, 9, Color("a33b32")); draw_circle(p + Vector2(0,5), 5, Color("f0e4c7"))
			"cow_barn":
				box(p, 54, 40, Color("a47c52")); box(p + Vector2(0,-22), 60, 10, Color("704a36")); draw_circle(p, 9, Color("eee8d8"))
			"house":
				box(p + Vector2(0,6), 40, 28, Color("b98a5a"))
				draw_colored_polygon([p+Vector2(-26,-8), p+Vector2(0,-30), p+Vector2(26,-8)], Color("a33b32"))
				var walk = Vector2(sin(Game.s.t * 40 + p.x) * 34, 34)
				draw_circle(p + walk, 7, Color("e8b48c"))
			"tower":
				box(p, 24, 44, Color("77716a"))
				box(p - Vector2(0,24), 34, 10, Color("4d4842"))
			"wall": box(p, 44, 24, Color("8a6236"))
			"workbench":
				box(p, 42, 26, Color("80552f")); box(p + Vector2(0,-12), 48, 7, Color("c08b50"))
			"blacksmith":
				box(p, 44, 34, Color("55565b")); draw_circle(p + Vector2(0,-15), 8, Color("ed8b36"))
			"warehouse":
				box(p, 58, 42, Color("8c7047")); box(p + Vector2(0,-22), 64, 9, Color("59452f")); draw_rect(Rect2(p + Vector2(-10,-3), Vector2(20,25)), Color("4b3929"))
	for thing in Game.s.things:
		if bool(thing.get("constructing", false)):
			var bp := pos(thing)
			draw_rect(Rect2(bp + Vector2(-24,-34), Vector2(48,5)), Color("242424"))
			draw_rect(Rect2(bp + Vector2(-24,-34), Vector2(48 * clampf(1.0 - float(thing.build_left) / maxf(1.0, float(Game.buildings.get(str(thing.k), {}).get("build_time", 1))), 0.0, 1.0),5)), Color("e8c547"))
			draw_string(ThemeDB.fallback_font, bp + Vector2(-24,-40), "%ds" % ceili(float(thing.build_left)), HORIZONTAL_ALIGNMENT_LEFT, 48, 10, Color.WHITE)
	if build > 0:
		var pl = get_parent().player
		var f = pl.position + pl.face * 56
		var ghost_color := Color(0,1,0,0.38) if can_place(f) else Color(1,0,0,0.38)
		draw_set_transform(f, build_rotation, Vector2.ONE)
		draw_rect(Rect2(-24,-20,48,40), ghost_color)
		draw_rect(Rect2(-24,-20,48,40), Color.WHITE, false, 2.0)
		draw_line(Vector2.ZERO, Vector2.RIGHT * 24, Color.WHITE, 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var font = ThemeDB.fallback_font
		draw_string(font, f + Vector2(-35,-28), selected_kind.capitalize(), HORIZONTAL_ALIGNMENT_LEFT, 110, 12, Color.WHITE)

	for sh in shots: draw_line(sh[0], sh[1], Color.YELLOW, 2)
