extends RefCounted
# Perpindahan antar wilayah. "main" adalah node utama.
const Areas = preload("res://scripts/areas/areas.gd")
const Raid = preload("res://scripts/defense/raid.gd")
const Sprites = preload("res://scripts/art/sprites.gd")

# at = Vector2.INF memakai titik datang dari pintu yang menghubungkan.
static func go(main, to: String, at := Vector2.INF) -> bool:
	if not Game.areas.has(to): return false
	var from := Areas.current()
	if to != from and Raid.active():
		Game.msg = "Tidak bisa pergi saat desa diserang!"
		return false
	if at == Vector2.INF:
		at = Vector2(0, 60) if to == Areas.HOME else _arrival(from, to)
	Game.s.area = to
	Areas.ensure(to)
	Game.s.visited[to] = true
	# Monster liar tidak ikut pindah.
	main.enemies.clear()
	main.combat.clear()
	main.fx.clear()
	Sprites.last.clear()
	main.fishing.cancel()
	main.world.shots = []
	main.world.build = ""
	Game.s.spawn_timer = 1.5
	main.player.position = at
	main.player.set_bounds(Areas.half())
	main.exit_armed = false
	main.fade = 1.0
	Game.msg = "Memasuki %s" % Areas.data().name
	return true

static func _arrival(from: String, to: String) -> Vector2:
	for e in Game.areas[from].exits:
		if e.to == to: return Vector2(e.arrive[0], e.arrive[1])
	# Lompatan (panel debug): pakai titik datang mana pun.
	for other in Game.areas:
		for e in Game.areas[other].exits:
			if e.to == to: return Vector2(e.arrive[0], e.arrive[1])
	return Vector2.ZERO

# Dipanggil tiap frame. Pintu aktif lagi setelah pemain keluar dari zona pintu.
static func check(main) -> void:
	var e = Areas.exit_at(main.player.position)
	if e == null:
		main.exit_armed = true
	elif main.exit_armed:
		main.exit_armed = false
		if go(main, e.to, Vector2(e.arrive[0], e.arrive[1])): main.autosave()
