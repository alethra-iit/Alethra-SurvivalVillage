extends Node2D
const Art = preload("res://scripts/world/art.gd")
const Gen = preload("res://scripts/world/gen.gd")
const KINDS = ["", "farm", "house", "tower", "wall", "workbench", "blacksmith", "chicken_coop", "cow_shed", "kitchen"]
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

func is_solid(k) -> bool:
	return Game.resources[k].solid if Game.resources.has(k) else k != "farm"

func blocked(p):
	for t in Game.s.things:
		if p.distance_to(pos(t)) < 24 and is_solid(t.k): return true
	return false

func can_place(p):
	return p.length() < 420 and nearest(p, 52) == null

# Mengembalikan jenis stasiun bila AKSI harus membuka layar crafting, selain itu "".
func interact(p, front) -> String:
	if build > 0:
		var k = KINDS[build]
		if not can_place(front):
			Game.msg = "Lokasi tidak valid (bangun di dalam desa)"
		elif Game.pay(Game.buildings[k].cost):
			Game.s.things.append(Gen.node(k, front, Game.buildings[k].hp))
			build = 0
		return ""
	var t = nearest(p, 60)
	if t == null: return ""
	if Game.resources.has(t.k):
		harvest(t)
	elif t.k == "farm":
		get_parent().menu.open_farm(t)
	else:
		var b = Game.buildings[t.k]
		var damaged = t.hp < b.hp
		# Stasiun rusak tetap bisa dipakai bila bahan perbaikan tidak cukup.
		if damaged and Game.pay(Game.recipes.repair.cost):
			t.hp = min(b.hp, t.hp + Game.recipes.repair.hp)
		elif b.get("station", false):
			return t.k
	return ""

func harvest(t):
	var r = Game.resources[t.k]
	if r.has("need") and Game.count(r.need) <= 0:
		Game.msg = "Butuh %s (buat di Workbench)" % Game.items[r.need].name
		return
	var n = int(r.per_hit)
	if r.has("tool") and Game.count(r.tool) > 0: n += int(r.bonus)
	t.hp -= 1
	Game.add(r.item, n)
	Game.msg = "+%d %s" % [n, Game.items[r.item].name]
	if t.hp <= 0:
		Game.s.things.erase(t)
		Game.s.depleted.append({"k":t.k, "x":t.x, "y":t.y, "left":float(r.respawn)})

# Muncul kembali bila waktunya habis dan tempatnya kosong.
func respawn(delta, player_pos):
	for i in range(Game.s.depleted.size() - 1, -1, -1):
		var d = Game.s.depleted[i]
		d.left -= delta
		var p = pos(d)
		if d.left <= 0 and p.distance_to(player_pos) > 60 and nearest(p, 40) == null:
			Game.s.things.append(Gen.node(d.k, p, Game.resources[d.k].hp))
			Game.s.depleted.remove_at(i)

# Ada stasiun jenis "kind" di dekat p?
func near_station(p, kind) -> bool:
	return Game.s.things.any(func(t): return t.k == kind and p.distance_to(pos(t)) < 90)

func tick(delta, enemies):
	respawn(delta, get_parent().player.position)
	for t in Game.s.things:
		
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

func _draw():
	Art.paint(self)
