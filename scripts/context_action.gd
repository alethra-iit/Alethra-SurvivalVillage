extends RefCounted
# Tombol AKSI mengikuti slot yang disorot dan benda di dekat pemain.
# plan() dipakai HUD (ikon) dan main.gd (fungsi), jadi keduanya selalu sama.
# Hasil: {"item": id} (ikon dari items.png) atau {"cell": n} (hud.png), dan "run".
const Items = preload("res://scripts/inventory/items.gd")
const Farming = preload("res://scripts/farming.gd")
const Fishing = preload("res://scripts/fishing/fishing.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const HAND := 2
const HAMMER := 15  # palu saja: puing, kelola bangunan, pasang bangunan
const BITE := 6
const CHAT := 10
const WATER := 11
const REACH := 60.0

static func _cell(cell: int, run: Callable) -> Dictionary:
	return {"cell": cell, "run": run}

static func _item(id: String, run: Callable) -> Dictionary:
	return {"item": id, "run": run}

static func plan(main) -> Dictionary:
	# Memancing dan memasang bangunan yang sedang berjalan selalu didahulukan.
	if main.fishing.state != "":
		return _cell(BITE, main.use) if main.fishing.state == "bite" else _item(Game.fishing.rod, main.use)
	if main.world.building_mode(): return _cell(HAMMER, main.use)
	var sel: String = main.selected_item()
	if sel == "": return _auto(main)
	# Makanan/minuman: AKSI selalu memakannya.
	if Items.usable(sel): return _item(sel, func(): Items.use(sel, main.player))
	if Items.count(sel) <= 0 and not sel.ends_with("_seed") and sel != "fertilizer":
		return _item(sel, func(): Game.msg = "%s habis" % Game.items[sel].name)
	var found := _with_tool(main, sel)
	if not found.is_empty(): return found
	# Alat tanpa sasaran: tetap bisa bicara, membuka bangunan, dan sebagainya.
	if main.world.nearest(main.player.position, REACH) != null or main.world.npcs.nearest(main.player.position) != "":
		return _auto(main)
	return _item(sel, func(): Game.msg = "Tidak ada sasaran untuk %s di dekat sini" % Game.items[sel].name)

# Sasaran terdekat yang cocok dengan alat/benih di slot.
static func _with_tool(main, sel: String) -> Dictionary:
	var at: Vector2 = main.player.position
	if sel == Game.fishing.rod:
		return _item(sel, func(): main.fishing.start(main)) if Fishing.available(at) else {}
	var farming := sel == "hoe" or sel == "fertilizer" or sel.ends_with("_seed")
	var best = null
	var reach := REACH
	for t in main.world.Areas.things():
		var fits := false
		if farming: fits = t.k == "farm" and not t.get("ruined", false) and not t.get("under_construction", false)
		elif Game.resources.has(t.k):
			var r: Dictionary = Game.resources[t.k]
			fits = r.get("tool", "") == sel or r.get("need", "") == sel
		var d: float = at.distance_to(Vector2(t.x, t.y))
		if fits and d < reach:
			reach = d
			best = t
	if best == null: return {}
	if not farming: return _item(sel, func(): main.world.harvest(best))
	return _farm(main, best, sel)

static func _farm(main, plot: Dictionary, sel: String) -> Dictionary:
	var crop := str(plot.get("crop", ""))
	if crop != "" and float(plot.get("growth", 0.0)) >= 1.0:
		return _cell(HAND, func(): Farming.harvest(plot))
	if sel == "hoe" and crop == "" and not plot.get("soil", false):
		return _item(sel, func(): Farming.till(plot))
	if sel.ends_with("_seed") and crop == "" and plot.get("soil", false):
		return _item(sel, func(): Farming.plant(plot, sel.trim_suffix("_seed")))
	if sel == "fertilizer" and crop != "" and not plot.get("fertilized", false):
		return _item(sel, func(): Farming.fertilize(plot))
	if crop != "" and float(plot.get("water", 0.0)) <= 0.0:
		return _cell(WATER, func(): Farming.water(plot))
	return _cell(HAND, func(): main.menu.open_farm(plot))

# Tanpa slot disorot: perilaku AKSI yang lama, ikonnya menyesuaikan sasaran.
static func _auto(main) -> Dictionary:
	var at: Vector2 = main.player.position
	if main.talk_first(): return _cell(CHAT, main.use)
	var t = main.world.nearest(at, REACH)
	if t == null:
		if Fishing.available(at): return _item(Game.fishing.rod, main.use)
	elif t.get("ruined", false):
		return _cell(HAMMER, main.use)
	elif Game.resources.has(t.k):
		var r: Dictionary = Game.resources[t.k]
		var tool := str(r.get("tool", r.get("need", "")))
		if tool != "" and Items.count(tool) > 0: return _item(tool, main.use)
	elif not t.k in ["farm", "chest", "big_chest"] and Game.buildings.has(t.k) and not t.get("under_construction", false):
		if BuildingSystem.damaged(t) or Game.buildings[t.k].get("station", false): return _cell(HAMMER, main.use)
	return _cell(HAND, main.use)
