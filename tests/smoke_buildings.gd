extends Node
const Save = preload("res://scripts/save.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
var fails = 0
func check(ok: bool, what: String):
    if not ok:
        fails += 1
        print("GAGAL: " + what)
func _ready():
    process_mode = Node.PROCESS_MODE_ALWAYS
    Save.dir = "user://smoke_buildings/"
    DirAccess.make_dir_recursive_absolute(Save.dir)
    var main = load("res://main.tscn").instantiate()
    add_child(main)
    await get_tree().process_frame
    main.menu.close()
    main.set_process(false)
    Game.fresh()
    main.reset()
    Game.s.things = []
    Game.s.inv = Game.base_state().inv
    Game.add("wood", 200, true)
    Game.add("stone", 100, true)
    check(BuildingSystem.begin_build(main.world, "warehouse"), "pilih gudang")
    var before = Game.count("wood")
    check(not BuildingSystem.place(main.world, Vector2(500, 0)), "lokasi di luar area ditolak")
    check(Game.count("wood") == before, "lokasi tidak valid tidak memotong bahan")
    main.world.rotate_build()
    check(main.world.build_rotation == 1, "rotasi 90 derajat")
    check(BuildingSystem.place(main.world, Vector2(80, 0)), "tempatkan gudang")
    check(Game.count("wood") == before - 30, "biaya gudang dibayar")
    var warehouse = Game.s.things[0]
    check(int(warehouse.rotation) == 1, "orientasi tersimpan pada bangunan")
    check(warehouse.under_construction and warehouse.construction_left > 0, "waktu konstruksi")
    BuildingSystem.tick(100.0)
    check(not warehouse.under_construction and Game.storage_capacity() == 700, "gudang selesai dan kapasitas naik")
    check(BuildingSystem.upgrade(warehouse), "mulai upgrade")
    BuildingSystem.tick(100.0)
    check(int(warehouse.level) == 2 and Game.storage_capacity() == 900, "upgrade menambah kapasitas")
    var old_count = Game.inventory_used()
    Game.add("wood", 10000)
    check(Game.inventory_used() <= Game.storage_capacity() and Game.count("wood") >= 0, "item baru dibatasi kapasitas")
    var preserved = Game.count("wood")
    Game.s.inv.wood = Game.storage_capacity() + 50
    check(Game.count("wood") == Game.storage_capacity() + 50, "inventaris lama overflow tidak dihapus")
    Game.s.inv.wood = preserved
    var paid_before = Game.count("wood")
    check(BuildingSystem.demolish(warehouse), "bongkar gudang")
    check(Game.count("wood") >= paid_before, "refund material diterima")
    check(Game.storage_capacity() == 500, "kapasitas gudang kembali normal")
    var migrated = Save.migrate({"version":8,"inv":{"wood":500},"things":[{"k":"house","x":0,"y":0,"hp":120,"g":0.0}]}, Game.base_state())
    check(int(migrated.version) == Save.VERSION and int(migrated.inv.wood) == 500, "migrasi v8 dan item lama terjaga")
    check(not migrated.things[0].get("under_construction", true), "bangunan lama langsung selesai")
    check(main.menu != null, "menu tetap aktif")
    print("SMOKE BUILDINGS OK" if fails == 0 else "SMOKE BUILDINGS GAGAL: %d" % fails)
    get_tree().quit(0 if fails == 0 else 1)
