extends RefCounted
# Halaman "Cek" di panel debug: memeriksa gambar, efek, perbaikan, dan hemat daya.
const Settings = preload("res://scripts/settings.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const ACTIONS = [["c_back","< Umum"],["c_buildings","Pajang Bangunan"],["c_mons","Pajang Monster"],["c_kill","Bunuh Terdekat"],
	["c_farm","Ladang Rusak"],["c_fps","Ganti Batas FPS"],["c_stats","Info Kinerja"],["c_license","Buka Lisensi"]]

static func stats() -> String:
	return "Batas %d  Draw %d  VRAM %.1f MB" % [Settings.target_fps(),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0]

static func _add(main, kind: String, at: Vector2) -> Dictionary:
	var t: Dictionary = main.world.Gen.node(kind, at, Game.buildings[kind].hp)
	t.merge({"level":1, "paid":{}, "rotation":0, "under_construction":false, "construction_left":0.0}, true)
	Game.s.things.append(t)
	return t

static func run(panel, id: String) -> void:
	var main = panel.main
	match id:
		"c_back": panel.page = 0
		"c_buildings":
			# Satu dari tiap jenis, dua baris di atas pemain. Yang tidak muat dilewati.
			var i := 0
			var added := 0
			for kind in Game.buildings:
				var at: Vector2 = BuildingSystem.snap(kind, main.player.position + Vector2(-240 + (i % 7) * 80, -110 - (i / 7) * 80))
				i += 1
				if main.world.can_place(at, kind):
					_add(main, kind, at)
					added += 1
			Game.msg = "%d dari %d jenis bangunan dipajang" % [added, Game.buildings.size()]
		"c_mons":
			var i := 0
			for kind in Game.monsters:
				if Game.monsters[kind].has("boss"): continue
				main.enemies.spawn(kind, main.player.position + Vector2(-210 + i * 70, 130), false)
				i += 1
		"c_kill":
			var best = null
			for e in main.enemies.alive():
				if best == null or e.position.distance_to(main.player.position) < best.position.distance_to(main.player.position): best = e
			if best == null: Game.msg = "Tidak ada monster"
			else: best.hurt(best.max_hp)
		"c_farm":
			var farm := _add(main, "farm", main.player.position + Vector2(0, -50))
			farm.hp = 5.0
			Game.add("wood", 20, true)
			Game.msg = "Ladang rusak dibuat; tekan AKSI"
		"c_fps":
			Settings.next_fps()
			Game.msg = "Batas FPS: %d" % Settings.fps
		"c_stats":
			panel.fps = not panel.fps
			Game.msg = "Angka kinerja " + ("tampil di kanan atas" if panel.fps else "disembunyikan")
		"c_license":
			panel.open = false
			panel.queue_redraw()
			main.menu.open_pause()
			preload("res://scripts/menu/licenses.gd").open(main.menu)
