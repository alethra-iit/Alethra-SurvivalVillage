extends RefCounted
# Logika pembangunan dipisah dari world agar mudah diuji dan dirawat.
const Gen = preload("res://scripts/world/gen.gd")
const Solid = preload("res://scripts/world/solid.gd")
const REFUND_RATE = 0.5

static func begin_build(world, id: String) -> bool:
    if not Game.buildings.has(id): return false
    world.build = id
    world.build_rotation = 0
    Game.msg = "Pilih lokasi %s, lalu tekan AKSI" % Game.buildings[id].name
    return true

# Titik pasang dari posisi pemain dan titik di depannya. Bangunan besar diletakkan lebih jauh
# supaya alasnya tidak menimpa pemain.
static func target(id: String, from: Vector2, front: Vector2) -> Vector2:
    if not Solid.BIG_ART.has(id) or from.is_equal_approx(front): return front
    var face = (front - from).normalized()
    var out = Vector2.ZERO
    if absf(face.x) > 0.3: out.x = signf(face.x) * 92.0
    if face.y > 0.3: out.y = 70.0
    elif face.y < -0.3: out.y = -56.0
    return from + out

static func place(world, at: Vector2) -> bool:
    var id = world.selected_build_id()
    if id == "": return false
    at = snap(id, at)
    if not world.moving.is_empty(): return world.finish_move(at)
    if not world.can_place(at, id):
        Game.msg = "Lokasi tidak valid: menimpa atau terlalu dekat benda lain"
        return false
    var data = Game.buildings[id]
    if not Game.pay(data.cost): return false
    var node = Gen.node(id, at, data.hp)
    node.merge({
        "level":1, "paid":data.cost.duplicate(true), "rotation":world.build_rotation,
        "under_construction":true, "construction_left":float(data.get("build_time", 0.0))
    }, true)
    Game.s.things.append(node)
    world.build = ""
    Game.msg = "%s mulai dibangun" % data.name
    return true

# Tembok dan gerbang menempel ke kisi 48 piksel agar bisa disusun rapat.
const GRID = 48.0

static func is_segment(id: String) -> bool:
    return Game.buildings.get(id, {}).get("segment", false)

static func snap(id: String, at: Vector2) -> Vector2:
    return at.snapped(Vector2(GRID, GRID)) if is_segment(id) else at

# Bangunan yang selesai dan tidak hancur.
static func working(building: Dictionary) -> bool:
    return not building.get("under_construction", false) and not building.get("ruined", false)

static func max_hp(building: Dictionary) -> float:
    return float(Game.buildings[building.k].hp) * int(building.get("level", 1))

# Waktu serangan terakhir per posisi bangunan; sengaja tidak ikut disimpan.
static var hit_at := {}

static func under_attack(building: Dictionary) -> bool:
    return Time.get_ticks_msec() - int(hit_at.get(Vector2(building.x, building.y), -100000)) < 4000

# Mengembalikan true bila serangan ini membuat bangunan hancur menjadi puing.
static func damage(building: Dictionary, amount: float) -> bool:
    if building.get("ruined", false): return false
    building["hp"] = maxf(0.0, float(building.hp) - amount)
    if amount > 0: hit_at[Vector2(building.x, building.y)] = Time.get_ticks_msec()
    if building.hp > 0: return false
    building["ruined"] = true
    building["under_construction"] = false
    building["construction_left"] = 0.0
    building.erase("upgrade_pending")
    building.erase("pending_paid")
    if building.k == "farm":
        building.merge({"soil":false,"crop":"","growth":0.0,"water":0.0,"fertilized":false}, true)
    Game.msg = "%s hancur!" % Game.buildings[building.k].name
    return true

static func damaged(building: Dictionary) -> bool:
    return not building.get("ruined", false) and float(building.hp) < max_hp(building)

# Satu aturan perbaikan untuk AKSI, layar Kelola, dan layar Ladang.
static func repair(building: Dictionary) -> bool:
    if not damaged(building) or building.get("under_construction", false): return false
    if not Game.pay(Game.recipes.repair.cost): return false
    var amount = float(Game.recipes.repair.hp) * (1.0 + Game.Gear.bonus("repair"))
    building["hp"] = minf(max_hp(building), float(building.hp) + amount)
    Game.msg = "%s diperbaiki" % Game.buildings[building.k].name
    return true

