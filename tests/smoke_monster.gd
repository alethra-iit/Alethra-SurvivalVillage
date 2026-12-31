extends Node
# Tes tabrakan monster: pohon/batu menahan, jalur memutar, kelelawar lewat, saling dorong.
const Nav = preload("res://scripts/enemies/nav.gd")
const Solid = preload("res://scripts/world/solid.gd")
var fails := 0
var main

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("GAGAL: " + what)

# Berjalan dari kiri ke kanan melewati barisan benda; mengembalikan jumlah tumpang tindih.
func cross(kind: String, obstacle: String) -> Array:
	Game.fresh(); main.reset(); main.menu.close()
	Game.s.depleted = []
	Game.s.things = []
	for y in [-48, -24, 0, 24, 48]:
		Game.s.things.append(main.world.Gen.node(obstacle, Vector2(600, y), 3))
	Nav.area = ""
	var e = main.enemies.spawn(kind, Vector2(500, 0), false)
	var inside := 0
	var frames := 0
	while e.position.distance_to(Vector2(700, 0)) > 6 and frames < 900:
		e.walk(Vector2(700, 0), 2.0, main.world, false)
		if Game.s.things.any(func(t): return Solid.hits(t, Solid.body(e.position), Game.s.things)): inside += 1
		frames += 1
	return [frames < 900, inside, frames]

func _ready():
	main = load("res://main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	for obstacle in ["tree", "rock", "ancient_tree"]:
		var r := cross("goblin", obstacle)
		check(r[0] and r[1] == 0, "goblin memutari %s %s" % [obstacle, r])
		var b := cross("bat", obstacle)
		check(b[0] and b[1] > 0, "kelelawar melewati %s %s" % [obstacle, b])
		check(r[2] > b[2], "jalur memutar lebih panjang " + obstacle)
	Game.s.things = []
	main.enemies.clear()
	# Tebasan goblin hanya mengenai busur di depannya.
	var g = main.enemies.spawn("goblin", Vector2(600, 0), false)
	g.aim = Vector2.RIGHT
	check(g.in_reach(g.position + Vector2(30, 0)), "tebasan kena di depan")
	check(g.in_reach(g.position + Vector2(20, 20)), "tebasan kena serong")
	check(not g.in_reach(g.position + Vector2(-30, 0)), "tebasan luput di belakang")
	check(not g.in_reach(g.position + Vector2(0, 30)), "tebasan luput di samping")
	check(not g.in_reach(g.position + Vector2(40, 0)), "tebasan luput di luar jangkauan")
	main.enemies.clear()
	var a = main.enemies.spawn("goblin", Vector2(500, 0), false)
	var c = main.enemies.spawn("orc", Vector2(500, 0), false)
	for i in 120: main.enemies.separate(1.0 / 60.0)
	check(a.position.distance_to(c.position) > 25, "saling dorong")
	Nav.area = ""
	Game.s.things = [main.world.Gen.node("rock", Vector2(800, 0), 3)]
	a.position = Vector2(700, 0)
	a.home = Vector2(900, 0)
	a.state = "return"
	for i in 900: a.tick(1.0 / 60.0, main.player, main.world)
	check(a.position.distance_to(a.home) < 90, "pulang memutari batu")
	# Animasi serang: semua monster punya 10 frame; monster tanpa "arc" memicu frame pukul.
	for kind in Game.monsters:
		var tex: Texture2D = load("res://assets/sprites/mon_%s.png" % kind)
		check(tex.get_width() * 8 == tex.get_height() * 10, "10 frame " + kind)
		if Game.monsters[kind].has("arc"): continue
		Game.s.things = []
		main.enemies.clear()
		var m = main.enemies.spawn(kind, main.player.position + Vector2(20, 0), false)
		m.state = "attack"
		m.windup = 0.01
		m.tick(0.02, main.player, main.world)
		check(m.lunge > 0.0 and m.swing == 0.0, "frame pukul " + kind)
		check(m.Art._strike_frame(m, [0, 0])[1] == 7, "mulai frame 7 " + kind)
	print("SMOKE MONSTER OK" if fails == 0 else "SMOKE MONSTER GAGAL")
	get_tree().quit(1 if fails else 0)
