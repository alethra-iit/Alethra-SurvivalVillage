extends RefCounted
# Memancing: lempar (AKSI), tunggu tanda "!", lalu tekan AKSI sebelum waktunya habis.
# Ikan sulit butuh beberapa tarikan. Data: data/fishing.json. Keadaan tidak disimpan.
const Areas = preload("res://scripts/areas/areas.gd")
const Calendar = preload("res://scripts/time/calendar.gd")
const Weather = preload("res://scripts/time/weather.gd")

var state := ""  # "", "wait", "bite"
var timer := 0.0
var pulls := 0
var fish := ""
var bobber := Vector2.ZERO
var origin := Vector2.ZERO
var hp := 0.0

func cancel(why := "") -> void:
	if state != "" and why != "": Game.msg = why
	state = ""

# Ada air dalam jangkauan?
static func available(p: Vector2) -> bool:
	return Areas.water_near(p, float(Game.fishing.reach)) != Vector2.INF

static func weight(id: String) -> float:
	var d: Dictionary = Game.fishing.fish[id]
	var w := float(d.weight)
	w *= float(d.get("season", {}).get(Calendar.season().id, 1.0))
	w *= float(d.get("night" if Game.night() else "day", 1.0))
	if Weather.raining(): w *= float(d.get("rain", 1.0))
	if d.get("rare", false): w *= 1.0 + Game.Gear.bonus("drop")
	return w

static func pick(roll: float) -> String:
	var total := 0.0
	for id in Game.fishing.fish: total += weight(id)
	var left := roll * total
	for id in Game.fishing.fish:
		var w := weight(id)
		if w <= 0.0: continue
		left -= w
		if left < 0: return id
	return Game.fishing.fish.keys()[0]

func press(main) -> void:
	match state:
		"": start(main)
		"wait": cancel("Terlalu cepat, ikan kabur. Tunggu tanda !")
		"bite": pull()

func start(main) -> bool:
	var at := Areas.water_near(main.player.position, float(Game.fishing.reach))
	if at == Vector2.INF: return false
	if Game.count(Game.fishing.rod) <= 0:
		Game.msg = "Butuh Joran (buat di Workbench atau beli di toko)"
		return false
	if Game.inventory_used() >= Game.storage_capacity():
		Game.msg = "Gudang penuh; kosongkan ruang sebelum memancing"
		return false
	bobber = main.player.position + (at - main.player.position) * 1.5
	if not Areas.in_water(bobber): bobber = at
	main.player.face = main.player.position.direction_to(bobber)
	origin = main.player.position
	hp = float(Game.s.hp)
	fish = pick(randf())
	pulls = int(Game.fishing.fish[fish].pulls)
	_wait()
	Game.msg = "Kail dilempar. Tunggu tanda !"
	return true

func _wait() -> void:
	state = "wait"
	timer = randf_range(float(Game.fishing.wait[0]), float(Game.fishing.wait[1]))
	if Weather.raining(): timer *= float(Game.fishing.rain_wait)

func bite() -> void:
	state = "bite"
	timer = float(Game.fishing.fish[fish].window)
	Game.msg = "Ikan menggigit! Tekan TARIK!"

func pull() -> void:
	pulls -= 1
	if pulls > 0:
		_wait()
		timer *= 0.4
		Game.msg = "Tarikan bagus! Masih melawan..."
		return
	state = ""
	var added: int = Game.add(fish, 1)
	if added <= 0: return
	Game.gain(int(Game.fishing.fish[fish].xp))
	Game.msg = "Dapat %s!" % Game.items[fish].name

func tick(delta: float, main) -> void:
	if state == "": return
	if main.player.position.distance_to(origin) > 6.0:
		cancel("Memancing batal karena bergerak")
		return
	if float(Game.s.hp) < hp - 0.5:
		cancel("Kamu diserang! Memancing batal")
		return
	hp = float(Game.s.hp)
	timer -= delta
	if timer > 0: return
	if state == "wait": bite()
	else: cancel("Terlambat, ikan lepas")
