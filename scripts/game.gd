extends Node
const Save = preload("res://scripts/save.gd")
const Inventory = preload("res://scripts/inventory.gd")
const ItemDB = preload("res://scripts/item_db.gd")
const NIGHT = 0.65
var monsters = _json("monsters")
var buildings = _json("buildings")
var items = _json("items")
var recipes = _json("recipes")
var s = {}
var slot = 1
var active = 0
var msg = ""
func _json(n): return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % n))
func _ready(): Save.items_db = items; fresh()
func base_state():
	return {"version":Save.VERSION,"pos":[0,60],"hp":100,"lvl":1,"xp":0,"sword":0,"day":1,"t":0.1,
		"bag":Inventory.empty_bag(),"quick":Inventory.empty_quick(),"things":[],"enemies":[],"raid_day":0,"spawn_timer":0.0,"saved_at":0}
func fresh():
	s = base_state(); msg = ""
	add("wood", 15); add("stone", 8); add("food", 3); s.quick[0] = "food"
	var r = RandomNumberGenerator.new(); r.seed = 7
	for i in 90:
		var p = Vector2(r.randf_range(-1150,1150), r.randf_range(-750,750))
		if p.length() > 300: s.things.append({"k":"tree" if p.x < 200 else "rock","x":p.x,"y":p.y,"hp":3,"g":-1.0})
func night(): return s.t > NIGHT
func max_hp(): return 100 + 12 * (int(s.lvl) - 1)
func atk(): return 10 + 2 * int(s.lvl) + 6 * int(s.sword)
func count(k: String) -> int: return Inventory.count(s.bag, k)
func add(k: String, n: int) -> int:
	if n > 0:
		var left = Inventory.add(s.bag, items, k, n, false)
		if left > 0: msg = "Tas penuh! %d %s tidak masuk" % [left, ItemDB.name_of(items, k)]
		return n - left
	elif n < 0: return -Inventory.remove(s.bag, k, -n)
	return 0
func pay(cost: Dictionary) -> bool:
	for k in cost:
		if count(str(k)) < int(cost[k]): msg = "Bahan kurang: " + ItemDB.name_of(items, str(k)); return false
	for k in cost: add(str(k), -int(cost[k]))
	return true
func craft_sword():
	var r = recipes.sword; var cost = r.cost.duplicate()
	for k in r.per_level: cost[k] += r.per_level[k] * int(s.sword)
	if pay(cost): s.sword += 1
func use_item(id: String, slot_idx: int = -1, player = null) -> bool:
	if not items.has(id) or not ItemDB.is_usable(items, id): msg = "Item tidak bisa dipakai"; return false
	if slot_idx >= 0:
		if Inventory.slot_id(s.bag[slot_idx]) != id: msg = "Item tidak ada di slot itu"; return false
	elif count(id) <= 0: msg = "Stok habis: " + ItemDB.name_of(items, id); return false
	var d = items[id]
	var heal = int(d.get("heal", 0)); var sta = int(d.get("stamina", 0)); var xp = int(d.get("xp", 0))
	var need_hp = heal > 0 and float(s.hp) < float(max_hp())
	var need_sta = sta > 0 and player != null and float(player.stamina) < 100.0
	if xp <= 0 and not need_hp and not need_sta:
		if heal > 0 and sta == 0: msg = "HP sudah penuh"
		elif sta > 0 and heal == 0: msg = "Stamina sudah penuh"
		else: msg = "HP dan stamina sudah penuh"
		return false
	if slot_idx >= 0: Inventory.remove_at(s.bag, slot_idx, 1)
	else: Inventory.remove(s.bag, id, 1)
	if heal > 0: s.hp = minf(float(max_hp()), float(s.hp) + float(heal))
	if sta > 0 and player != null: player.stamina = minf(100.0, float(player.stamina) + float(sta))
	if xp > 0: gain(xp)
	msg = "Pakai %s (%s)" % [ItemDB.name_of(items, id), ItemDB.effect_text(items, id)]
	return true
func eat(player = null) -> bool: return use_item("food", -1, player)
func gain(x):
	s.xp += x
	while s.xp >= int(s.lvl) * 50: s.xp -= int(s.lvl) * 50; s.lvl += 1; s.hp = max_hp(); msg = "Naik level!"
func population(): return s.things.filter(func(t): return t.k == "house").size()
func _write(n): s.saved_at = Time.get_unix_time_from_system(); return Save.write(n, s)
func save_game():
	var ok = _write(slot)
	if ok: active = slot
	msg = ("Tersimpan di slot %d" if ok else "Gagal menyimpan slot %d") % slot
	return ok
func autosave(): return active > 0 and _write(active)
func load_game():
	var d = Save.read(slot, base_state(), items)
	if d.is_empty():
		msg = ("Save slot %d tidak bisa dibaca" if FileAccess.file_exists(Save.path(slot)) else "Slot %d kosong") % slot
		return false
	s = d; active = slot; msg = "Slot %d dimuat" % slot; return true
