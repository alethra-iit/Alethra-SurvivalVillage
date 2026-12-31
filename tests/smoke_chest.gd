extends Node
const Chest = preload("res://scripts/chest.gd")
const B = preload("res://scripts/building_system.gd")
const Save = preload("res://scripts/save.gd")
var bad := 0
func check(ok: bool, what: String):
	if not ok:
		bad += 1
		printerr("GAGAL: " + what)

func _ready():
	Save.dir = "user://smoke_chest/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	var chests = Game.s.things.filter(func(t): return t.k == "chest")
	check(chests.size() == 2, "peti desa")
	var t: Dictionary = chests[0]
	Game.s.inv.wood = 30
	Chest.deposit(t, "wood")
	check(Game.count("wood") == 0 and not t.store.is_empty(), "simpan")
	check(not B.demolish(t), "peti berisi tidak boleh dibongkar")
	main.menu.open_chest(t)
	await get_tree().create_timer(0.4).timeout
	var ui = main.menu.chest_screen
	check(Chest.opened != null and ui.buttons.has("slot15"), "popup 4x4")
	ui.buttons.slot0.pressed.emit()
	await get_tree().process_frame
	ui.buttons.sort.pressed.emit()
	await get_tree().process_frame
	ui.buttons.slot0.pressed.emit()
	await get_tree().process_frame
	ui.buttons.take.pressed.emit()
	await get_tree().process_frame
	check(Game.count("wood") > 0, "pindah ke tas")
	ui.buttons.close.pressed.emit()
	check(Chest.opened == null, "tutup")
	Chest.put(t, "stone", 3)
	var moved = Save.migrate(JSON.parse_string(JSON.stringify(Game.s)), Game.base_state())
	check(moved.things.any(func(x): return x.k == "chest" and not x.get("store", []).is_empty()), "isi tersimpan")
	var big := {"k":"big_chest", "x":0.0, "y":200.0, "hp":140, "store":[]}
	Game.s.things.append(big)
	main.menu.open_chest(big)
	await get_tree().process_frame
	check(main.menu.chest_screen.buttons.has("slot35"), "popup 6x6")
	main.menu.close()
	Game.s.inv.wood = 120
	main.menu.open_bag()
	await get_tree().process_frame
	var bag = main.menu.box.get_children().filter(func(n): return n.get("cells") != null)[0]
	bag.selected = "wood"
	bag.selected_n = 99
	bag.do_trash()
	check(Game.count("wood") == 21, "hapus satu kotak")
	await get_tree().process_frame
	check(bag.buttons.has("trash") and bag.buttons.has("move"), "tombol tas")
	main.menu.open_transfer("wood")
	await get_tree().process_frame
	check(main.menu.chest_screen.via_bag, "layar pindah")
	main.menu.chest_screen.buttons.put.pressed.emit()
	check(Game.count("wood") == 0, "simpan dari tas")
	main.menu.close()
	Game.s.inv.wood = 10
	Game.s.inv.stone = 5
	big.store = []
	main.menu.open_chest(big)
	await get_tree().process_frame
	var multi = main.menu.chest_screen
	multi.picked = [0, 1, 2]
	multi.refresh()
	multi.buttons.put.pressed.emit()
	check(big.store.size() == 3 and Game.count("wood") == 0 and Game.count("stone") == 0, "simpan banyak")
	await get_tree().process_frame
	multi.selected = [0, 1]
	multi.refresh()
	multi.buttons.take.pressed.emit()
	check(big.store.size() == 1, "ambil banyak")
	main.menu.close()
	print("SMOKE CHEST OK" if bad == 0 else "SMOKE CHEST GAGAL")
	get_tree().quit(bad)
