class_name SlotArt
# Gambar kotak slot, dipakai layar tas dan slot cepat di layar main.

static func box(c: CanvasItem, r: Rect2, fill: String, light: String, dark: String) -> void:
	c.draw_rect(r.grow(4), Color("3f2718"))
	c.draw_rect(r, Color(dark))
	c.draw_rect(Rect2(r.position, r.size - Vector2(4, 4)), Color(light))
	c.draw_rect(r.grow(-4), Color(fill))

static func write(c: CanvasItem, text: String, r: Rect2, px: int, align := HORIZONTAL_ALIGNMENT_CENTER, color := Color("fff4d6")) -> void:
	var font := ThemeDB.fallback_font
	var base := Vector2(r.position.x, r.get_center().y + (font.get_ascent(px) - font.get_descent(px)) / 2.0)
	c.draw_string_outline(font, base, text, align, r.size.x, px, 8, Color("4a3040"))
	c.draw_string(font, base, text, align, r.size.x, px, color)

# Ikon item dan jumlahnya; senjata dan alat tidak memakai angka.
static func stack(c: CanvasItem, s: Array, r: Rect2) -> void:
	if Art.KINDS.has(s[0]):
		var tex := Art.get_tex(s[0])
		var big := tex.get_size() * 2.0
		var lift := Vector2.ZERO if Bag.limit(s[0]) == 1 else Vector2(0, 8)
		c.draw_texture_rect(tex, Rect2((r.get_center() - big / 2.0 - lift).floor(), big), false)
	if Bag.limit(s[0]) > 1:
		write(c, str(s[1]), Rect2(r.position + Vector2(0, r.size.y - 34), Vector2(r.size.x - 6, 32)), 26, HORIZONTAL_ALIGNMENT_RIGHT)

# Latar slot i: slot senjata berwarna merah, slot cepat bernomor 1-5.
static func cell(c: CanvasItem, r: Rect2, i: int) -> void:
	if i == Bag.WEAPON:
		box(c, r, "d99a78", "b8502f", "e8b090")
	else:
		box(c, r, "e2cb97", "c2a673", "f1dfb0") # cekung: terang di kanan bawah

# Nomor atau tanda slot, digambar di atas item agar selalu terbaca.
static func tag(c: CanvasItem, r: Rect2, i: int) -> void:
	if i >= Bag.SIZE and i != Bag.WEAPON:
		write(c, str(i - Bag.SIZE + 1), Rect2(r.position + Vector2(6, 2), Vector2(24, 24)), 18, HORIZONTAL_ALIGNMENT_LEFT)
	elif i == Bag.WEAPON:
		write(c, "Senjata", Rect2(r.position + Vector2(0, r.size.y - 24), Vector2(r.size.x, 22)), 17)
