extends RefCounted
# Penampilan pemain yang dipilih di layar Buat Karakter. Disimpan di Game.s.hero
# sebagai nomor pilihan; aset berlapis dibuat tools/make_hero.py.
const NAME_MAX := 12
const DEFAULT_NAME := "Petualang"
# Urutan harus sama dengan STYLES di tools/make_hero.py; "Botak" tanpa lapisan.
const STYLES := ["Pendek", "Jabrik", "Panjang", "Kuncir", "Cepol", "Botak"]
const COLORS := {
	"skin": ["f4c494", "ffdcb8", "d99e6c", "ad7248", "7c4e32"],
	"hair": ["70441f", "2e2a30", "e8c05a", "b5482a", "9a9690", "eee8da", "3f66b8", "d9659c"],
	"shirt": ["3f7ae0", "d9483b", "3f9e55", "e8b83a", "8a55c4", "2fa8a0", "e8e4da", "4a4650"],
	"pants": ["705840", "3a3640", "3d5478", "56683a", "8a3d3a", "a89a80"]}
const ROWS := {"skin":"Kulit", "hair":"Rambut", "shirt":"Baju", "pants":"Celana"}
const NAMES := ["Arga", "Bima", "Citra", "Dewi", "Eka", "Fajar", "Galih", "Intan", "Jaka", "Kirana",
	"Laras", "Made", "Nara", "Putri", "Raka", "Sari", "Tara", "Wira", "Yudha", "Ayu"]

static func blank() -> Dictionary:
	return {"name":"", "style":0, "skin":0, "hair":0, "shirt":0, "pants":0}

static func color(look: Dictionary, part: String) -> Color:
	return Color(COLORS[part][int(look.get(part, 0))])

static func title(look: Dictionary) -> String:
	var n := str(look.get("name", ""))
	return n if n != "" else DEFAULT_NAME

static func random(keep_name := "") -> Dictionary:
	var look := blank()
	look.name = keep_name
	look.style = randi() % STYLES.size()
	for part in COLORS: look[part] = randi() % COLORS[part].size()
	return look

# Perbaiki nilai dari save: hilang, di luar rentang, atau bertipe salah.
static func clean(d: Dictionary) -> void:
	var raw = d.get("hero")
	var look := blank()
	if raw is Dictionary:
		if raw.get("name") is String: look.name = raw.name.strip_edges().left(NAME_MAX)
		for part in ["style"] + COLORS.keys():
			var v = raw.get(part)
			var size: int = STYLES.size() if part == "style" else COLORS[part].size()
			if v is float or v is int: look[part] = clampi(int(v), 0, size - 1)
	d.hero = look
