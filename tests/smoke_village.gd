extends Node
const Save = preload("res://scripts/save.gd")
const Village = preload("res://scripts/village_system.gd")
var fails := 0

func check(ok: bool, what: String) -> void:
    if not ok:
        fails += 1
        print("GAGAL: " + what)

func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    Save.dir = "user://smoke_village/"
    DirAccess.make_dir_recursive_absolute(Save.dir)
    for file in DirAccess.get_files_at(Save.dir):
        DirAccess.remove_absolute(Save.dir + file)
    var main = load("res://main.tscn").instantiate()
    add_child(main)
    await get_tree().process_frame
    main.menu.close()
    main.set_process(false)
    Game.fresh()
    main.reset()
    Game.s.things = []
    var house = main.world.Gen.node("house", Vector2(0, 0), Game.buildings.house.hp)
    house.merge({"level":1,"under_construction":false}, true)
    Game.s.things.append(house)
    Game.add("food", 100, true)
    Game.add("wood", 100, true)
    check(Village.housing_capacity() == 2, "kapasitas rumah")
    check(Village.recruit(), "rekrut penduduk")
    check(Game.s.residents.size() == 1 and Game.s.residents[0].has("name"), "nama penduduk")
    check(not Village.recruit() or Game.s.residents.size() <= 2, "batas kapasitas")
    var resident = Game.s.residents[0]
    check(Village.assign(resident, "woodcutter"), "tugaskan penebang")
    var before = Game.count("wood")
    Village.daily_update()
    check(Game.count("wood") >= before + 4, "produksi penebang harian")
    check(int(resident.happiness) > 75, "happiness naik saat kebutuhan terpenuhi")
    check(Village.assign(resident, "miner"), "ganti profesi")
    before = Game.count("stone")
    Village.daily_update()
    check(Game.count("stone") >= before + 3, "produksi penambang")
    Game.s.inv.food = 0
    var happy = int(resident.happiness)
    Village.daily_update()
    check(int(resident.happiness) < happy, "happiness turun saat lapar")
    check(Village.assign(resident, "guard"), "tugaskan penjaga")
    check(Village.PROFESSIONS.has("farmer"), "profesi petani tersedia")
    check(Game.s.residents.filter(func(r): return r.profession == "guard").size() == 1, "penjaga aktif")
    Village.add_xp(100)
    check(int(Game.s.village_level) >= 2, "village level naik dari XP")
    check(Save.write(1, Game.s), "save penduduk")
    var roundtrip = Save.read(1, Game.base_state())
    check(roundtrip.residents.size() == Game.s.residents.size() and roundtrip.residents[0].name == Game.s.residents[0].name, "penduduk tersimpan dan dimuat")
    main.menu.open_village()
    check(main.menu.screen == "village" and main.menu.village_screen != null, "layar Village Management")
    main.menu.close()
    var barracks = main.world.Gen.node("barracks", Vector2(100, 100), Game.buildings.barracks.hp)
    barracks.merge({"level":1,"under_construction":false}, true)
    Game.s.things.append(barracks)
    main.world.build = ""
    main.world.interact(Vector2(100, 130), Vector2(100, 130))
    check(main.menu.screen == "village" and main.menu.village_screen.barracks == barracks, "AKSI barak membuka Village Management")
    main.menu.close()
    check(main.world.barracks_at(Vector2(100, 90)) == barracks and main.world.barracks_at(Vector2(300, 90)).is_empty(), "ketukan barak")
    check(Save.write(2, Game.s) and Save.read(2, Game.base_state()).things.any(func(t): return t.k == "barracks"), "barak tersimpan")
    var old = {"version":9,"inv":{"wood":123456},"things":[house.duplicate(true)]}
    var migrated = Save.migrate(old, Game.base_state())
    check(int(migrated.version) == Save.VERSION and migrated.residents.is_empty(), "migrasi save v9")
    check(int(migrated.inv.wood) == 123456, "item lama overflow tidak dihapus")
    var fresh = Game.base_state()
    check(fresh.residents.is_empty() and int(fresh.village_level) == 1, "state desa baru")
    print("SMOKE VILLAGE OK" if fails == 0 else "SMOKE VILLAGE GAGAL: %d" % fails)
    get_tree().quit(0 if fails == 0 else 1)
