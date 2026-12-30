extends CanvasLayer
# Menu utama, jeda, dan konfirmasi. Tetap berjalan saat game dijeda.
const W = preload("res://scripts/menu/widgets.gd")
const Slots = preload("res://scripts/menu/slots.gd")
const Pages = preload("res://scripts/menu/pages.gd")
const Bag = preload("res://scripts/inventory/screen.gd")
const Character = preload("res://scripts/character/screen.gd")

var main
var screen = ""
var from_pause = false  # asal layar Pengaturan / slot
var back_action = Callable()
var shade = ColorRect.new()
var box = VBoxContainer.new()
var buttons = {}  # label -> Button pada layar saat ini
var bag  # isi layar Tas, hanya valid saat screen == "bag"
var character  # isi layar Karakter, hanya valid saat screen == "char"

func _ready():
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	box.add_theme_constant_override("separation", 8)
	center.add_child(box)

# Ganti isi layar. opaque: latar penuh (menu utama), selain itu game terlihat samar.
func show_screen(id, title, back: Callable, opaque = not from_pause):
	screen = id
	back_action = back
	buttons = {}
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	shade.color = Color("18301c") if opaque else Color(0, 0, 0, 0.75)
	box.add_child(W.label(title, 32 if id == "main" else 26))
	visible = true
	main.hud.release()
	get_tree().paused = true

func add(text, action: Callable) -> Button:
	var b = W.button(text, action)
	buttons[text] = b
	box.add_child(b)
	return b

func close():
	screen = ""
	visible = false
	get_tree().paused = false

func open_main():
	from_pause = false
	Pages.main_menu(self)

func open_pause():
	from_pause = true
	Pages.pause_menu(self)

# Game dijeda selama Tas terbuka.
func open_bag():
	from_pause = false
	show_screen("bag", "TAS", close, false)
	shade.color = Color(0.04, 0.08, 0.05, 0.97)
	Game.msg = ""  # pesan lama dari HUD tidak relevan di sini
	bag = Bag.new()
	bag.main = main
	box.add_child(bag)

# Game dijeda selama layar Karakter terbuka.
func open_character():
	from_pause = false
	show_screen("char", "KARAKTER", close, false)
	shade.color = Color(0.04, 0.08, 0.05, 0.97)
	Game.msg = ""
	character = Character.new()
	character.main = main
	box.add_child(character)

# Halaman pemanggil (utama atau jeda).
func home():
	if from_pause: open_pause()
	else: open_main()

func ask(title, text, yes_label, yes: Callable, no: Callable, opaque):
	show_screen("confirm", title, no, opaque)
	box.add_child(W.label(text))
	add(yes_label, yes)
	add("Batal", no)

func ask_overwrite(n, yes: Callable, no: Callable, extra = "Isi lama akan hilang."):
	# Dari tombol SIMPAN di HUD, menu belum terbuka.
	if not visible: from_pause = true
	ask("Timpa slot %d?" % n, "%s\n%s" % [Slots.describe(n), extra], "Ya, timpa", yes, no, not from_pause)

func quit_to_main():
	var leave = func():
		Game.active = 0
		open_main()
	if main.autosave(): leave.call()
	else: ask("Gagal menyimpan", "Kembali ke menu utama tanpa menyimpan?", "Ya, keluar", leave, open_pause, false)

# Tombol Kembali Android atau Esc.
func go_back():
	if not visible: open_pause()
	elif back_action.is_valid(): back_action.call()

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: go_back()

func _unhandled_key_input(e):
	if e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		go_back()
	elif e.pressed and not e.echo and (e.keycode == KEY_I and screen == "bag" or e.keycode == KEY_H and screen == "char"):
		get_viewport().set_input_as_handled()
		close()
