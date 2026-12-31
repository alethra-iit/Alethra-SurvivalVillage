# Efek serangan pemain, satu gaya per senjata. Senjata dan tangannya ada di sprite
# (tools/make_weapons.py). art: nama sheet senjata; t: 0..1 selama serangan, 1 = diam.
# Damage jarak dekat terjadi saat tombol ditekan, jadi efeknya paling terang di awal.
# Busur berbeda: efeknya baru muncul saat panah lepas.

const Sprites = preload("res://scripts/art/sprites.gd")
const C := Vector2(0, -6)  # pusat ayunan, setinggi pinggang
const FOOT := Vector2(0, 11)

static func paint(p: CanvasItem, art: String, face: Vector2, t: float) -> void:
	if t >= 1.0: return
	var a := face.angle()
	match art:
		"fist": _fist(p, a, t)
		"sword": _sword(p, a, t)
		"club": _club(p, a, t)
		"iron_club": _iron_club(p, a, t)
		"crystal_blade": _crystal(p, a, t)
		"spear": _spear(p, a, t)
		"bow": _bow(p, a, t)

static func _fade(color: Color, k: float) -> Color:
	return Color(color, color.a * clampf(k, 0.0, 1.0))

# Sudut ujung depan tebasan: menyapu penuh dalam sepertiga awal.
static func _head(a: float, t: float) -> float:
	return a + lerpf(-0.4, 1.3, minf(t * 3.0, 1.0))

# Bulan sabit: tebal di ujung depan, meruncing ke ekor.
static func _crescent(p: CanvasItem, a: float, t: float, radius: float, width: float, color: Color) -> void:
	var from := a - 1.3
	var to := _head(a, t)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		var u := Vector2.from_angle(lerpf(from, to, k))
		outer.append(C + u * radius)
		inner.append(C + u * (radius - width * sin(k * PI * 0.8)))
	# Digambar per potong segitiga agar tidak gagal saat bentuknya sangat tipis.
	for i in 12:
		for tri in [[outer[i], outer[i + 1], inner[i + 1]], [outer[i], inner[i + 1], inner[i]]]:
			if absf((tri[1] - tri[0]).cross(tri[2] - tri[0])) > 0.1:
				p.draw_colored_polygon(PackedVector2Array(tri), _fade(color, 1.0 - t))

static func _diamond(p: CanvasItem, at: Vector2, dir: Vector2, size: float, color: Color) -> void:
	var side := dir.orthogonal() * size * 0.45
	p.draw_colored_polygon(PackedVector2Array([at + dir * size, at + side, at - dir * size, at - side]), color)

