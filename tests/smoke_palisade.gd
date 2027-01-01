extends Node
# Pagar hiasan desa: di semua level tidak menutup jalan, jadwal NPC, atau jalur monster;
# tidak mengubah aturan membangun dan tidak masuk save.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
const Areas = preload("res://scripts/areas/areas.gd")
const Ground = preload("res://scripts/world/ground.gd")
const Village = preload("res://scripts/village_system.gd")
const Palisade = preload("res://scripts/world/palisade.gd")
const Path = preload("res://scripts/world/path.gd")
const Nav = preload("res://scripts/enemies/nav.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

# Semua titik "x, y" di dalam data (jadwal NPC).
func points(data, out: Array) -> void:
	if data is Dictionary:
		if data.has("x") and data.has("y"): out.append(Vector2(data.x, data.y))
		for v in data.values(): points(v, out)
	elif data is Array:
		for v in data: points(v, out)

# true bila A* (kisi path.gd atau nav.gd) benar-benar sampai, tidak berhenti di tengah.
func reaches(nav, from: Vector2, to: Vector2) -> bool:
	var a: Vector2i = nav.nearest_free(from)
	var b: Vector2i = nav.nearest_free(to)
	var route: PackedVector2Array = nav.grid.get_id_path(a, b)
	return not route.is_empty()

func _ready():
	Save.dir = "user://smoke_palisade/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var world = main.world
	var routine := []
	points(JSON.parse_string(FileAccess.get_file_as_string("res://data/schedules.json")), routine)
	var village: Array = Game.s.things.duplicate(true)

	for level in range(1, 7):
		Game.s.village_level = level
		var h := Palisade.line()
		var standing := Palisade.standing()
		check(standing.size() >= 8, "level %d: pagar terlalu sedikit (%d)" % [level, standing.size()])
		# Jalan yang benar-benar digambar.
		for road in Ground._roads().roads:
			for f in Palisade.pieces():
				check(not Ground._near(road, f.at, 24.0), "level %d: petak %s menimpa jalan" % [level, f.at])
		for p in routine:
			check(not Palisade.hits(Solid.body(p)), "level %d: jadwal NPC %s di dalam pagar" % [level, p])
		for s in Areas.signs():
			check(not Palisade.hits(Rect2(s.at + Vector2(-72, 14), Vector2(144, 12))), "level %d: papan arah tertimpa" % level)
		Path.checked = -Path.CHECK_MS
		Path.refresh()
		Nav.checked = -Nav.CHECK_MS
		Nav.refresh()
		for i in 16:
			var dir := Vector2.from_angle(TAU * i / 16)
			var out := dir * (h + 90.0)
			check(reaches(Path, Vector2(0, -40), out), "level %d: warga tidak bisa keluar ke %s" % [level, out])
			check(reaches(Nav, out, Vector2(0, -40)), "level %d: monster tidak bisa masuk dari %s" % [level, out])
		# Tengah tiap sisi bisa dilewati lurus.
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			for k in range(-12, 13):
				var p: Vector2 = d * (h + k * 8.0)
				check(not Palisade.hits(Solid.body(p)), "level %d: celah sisi %s tertutup" % [level, d])

	Game.s.village_level = 1
	Game.s.things = []
	Game.s.depleted = []
	var f: Dictionary = Palisade.standing().filter(func(q): return not q.vertical)[0]
	var at: Vector2 = f.at
	var above := at + Vector2(0, -30)
	check(world.blocked(at), "pagar tidak padat")
	check(not world.can_move(above, at), "pemain menembus pagar")
	check(world.can_move(at, above), "pemain yang telanjur di dalam tidak bisa keluar")
	check(Nav.bumps(above, at), "monster menembus pagar")

	# Pemain di balik deret mendatar tetap terlihat (tembus pandang).
	main.player.position = at + Vector2(0, -26)
	main.player.camera.force_update_scroll()
	world.Art.build(world)
	check(world.items.slice(0, world.used).any(func(i): return i.visible and i.modulate.a < 1.0 and i.position.x == at.x), "pagar tidak tembus pandang")

	# Pagar tidak boleh hilang karena pemain membangun: yang menimpanya ditolak.
	var edge := Vector2(signf(at.x) * 192, signf(at.y) * 288)
	check(world.can_place(edge, "wall"), "tembok di tepi area bangun ditolak")
	var before := Palisade.standing().size()
	for k in Game.buildings:
		var added := 0
		var lost := 0
		for x in range(-int(Village.build_half()), int(Village.build_half()), 24):
			for y in range(-int(Village.build_half()), int(Village.build_half()), 24):
				var q := Vector2(x, y)
				if not world.can_place(q, k): continue
				Game.s.things = [world.Gen.node(k, q, 100)]
				added += 1
				if Palisade.standing().size() != before: lost += 1
				Game.s.things = []
		check(added > 0 and lost == 0, "%s: %d dari %d lokasi menghilangkan pagar" % [k, lost, added])
	# Save lama yang alas bangunannya sudah menimpa pagar: petak itu tetap mengalah.
	Game.s.things = [world.Gen.node("house", at, 100)]
	check(Palisade.standing().size() < before, "petak tidak mengalah pada bangunan")

	# Tidak masuk save.
	Game.s.things = village
	var count: int = Game.s.things.size()
	Palisade.standing()
	check(Game.s.things.size() == count, "pagar menambah isi save")
	print("SMOKE PALISADE OK" if fails == 0 else "SMOKE PALISADE GAGAL")
	get_tree().quit(1 if fails else 0)
