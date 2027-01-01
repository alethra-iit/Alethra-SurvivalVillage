extends Node
# Urutan depan/belakang, collision per bentuk benda, dan sambungan tembok.
const Save = preload("res://scripts/save.gd")
const Solid = preload("res://scripts/world/solid.gd")
var fails := 0
var main

func check(ok: bool, what: String):
	if not ok:
		fails += 1
		print("GAGAL: " + what)

func frames(n: int):
	for i in n: await get_tree().process_frame

func node(kind: String, at: Vector2, rot := 0) -> Dictionary:
	var hp = Game.buildings[kind].hp if Game.buildings.has(kind) else Game.resources[kind].hp
	var t: Dictionary = main.world.Gen.node(kind, at, hp)
	t.merge({"level":1, "paid":{}, "rotation":rot, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

# Berjalan lurus sampai tertahan, lewat gerak pemain yang sebenarnya.
func walk(from: Vector2, dir: Vector2, run := false, delta := 1.0 / 60.0) -> Vector2:
	main.player.position = from
	main.player.stamina = 100.0
	for i in 120: main.player.move(delta, dir, run, main.world)
	return main.player.position

func _ready():
	Save.dir = "user://smoke_depth/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	main.set_process(false)
	var c := Vector2(0, -250)
	for kind in Solid.FOOT:
		Game.s.things = []
		var t := node(kind, c)
		var f: Rect2 = Solid.FOOT[kind]
		var mid := c + f.get_center() - Vector2(0, 9)
		for dir in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
			var end := walk(mid - dir * maxf(80.0, f.size.x / 2.0 + 40.0), dir)
			check((end - mid).dot(dir) < 0 and not Solid.hits(t, Solid.body(end), Game.s.things),
				"%s tembus dari arah %s: %s" % [kind, dir, end - c])
		# Urutan gambar: di utara benda = di belakang, di selatan = di depan.
		var sort_y: float = c.y + f.end.y - Solid.FEET
		var north := walk(mid - Vector2(0, 80), Vector2.DOWN)
		var south := walk(mid + Vector2(0, 80), Vector2.UP)
		check(north.y < sort_y and south.y > sort_y, "%s urutan depan/belakang %s %s %s" % [kind, north.y, sort_y, south.y])

	# Barisan tembok tidak boleh bercelah, juga di sambungan, saat lari dan frame lambat.
	for kind in ["wall", "stone_wall"]:
		Game.s.things = []
		for i in 4: node(kind, Vector2(i * 48, -288))
		for x in range(-4, 148, 4):
			check(walk(Vector2(x, -340), Vector2.DOWN, true, 1.0 / 20.0).y < -288, "celah %s di x=%d" % [kind, x])
	# Sudut L tersambung; tembok sendirian mengikuti rotasi.
	Game.s.things = []
	var corner := node("wall", Vector2(0, -288))
	check(Solid.arms(corner, Game.s.things) == Solid.E | Solid.W, "tembok tunggal mendatar")
	node("wall", Vector2(48, -288))
	node("wall", Vector2(0, -240), 1)
	check(Solid.arms(corner, Game.s.things) == Solid.E | Solid.S, "sudut L")
	# Gerbang (tegak atau datar) bisa dilewati.
	Game.s.things = []
	node("gate", Vector2(0, -288))
	node("wall", Vector2(-48, -288))
	node("wall", Vector2(48, -288))
	check(walk(Vector2(0, -340), Vector2.DOWN).y > -240, "gerbang tidak bisa dilewati")
	# Pemain yang telanjur di dalam benda (save lama) bisa keluar, tanpa menembus benda lain.
	Game.s.things = []
	node("house", Vector2(0, -250))
	node("stone_wall", Vector2(0, -192))
	var out := walk(Vector2(0, -245), Vector2.DOWN)
	check(out.y > -245 and out.y < -192, "keluar dari rumah lalu tertahan tembok: %s" % out)

	# Lapisan gambar mengikuti isi layar dan tidak terus bertambah.
	Game.s.things = []
	for i in 6: node("house", Vector2(-180 + i * 70, 0))
	main.player.position = Vector2(0, 90)
	main.set_process(true)
	await frames(3)
	var used: int = main.world.used
	var made: int = main.world.items.size()
	await frames(10)
	check(used >= 12 and main.world.items.size() == made, "pool lapisan: %d %d %d" % [used, made, main.world.items.size()])
	check(main.y_sort_enabled and main.world.y_sort_enabled and main.enemies.y_sort_enabled, "y-sort mati")
	print("SMOKE DEPTH OK" if fails == 0 else "SMOKE DEPTH GAGAL: %d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
