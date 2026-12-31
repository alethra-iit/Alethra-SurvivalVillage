extends Node
# Peti, tong, dan lapak hiasan (Tahap 4C): tidak menutup jalan, jadwal NPC, pos penjaga,
# atau jalur monster; tidak meninggalkan kantong terkurung; mengalah pada bangunan;
# tidak masuk save.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Ground = preload("res://scripts/world/ground.gd")
const Decor = preload("res://scripts/world/decor.gd")
const Palisade = preload("res://scripts/world/palisade.gd")
const Guards = preload("res://scripts/defense/guards.gd")
const Path = preload("res://scripts/world/path.gd")
const Nav = preload("res://scripts/enemies/nav.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

# Titik jadwal NPC desa (NPC tanpa "area").
func spots() -> Array:
	var out := []
	for id in Game.npcs.people:
		if Game.npcs.people[id].has("area"): continue
		var d: Dictionary = Game.schedules.people[id]
		for row in d.routine + [d.wet, d.market]: out.append(Vector2(row.x, row.y))
		var shelter: Array = Game.npcs.people[id].shelter
		out.append(Vector2(shelter[0], shelter[1]))
	for i in 6: out.append(Guards.post_of(i, []))
	return out

# Rute harus benar-benar sampai (bukan rute sebagian).
func reaches(nav, from: Vector2, to: Vector2) -> bool:
	var route: PackedVector2Array = nav.grid.get_id_path(nav.nearest_free(from), nav.nearest_free(to))
	return not route.is_empty()

func _ready():
	Save.dir = "user://smoke_market/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var world = main.world
	var village: Array = Game.s.things.duplicate(true)
	check(Decor.standing().size() == Decor.PIECES.size(), "ada benda tersembunyi di game baru")

	for i in Decor.PIECES.size():
		var a := Decor.rect(Decor.PIECES[i])
		for j in range(i + 1, Decor.PIECES.size()):
			check(not a.intersects(Decor.rect(Decor.PIECES[j])), "alas %d dan %d bertumpuk" % [i, j])

	for level in range(1, 7):
		Game.s.village_level = level
		for road in Ground._roads().roads:
			for d in Decor.PIECES:
				var r := Decor.rect(d)
				for p in [r.position, r.end, r.get_center(), Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
					check(not Ground._near(road, p, 4.0), "level %d: %s %s di atas jalan" % [level, d.k, d.at])
		for p in spots():
			check(not Decor.hits(Solid.body(p)), "level %d: jadwal/pos %s di dalam benda" % [level, p])
		for d in Decor.PIECES:
			check(not Palisade.hits(Decor.rect(d).grow(12)), "level %d: %s menempel pagar" % [level, d.at])
		Path.checked = -Path.CHECK_MS
		Path.refresh()
		Nav.checked = -Nav.CHECK_MS
		Nav.refresh()
		for p in spots():
			check(reaches(Path, Vector2(0, -40), p), "level %d: warga tidak sampai ke %s" % [level, p])
		for i in 16:
			var out := Vector2.from_angle(TAU * i / 16) * (Palisade.line() + 90.0)
			check(reaches(Nav, out, Vector2(0, -40)), "level %d: monster tidak bisa masuk dari %s" % [level, out])
		# Semua petak kosong di sekitar benda tetap tersambung ke pusat desa.
		for nav in [Path, Nav]:
			for d in Decor.PIECES:
				var near := Decor.rect(d).grow(24)
				for y in range(int(near.position.y), int(near.end.y) + 1, 16):
					for x in range(int(near.position.x), int(near.end.x) + 1, 16):
						var c: Vector2i = nav.cell(Vector2(x, y))
						if nav.walkable(c):
							check(reaches(nav, nav.center(c), Vector2(0, -40)), "level %d: petak terkurung di %s" % [level, c])

	Game.s.village_level = 1
	Game.s.things = []
	Game.s.depleted = []
	var stall: Dictionary = Decor.PIECES[0]
	var at: Vector2 = stall.at
	var below := at + Vector2(0, 20)
	check(world.blocked(at + Vector2(0, -9)), "lapak tidak padat")
	check(not world.can_move(below, at + Vector2(0, -9)), "pemain menembus lapak")
	check(world.can_move(at + Vector2(0, -9), below), "pemain yang telanjur di dalam tidak bisa keluar")
	check(Nav.bumps(below, at + Vector2(0, -9)), "monster menembus lapak")
	check(below.distance_to(Vector2(80, 60)) < float(Game.npcs.talk_range), "Bu Ratna tidak bisa diajak bicara dari depan lapak")

	# Pemain di balik lapak tetap terlihat (tembus pandang).
	main.player.position = at + Vector2(0, -40)
	main.player.camera.force_update_scroll()
	world.Art.build(world)
	check(world.items.slice(0, world.used).any(func(i): return i.visible and i.modulate.a < 1.0 and i.position.x == at.x), "lapak tidak tembus pandang")

	# Aturan membangun tidak berubah: petaknya boleh dipakai, bendanya mengalah.
	main.player.position = Vector2(0, 40)
	# Rumah diuji di lapak roti (lapak sayur terlalu dekat api unggun untuk rumah).
	for case in [["house", Decor.PIECES[2]], ["farm", stall], ["wall", stall]]:
		var k: String = case[0]
		var piece: Dictionary = case[1]
		Game.s.things = []
		check(world.can_place(piece.at, k), "%s ditolak di tempat lapak" % k)
		Game.s.things = [world.Gen.node(k, piece.at, 100)]
		check(not Decor.standing().has(piece), "lapak tidak mengalah pada %s" % k)

	# Tidak masuk save.
	Game.s.things = village
	var count: int = Game.s.things.size()
	Decor.standing()
	check(Game.s.things.size() == count, "hiasan menambah isi save")
	print("SMOKE MARKET OK" if fails == 0 else "SMOKE MARKET GAGAL")
	get_tree().quit(1 if fails else 0)
