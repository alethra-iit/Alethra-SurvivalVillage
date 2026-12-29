extends RefCounted
# Posisi dan ukuran tombol. "ins" = Vector4(kiri, atas, kanan, bawah) area aman.
# id: [label, x dari tepi kanan, y (positif: dari atas, negatif: dari bawah), radius]
const BTN = {"attack":["SERANG",-90,-95,60],"dodge":["HINDAR",-220,-62,44],"use":["AKSI",-205,-172,48],
	"build":["BANGUN",-85,-218,46],"craft":["TEMPA",-322,-55,40],"eat":["MAKAN",-322,-145,40],
	"bag":["TAS",-85,-312,36],"char":["KAR",-172,-312,36],"save":["SIMPAN",-240,40,34],"load":["MUAT",-160,40,34],
	"slot":["SLOT",-80,40,34],"pause":["JEDA",-400,40,34]}
const QUICK_COUNT = 4
const QUICK_SIZE = 48.0
const QUICK_GAP = 6.0

static func pos(id, view: Vector2, ins: Vector4) -> Vector2:
	var b = BTN[id]
	return Vector2(view.x - ins.z + b[1], ins.y + b[2] if b[2] > 0 else view.y - ins.w + b[2])

static func stick_base(view: Vector2, ins: Vector4) -> Vector2:
	return Vector2(ins.x + 130, view.y - ins.w - 120)

static func quick_rect(idx: int, view: Vector2, ins: Vector4) -> Rect2:
	var left_bound = stick_base(view, ins).x + 74.0
	var right_bound = pos("craft", view, ins).x - float(BTN["craft"][3]) - 8.0
	var total_w = QUICK_COUNT * QUICK_SIZE + (QUICK_COUNT - 1) * QUICK_GAP
	var start_x = (left_bound + right_bound - total_w) * 0.5
	var y = view.y - ins.w - 14.0 - QUICK_SIZE
	return Rect2(Vector2(start_x + idx * (QUICK_SIZE + QUICK_GAP), y), Vector2(QUICK_SIZE, QUICK_SIZE))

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