# Cincin debu pipih di tanah, di titik hantaman.
static func _ground_ring(p: CanvasItem, at: Vector2, radius: float, width: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 25:
		points.append(at + Vector2(cos(TAU * i / 24.0), sin(TAU * i / 24.0) * 0.5) * radius)
	p.draw_polyline(points, color, width)

# Tangan kosong: kilatan hantaman kuning di ujung tinju.
static func _fist(p: CanvasItem, a: float, t: float) -> void:
	if t > 0.75: return
	var k := t / 0.75
	var u := Vector2.from_angle(a)
	var at := C + u * 24.0 + Vector2(0, -14.0 * maxf(-u.y, 0.0))  # utara: di atas kepala
	for i in 8:
		var ray := Vector2.from_angle(a + TAU * i / 8.0)
		var reach := (11.0 if i % 2 == 0 else 7.0) * (0.5 + k)
		p.draw_line(at + ray * (2.0 + 6.0 * k), at + ray * (2.0 + reach), _fade(Color("ffe27a"), 1.0 - k), 2.0)
	p.draw_circle(at, 5.0 * (1.0 - k), _fade(Color.WHITE, 1.0 - k))

# Pedang: tebasan putih tipis dan tajam.
static func _sword(p: CanvasItem, a: float, t: float) -> void:
	_crescent(p, a, t, 38.0, 10.0, Color(0.85, 0.92, 1.0, 0.65))
	p.draw_arc(C, 38.0, a - 0.9, _head(a, t), 16, _fade(Color.WHITE, 1.0 - t), 1.5)

# Gada Batu: ayunan berat berwarna tanah, debu dan kerikil di titik jatuh.
static func _club(p: CanvasItem, a: float, t: float) -> void:
	_crescent(p, a, t, 34.0, 13.0, Color(0.72, 0.65, 0.55, 0.7))
	var at := FOOT + Vector2.from_angle(a) * 30.0
	var fade := 1.0 - t
	_ground_ring(p, at, 6.0 + 14.0 * t, 2.5, _fade(Color("c9b48f"), fade))
	for i in 6:
		var u := Vector2.from_angle(TAU * i / 6.0 + 0.4)
		var spread := Vector2(u.x, u.y * 0.5) * (5.0 + 14.0 * t)
		p.draw_circle(at + spread + Vector2(0, -5.0 * sin(t * PI)), 4.0 * fade + 1.0, _fade(Color(0.79, 0.71, 0.56, 0.75), fade))
		p.draw_rect(Rect2(at + spread * 1.3 + Vector2(-1.5, -14.0 * sin(t * PI)), Vector2(3, 3)), _fade(Color("8d8a93"), fade))

# Gada Besi: ayunan gelap, dua gelombang kejut, dan percikan api.
static func _iron_club(p: CanvasItem, a: float, t: float) -> void:
	_crescent(p, a, t, 37.0, 16.0, Color(0.56, 0.62, 0.72, 0.75))
	p.draw_arc(C, 37.0, a - 0.9, _head(a, t), 16, _fade(Color("ffb14a"), 1.0 - t), 2.0)
	var at := FOOT + Vector2.from_angle(a) * 32.0
	var fade := 1.0 - t
	_ground_ring(p, at, 8.0 + 22.0 * t, 4.0 * fade + 1.0, _fade(Color("ffd9a0"), fade))
	if t > 0.2: _ground_ring(p, at, 6.0 + 18.0 * (t - 0.2), 2.0, _fade(Color("ffa040"), fade))
	for i in 9:
		var u := Vector2.from_angle(-PI * (i + 0.5) / 9.0)  # memancar ke atas
		var from := at + u * (4.0 + 24.0 * t) + Vector2(0, 18.0 * t * t)
		p.draw_line(from, from + u * 6.0 * fade, _fade(Color("ffe27a") if i % 2 == 0 else Color("ff8a30"), fade), 2.0)

# Pedang Kristal: tebasan biru berlapis dengan serpihan kristal terlempar.
static func _crystal(p: CanvasItem, a: float, t: float) -> void:
	_crescent(p, a, t, 46.0, 20.0, Color(0.35, 0.81, 0.9, 0.35))
	_crescent(p, a, t, 41.0, 12.0, Color(0.55, 0.93, 1.0, 0.85))
	p.draw_arc(C, 41.0, a - 0.9, _head(a, t), 18, _fade(Color.WHITE, 1.0 - t), 1.5)
	for i in 6:
		var u := Vector2.from_angle(a - 1.0 + i * 0.42)
		var far := 36.0 + (18.0 + 4.0 * (i % 3)) * t
		_diamond(p, C + u * far, u, 4.5 * (1.0 - t) + 1.0, _fade(Color("bff6ff"), 1.0 - t * t))

# Tombak: garis tusukan panjang dan kilatan di ujung.
static func _spear(p: CanvasItem, a: float, t: float) -> void:
	var u := Vector2.from_angle(a)
	var side := u.orthogonal()
	var fade := 1.0 - t
	var tip := C + u * lerpf(46.0, 80.0, minf(t * 3.0, 1.0))
	p.draw_colored_polygon(PackedVector2Array([C + u * 22.0, tip - u * 14.0 + side * 5.0, tip, tip - u * 14.0 - side * 5.0]),
		_fade(Color(0.9, 0.96, 1.0, 0.7), fade))
	for s in [-1.0, 1.0]:
		p.draw_line(C + u * 30.0 + side * 9.0 * s, tip - u * 16.0 + side * 9.0 * s, _fade(Color.WHITE, fade * 0.8), 1.5)
		p.draw_line(tip + u * 4.0 + side * 2.0 * s, tip - u * 5.0 + side * 10.0 * s, _fade(Color("ffe9a8"), fade), 2.0)

# Busur: sentakan udara saat panah lepas. Jejak panahnya ada di arrow.gd.
static func _bow(p: CanvasItem, a: float, t: float) -> void:
	var since := t - Sprites.BOW_RELEASE
	if since < 0.0 or since > 0.45: return
	var k := since / 0.45
	var u := Vector2.from_angle(a)
	var at := C + u * 20.0
	p.draw_arc(at, 6.0 + 12.0 * k, a - 1.1, a + 1.1, 12, _fade(Color.WHITE, 1.0 - k), 2.5)
	for i in [-2, -1, 1, 2]:
		var ray := Vector2.from_angle(a + i * 0.45)
		p.draw_line(at + ray * (8.0 + 10.0 * k), at + ray * (14.0 + 14.0 * k), _fade(Color("d8f0ff"), 1.0 - k), 1.5)
