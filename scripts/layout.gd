extends RefCounted
# Posisi dan ukuran tombol. "ins" = Vector4(kiri, atas, kanan, bawah) area aman.
# id: [label, x dari tepi kanan, y (positif: dari atas, negatif: dari bawah), radius]
const BTN = {"attack":["SERANG",-90,-95,60],"dodge":["HINDAR",-220,-62,44],"use":["AKSI",-205,-172,48],
	"build":["BANGUN",-85,-218,46],"rotate":["PUTAR",-180,-290,36],"craft":["TEMPA",-322,-55,40],"eat":["MAKAN",-322,-145,40],
	"save":["SIMPAN",-240,40,34],"load":["MUAT",-160,40,34],"slot":["SLOT",-80,40,34],
	"pause":["JEDA",-400,40,34],"bag":["TAS",-80,118,36],
	"char":["KARAKTER",-170,118,40],"recipes":["RESEP",-262,118,36],"village":["DESA",-400,118,36],
	"quests":["MISI",-331,118,28],"talk":["BICARA",-300,-240,38],
	"skills":["SKILL",-480,40,34],
	"calendar":["JAM",-70,190,26],"sleep":["TIDUR",-420,-214,38]}
const QUICK_N = 4
const QUICK_R = 27

# Minimap (juga tombol peta dunia).
static func map_rect(view: Vector2, ins: Vector4) -> Rect2:
	return Rect2(view.x - ins.z - 456, ins.y + 156, 120, 76)

# Quick slot: baris bawah di antara joystick dan tombol TEMPA.
static func quick_pos(i: int, view: Vector2, ins: Vector4) -> Vector2:
	var mid = (ins.x + 200 + view.x - ins.z - 366) / 2
	return Vector2(mid + (i - 1.5) * 58, view.y - ins.w - 36)

# Ability: baris tepat di atas quick slot.
static func ability_pos(i: int, view: Vector2, ins: Vector4) -> Vector2:
	return quick_pos(i, view, ins) - Vector2(0, 60)

static func pos(id, view: Vector2, ins: Vector4) -> Vector2:
	var b = BTN[id]
	return Vector2(view.x - ins.z + b[1], ins.y + b[2] if b[2] > 0 else view.y - ins.w + b[2])

static func stick_base(view: Vector2, ins: Vector4) -> Vector2:
	return Vector2(ins.x + 130, view.y - ins.w - 120)

# Ubah area aman (piksel layar) ke satuan viewport. Dibatasi 15% agar data aneh aman.
static func insets(safe: Rect2, win: Vector2, view: Vector2) -> Vector4:
	if win.x <= 0 or win.y <= 0 or safe.size.x <= 0: return Vector4.ZERO
	var k = view / win
	return Vector4(
		clampf(safe.position.x * k.x, 0, view.x * 0.15), clampf(safe.position.y * k.y, 0, view.y * 0.15),
		clampf((win.x - safe.end.x) * k.x, 0, view.x * 0.15), clampf((win.y - safe.end.y) * k.y, 0, view.y * 0.15))

static func current_insets(view: Vector2) -> Vector4:
	if not OS.has_feature("mobile"): return Vector4.ZERO
	return insets(Rect2(DisplayServer.get_display_safe_area()), Vector2(DisplayServer.window_get_size()), view)