# Membangun ulang puing: setengah biaya awal, dibulatkan ke atas.
static func rebuild_cost(building: Dictionary) -> Dictionary:
    var cost: Dictionary = Game.buildings[building.k].cost
    var out = {}
    for id in cost: out[id] = ceili(float(cost[id]) * 0.5)
    return out

static func rebuild(building: Dictionary) -> bool:
    if not building.get("ruined", false) or not Game.pay(rebuild_cost(building)): return false
    var data = Game.buildings[building.k]
    building.erase("ruined")
    building["hp"] = max_hp(building)
    building["under_construction"] = true
    building["construction_left"] = float(data.get("build_time", 0.0))
    Game.msg = "%s mulai dibangun ulang" % data.name
    return true

static func upgrade(building: Dictionary) -> bool:
    var id = str(building.get("k", ""))
    if not Game.buildings.has(id): return false
    var data = Game.buildings[id]
    var level = int(building.get("level", 1))
    if building.get("ruined", false):
        Game.msg = "Bangun ulang puing terlebih dahulu"
        return false
    if building.get("under_construction", false):
        Game.msg = "Bangunan masih dalam konstruksi"
        return false
    if level >= int(data.get("max_level", 1)):
        Game.msg = "Level bangunan sudah maksimal"
        return false
    var cost: Dictionary = data.get("upgrade_cost", {})
    if not Game.pay(cost): return false
    building["pending_paid"] = cost.duplicate(true)
    building["under_construction"] = true
    building["upgrade_pending"] = true
    building["construction_left"] = float(data.get("upgrade_time", 0.0))
    Game.msg = "Upgrade %s ke Lv %d dimulai" % [data.name, level + 1]
    return true

static func demolish(building: Dictionary) -> bool:
    if not Game.s.things.has(building): return false
    if not building.get("store", []).is_empty():
        Game.msg = "Peti masih berisi barang; kosongkan dulu"
        return false
    var paid: Dictionary = building.get("paid", {}).duplicate(true)
    var pending: Dictionary = building.get("pending_paid", {})
    var refund = {}
    if building.get("ruined", false):
        Game.s.things.erase(building)
        Game.msg = "Puing dibersihkan"
        return true
    for id in paid: refund[id] = int(floor(float(paid[id]) * REFUND_RATE))
    for id in pending: refund[id] = int(refund.get(id, 0)) + int(floor(float(pending[id]) * REFUND_RATE))
    Game.s.things.erase(building)
    for id in refund:
        if int(refund[id]) > 0: Game.add(id, int(refund[id]), true)
    Game.msg = "Bangunan dibongkar; 50% bahan dikembalikan"
    return true

static func tick(delta: float) -> void:
    var speed = 1.0 + Game.Gear.bonus("build_speed")
    for building in Game.s.things:
        if not building.get("under_construction", false): continue
        building["construction_left"] = maxf(0.0, float(building.get("construction_left", 0.0)) - delta * speed)
        if float(building.construction_left) > 0.0: continue
        var id = str(building.k)
        var data = Game.buildings.get(id, {})
        if building.get("upgrade_pending", false):
            building["level"] = int(building.get("level", 1)) + 1
            building["hp"] = minf(float(data.hp) * float(building.level), float(building.hp) + float(data.hp))
            var paid: Dictionary = building.get("paid", {})
            var pending: Dictionary = building.get("pending_paid", {})
            for k in pending: paid[k] = int(paid.get(k, 0)) + int(pending[k])
            building["paid"] = paid
            building.erase("pending_paid")
            building.erase("upgrade_pending")
            Game.msg = "%s berhasil di-upgrade ke Lv %d" % [data.name, building.level]
        else:
            Game.msg = "%s selesai dibangun" % data.get("name", id)
        building["under_construction"] = false
        building["construction_left"] = 0.0

static func capacity() -> int:
    var total = 500
    for building in Game.s.things:
        if not working(building): continue
        var data = Game.buildings.get(str(building.get("k", "")), {})
        total += int(data.get("storage_capacity", 0)) * int(building.get("level", 1))
    return total
