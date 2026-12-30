extends VBoxContainer
# Layar pilih bangunan dan pengelolaan bangunan terpilih.
const W = preload("res://scripts/menu/widgets.gd")
const BuildingSystem = preload("res://scripts/building_system.gd")
const Towers = preload("res://scripts/defense/towers.gd")
var main
var mode = "build"
var building: Dictionary = {}

func _ready():
    add_theme_constant_override("separation", 6)
    refresh()

func label_line(value: String, width := 760, size := 15) -> Label:
    return W.label(value, size, width)

func button_line(value: String, action: Callable, width := 300) -> Button:
    var b = W.button(value, action)
    b.custom_minimum_size = Vector2(width, 44)
    b.add_theme_font_size_override("font_size", 15)
    return b

func refresh():
    for c in get_children():
        remove_child(c)
        c.queue_free()
    if mode == "build":
        add_child(label_line("PILIH BANGUNAN — GHOST PREVIEW MUNCUL DI DEPAN KARAKTER", 820, 18))
        var scroll = ScrollContainer.new()
        scroll.custom_minimum_size = Vector2(820, 340)
        scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
        add_child(scroll)
        var list = VBoxContainer.new()
        list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        scroll.add_child(list)
        for id in Game.buildings:
            var d = Game.buildings[id]
            var cost = ", ".join(d.cost.keys().map(func(k): return "%s %d" % [Game.items[k].name, d.cost[k]]))
            var h = HBoxContainer.new()
            h.add_child(label_line("%s\n%s · %d dtk" % [d.name, cost, int(d.get("build_time", 0))], 510, 14))
            var b = button_line("Pilih", func():
                BuildingSystem.begin_build(main.world, id)
                main.menu.close()
                main.hud.queue_redraw(), 150)
            h.add_child(b)
            list.add_child(h)
    elif building.get("ruined", false):
        var d = Game.buildings[building.k]
        add_child(label_line("PUING " + str(d.name), 800, 20))
        add_child(label_line("Hancur diserang monster. Level %d disimpan bila dibangun ulang." % int(building.get("level", 1)), 800, 15))
        var cost = BuildingSystem.rebuild_cost(building)
        var cost_text = ", ".join(cost.keys().map(func(k): return "%s %d/%d" % [Game.items[k].name, Game.count(k), cost[k]]))
        add_child(button_line("Bangun ulang (%s)" % cost_text, func():
            if BuildingSystem.rebuild(building):
                main.menu.close()
                main.hud.queue_redraw()
            else:
                refresh.call_deferred(), 420))
        add_child(label_line(Game.msg, 800, 14))
        add_child(button_line("Bersihkan puing (tanpa refund)", func():
            BuildingSystem.demolish(building)
            main.menu.close()
            main.hud.queue_redraw()
        ))
    else:
        var id = str(building.get("k", ""))
        var d = Game.buildings.get(id, {})
        add_child(label_line("KELOLA " + str(d.get("name", id)), 800, 20))
        var status = "Konstruksi: %.1f detik" % float(building.get("construction_left", 0.0)) if building.get("under_construction", false) else "Selesai"
        add_child(label_line("Level %d · HP %.0f · %s · Rotasi %d°" % [int(building.get("level", 1)), float(building.get("hp", d.get("hp", 0))), status, int(building.get("rotation", 0)) * 90], 800, 15))
        if d.has("attack"):
            var s = Towers.stats(building)
            add_child(label_line("Kerusakan %d · jangkauan %d · jeda %.1f dtk" % [s.dmg, s.range, s.cd], 800, 14))
        if not building.get("under_construction", false):
            if float(building.get("hp", d.get("hp", 0))) < float(d.get("hp", 0)) * int(building.get("level", 1)):
                var repair = button_line("Perbaiki bangunan", func():
                    if Game.pay(Game.recipes.repair.cost):
                        building["hp"] = minf(float(d.hp) * int(building.get("level", 1)), float(building.hp) + float(Game.recipes.repair.hp))
                    refresh.call_deferred()
                )
                add_child(repair)
            if d.get("station", false):
                var use_station = button_line("Gunakan " + str(d.name), func():
                    main.menu.open_crafting(str(building.k))
                )
                add_child(use_station)
            var level = int(building.get("level", 1))
            var max_level = int(d.get("max_level", 1))
            var cost: Dictionary = d.get("upgrade_cost", {})
            var cost_text = ", ".join(cost.keys().map(func(k): return "%s %d" % [Game.items[k].name, cost[k]]))
            var up = button_line("Upgrade ke Lv %d (%s)" % [level + 1, cost_text], func():
                BuildingSystem.upgrade(building)
                refresh.call_deferred()
            )
            up.disabled = level >= max_level
            add_child(up)
        else:
            add_child(label_line("Tunggu konstruksi selesai sebelum upgrade.", 800, 14))
        var remove = button_line("Bongkar (refund 50%)", func():
            BuildingSystem.demolish(building)
            main.menu.close()
            main.hud.queue_redraw()
        )
        add_child(remove)
    var close = button_line("Batal / Tutup", func():
        if mode == "build": main.world.build = ""
        main.menu.close()
    )
    close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    add_child(close)
