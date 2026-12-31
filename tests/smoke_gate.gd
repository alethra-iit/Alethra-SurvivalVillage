extends Node
# Gerbang desa dan tembok batu (Tahap 4B): bukaan bisa dilewati pemain, warga, dan monster di
# semua level; pilar padat; daun pintu ikut hilang bila pilarnya tertimpa; save tidak berubah.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Ground = preload("res://scripts/world/ground.gd")
const Palisade = preload("res://scripts/world/palisade.gd")
const Path = preload("res://scripts/world/path.gd")
const Nav = preload("res://scripts/enemies/nav.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func _ready():
	Save.dir = "user://smoke_gate/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var world = main.world
	var count: int = Game.s.things.size()
	Game.s.things = []
	Game.s.depleted = []

	for level in range(1, 7):
		Game.s.village_level = level
		var h := Palisade.line()
		var gates := Palisade.standing().filter(func(f): return f.has("gate"))
		check(gates.size() == 16, "level %d: bagian gerbang %d, harusnya 16" % [level, gates.size()])
		for road in Ground._roads().roads:
			for f in gates:
				var r := Palisade.rect(f)
				check(not Ground._near(road, r.get_center(), 0.0), "level %d: gerbang %s menimpa jalan" % [level, r])
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var across: Vector2 = d.orthogonal()
			# Jalan lurus dari dalam ke luar, juga agak ke pinggir bukaan.
			for side in [-32.0, 0.0, 32.0]:
				var at: Vector2 = d * (h - 70.0) + across * side
				while at.dot(d) < h + 70.0:
					var to: Vector2 = at + d * 4.0
					if not world.can_move(at, to) or Nav.bumps(at, to):
						check(false, "level %d: bukaan %s tertahan di %s" % [level, d, to])
						break
					at = to
			Path.checked = -Path.CHECK_MS
			Path.refresh()
			Nav.checked = -Nav.CHECK_MS
			Nav.refresh()
			check(Path.clear(d * (h - 70.0), d * (h + 70.0)), "level %d: warga tidak bisa lurus lewat %s" % [level, d])
			check(Nav.clear(d * (h + 70.0), d * (h - 70.0)), "level %d: monster tidak bisa lurus lewat %s" % [level, d])

	Game.s.village_level = 1
	var posts := Palisade.standing().filter(func(f): return f.get("gate", -1) == 0)
	for f in posts:
		check(world.blocked(Palisade.rect(f).get_center() - Vector2(0, 9)), "pilar %s tidak padat" % f.at)
	var post: Dictionary = posts[0]
	Game.s.things = [world.Gen.node("rock", post.at, 100)]
	check(not Palisade.standing().any(func(f): return f.at == post.at), "daun pintu tertinggal tanpa pilar")

	# Gambar tembok batu: semua sambungan, dengan pemain di belakangnya.
	Game.s.things = []
	for k in range(-2, 3):
		for kind_at in [Vector2(48 * k, 0), Vector2(0, 48 * k)]:
			if Game.s.things.any(func(t): return Vector2(t.x, t.y) == kind_at): continue
			var t: Dictionary = world.Gen.node("stone_wall", kind_at, 100)
			t.merge({"level":1,"paid":{},"rotation":0,"under_construction":false}, true)
			Game.s.things.append(t)
	main.player.position = Vector2(48, -26)
	main.player.camera.force_update_scroll()
	world.Art.build(world)
	check(world.items.slice(0, world.used).any(func(i): return i.visible and i.modulate.a < 1.0), "tembok batu tidak tembus pandang")
	for i in 3: await get_tree().process_frame

	check(count > 0, "desa kosong")
	print("SMOKE GATE OK" if fails == 0 else "SMOKE GATE GAGAL")
	get_tree().quit(1 if fails else 0)
