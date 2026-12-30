extends RefCounted
# Pengaturan pemain, terpisah dari save (user://settings.cfg).
const Save = preload("res://scripts/save.gd")
const INTERVALS = [30, 60, 180]  # detik
const ALPHAS = [["Tipis", 0.25], ["Normal", 0.45], ["Tebal", 0.7]]

static var interval = 60
static var alpha = 1
static var keep_on = true
static var music = 75  # persen
static var sfx = 75
static var fps = 60  # batas saat bermain
static var in_menu := false  # diisi menu: hemat daya saat permainan dijeda
const FPS_CHOICES = [60, 30]
const MENU_FPS = 30

static func file(): return Save.dir + "settings.cfg"

static func button_alpha(): return ALPHAS[alpha][1]

static func target_fps() -> int:
	return MENU_FPS if in_menu else fps

# Layar hanya dipaksa menyala selama bermain; di menu mengikuti waktu tidur ponsel.
static func apply():
	DisplayServer.screen_set_keep_on(keep_on and not in_menu)
	# Tes headless tidak dibatasi agar tetap cepat.
	if DisplayServer.get_name() != "headless": Engine.max_fps = target_fps()

static func set_in_menu(value: bool):
	in_menu = value
	apply()

static func load_file():
	var c = ConfigFile.new()
	if FileAccess.file_exists(file()) and c.load(file()) == OK:
		var i = int(c.get_value("game", "interval", 60))
		interval = i if i in INTERVALS else 60
		alpha = clampi(int(c.get_value("game", "alpha", 1)), 0, ALPHAS.size() - 1)
		keep_on = bool(c.get_value("game", "keep_on", true))
		music = clampi(int(c.get_value("audio", "music", 75)), 0, 100)
		sfx = clampi(int(c.get_value("audio", "sfx", 75)), 0, 100)
		var f = int(c.get_value("power", "fps", 60))
		fps = f if f in FPS_CHOICES else 60
	apply()

static func save_file():
	var c = ConfigFile.new()
	c.set_value("game", "interval", interval)
	c.set_value("game", "alpha", alpha)
	c.set_value("game", "keep_on", keep_on)
	c.set_value("audio", "music", music)
	c.set_value("audio", "sfx", sfx)
	c.set_value("power", "fps", fps)
	c.save(file())
	apply()

static func next_interval():
	interval = INTERVALS[(INTERVALS.find(interval) + 1) % INTERVALS.size()]
	save_file()

static func next_alpha():
	alpha = (alpha + 1) % ALPHAS.size()
	save_file()

static func toggle_keep_on():
	keep_on = not keep_on
	save_file()

static func next_music():
	music = (music / 25 + 1) % 5 * 25
	save_file()

static func next_sfx():
	sfx = (sfx / 25 + 1) % 5 * 25
	save_file()

static func next_fps():
	fps = FPS_CHOICES[(FPS_CHOICES.find(fps) + 1) % FPS_CHOICES.size()]
	save_file()
