extends RefCounted
# Lisensi komponen pihak ketiga di dalam mesin Godot, dibagi per halaman.
# Datanya berasal dari mesin, jadi selalu sesuai dengan versi yang dipakai.
const W = preload("res://scripts/menu/widgets.gd")
const PAGE_CHARS = 2500

static func pages() -> Array:
	var blocks := []
	for c in Engine.get_copyright_info():
		var lines := [str(c.name)]
		for part in c.parts:
			lines.append("  %s · %s" % [part.license, "; ".join(part.copyright)])
		blocks.append("\n".join(lines))
	var licenses := Engine.get_license_info()
	for id in licenses:
		blocks.append("LISENSI %s\n\n%s" % [id, licenses[id]])
	var out := []
	var page := ""
	for block in blocks:
		for line in str(block + "\n").split("\n"):
			if page.length() + line.length() > PAGE_CHARS and page != "":
				out.append(page)
				page = ""
			page += line + "\n"
	if page.strip_edges() != "": out.append(page)
	return out

static func open(m, index := 0, cache := []) -> void:
	if cache.is_empty(): cache = pages()
	index = clampi(index, 0, cache.size() - 1)
	var back := func(): m.Pages.credits(m)
	m.show_screen("licenses", "Lisensi %d/%d" % [index + 1, cache.size()], back)
	m.box.add_child(W.scroll_text(cache[index]))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for item in [["Sebelumnya", index - 1], ["Kembali", -1], ["Berikutnya", index + 1]]:
		var target: int = item[1]
		var action: Callable = back if item[0] == "Kembali" else func(): open(m, target, cache)
		var b := W.button(item[0], action)
		b.custom_minimum_size = Vector2(220, 48)
		b.disabled = item[0] != "Kembali" and (target < 0 or target >= cache.size())
		m.buttons[item[0]] = b
		row.add_child(b)
	m.box.add_child(row)
