extends RefCounted
# Pembuat kontrol menu (ukuran ramah jari).

static func label(text, size = 18, width = 520) -> Label:
	var l = Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = width
	l.add_theme_font_size_override("font_size", size)
	return l

static func button(text, action: Callable) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(360, 54)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 19)
	b.pressed.connect(action)
	return b

static func scroll_text(text) -> ScrollContainer:
	var s = ScrollContainer.new()
	s.custom_minimum_size = Vector2(700, 320)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var l = label(text, 14, 680)
	l.mouse_filter = Control.MOUSE_FILTER_PASS  # agar bisa digeser dengan jari
	s.add_child(l)
	return s
