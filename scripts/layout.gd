extends RefCounted
# Posisi dan ukuran tombol kotak. "ins" = Vector4(kiri, atas, kanan, bawah) area aman.
# id: [label, x tengah dari tepi kanan, y tengah (positif: dari atas, negatif: dari bawah), lebar, tinggi]
# Pojok kanan atas: peta; menu 2 baris di kirinya. Kiri atas: KARAKTER. Kanan bawah: aksi 3 kolom.
const BTN = {
	"pause":["JEDA",-186,30,76,40], "calendar":["JAM",-268,30,76,40],
	# TAS menempel di kiri quick slot pertama; posisinya dihitung di pos().
	"bag":["TAS",0,0,54,54], # KARAKTER mengisi setengah kiri bekas kotak peta (tegak); posisinya dihitung di pos().
	"char":["KARAKTER",0,0,66,106],
	"village":["DESA",-186,76,76,40], "quests":["MISI",-268,76,76,40], "recipes":["RESEP",-350,76,76,40],
	"attack":["SERANG",-56,-76,96,136], "dodge":["HINDAR",-160,-40,96,64], "use":["AKSI",-160,-112,96,64],
	"build":["BANGUN",-56,-184,96,64], "rotate":["PUTAR",-160,-184,96,64],
	"sleep":["TIDUR",-264,-184,96,64]}
# Tombol panel debug, di kolom kosong baris atas.
const DEBUG_BTN = [-350,30,76,40]
const QUICK_N = 4
const WEAPON_SLOT = 4  # posisi slot senjata, di kanan quick slot terakhir
const QUICK_R = 27

# Minimap (juga tombol peta dunia).
static func map_rect(view: Vector2, ins: Vector4) -> Rect2:
	return Rect2(view.x - ins.z - 140, ins.y + 8, 132, 106)

# Baris bawah di antara joystick dan tombol aksi: TAS (i=-1), quick slot 0..3, senjata (i=4).
static func quick_pos(i: int, view: Vector2, ins: Vector4) -> Vector2:
	var mid = (ins.x + 200 + view.x - ins.z - 216) / 2
	return Vector2(mid + (i - 1.5) * 58, view.y - ins.w - 36)

# Ability: baris tepat di atas quick slot.
static func ability_pos(i: int, view: Vector2, ins: Vector4) -> Vector2:
	return quick_pos(i, view, ins) - Vector2(0, 60)

static func pos(id, view: Vector2, ins: Vector4) -> Vector2:
	if id == "bag": return quick_pos(-1, view, ins)
	if id == "char": return Vector2(ins.x + 8 + 33, ins.y + 8 + 53)
	var b = BTN[id]
	return Vector2(view.x - ins.z + b[1], ins.y + b[2] if b[2] > 0 else view.y - ins.w + b[2])

static func rect(id, view: Vector2, ins: Vector4) -> Rect2:
	var size := Vector2(BTN[id][3], BTN[id][4])
	return Rect2(pos(id, view, ins) - size / 2, size)

static func square(center: Vector2, half: float) -> Rect2:
	return Rect2(center - Vector2(half, half), Vector2(half, half) * 2)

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
