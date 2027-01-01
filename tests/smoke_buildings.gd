extends Node
const Save = preload("res://scripts/save.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
var fails = 0
func check(ok: bool, what: String):
    if not ok:
        fails += 1
        print("GAGAL: " + what)
func _ready():
    # Tiap bangunan punya gambar puing sendiri.
    var ruins = load("res://scripts/world/ruins.gd")
    for k in Game.buildings:
        if ruins.cell({"k":k, "x":0.0, "y":0.0}, []) < 0: push_error("puing belum digambar: " + k)
    var line := [{"k":"wall", "x":0.0, "y":0.0, "ruined":true}, {"k":"wall", "x":0.0, "y":48.0, "ruined":true}]
    if ruins.cell(line[0], line) != ruins.CELLS.find("wall_v"): push_error("puing tembok tegak salah")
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
    check(BuildingSystem.place(main.world, Vector2(150, 0)), "tempatkan gudang")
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
    main.menu.open_build_menu()
    await get_tree().process_frame
    var picker = main.menu.build_picker
    check(picker.cells.size() == Game.buildings.size(), "semua bangunan ada di popup")
    var view: Vector2 = picker.get_viewport_rect().size
    check(picker.get_global_rect().size.x <= view.x and picker.get_global_rect().size.y <= view.y, "popup muat di layar: %s / %s" % [picker.get_global_rect().size, view])
    picker.scroll.scroll_vertical = 9999
    await get_tree().process_frame
    check(picker.scroll.scroll_vertical > 0, "daftar bangunan bisa digulir ke bawah")
    for id in Game.buildings:
        var cost: Dictionary = Game.buildings[id].cost
        var enough = cost.keys().all(func(k): return Game.count(k) >= int(cost[k]))
        check((picker.cells[id].modulate == Color.WHITE) == enough, "redup sesuai bahan: " + id)
    picker.cells.house.pressed.emit()
    check(main.world.selected_build_id() == "house" and not main.menu.visible, "ketuk kotak memilih bangunan")
    main.menu.open_build_menu()
    main.menu.build_picker.cancel()
    check(main.world.selected_build_id() == "" and not main.menu.visible, "batal popup")
    BuildingSystem.begin_build(main.world, "house")
    check(main.ContextAction.plan(main).cell == 15, "AKSI berikon palu saat membangun")
    main.act("build")
    check(main.world.selected_build_id() == "" and not main.menu.visible, "tombol X membatalkan")
    main.act("build")
    print("SMOKE BUILDINGS OK" if fails == 0 else "SMOKE BUILDINGS GAGAL: %d" % fails)
    get_tree().quit(0 if fails == 0 else 1)
