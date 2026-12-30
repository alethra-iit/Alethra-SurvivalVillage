extends RefCounted
# Tombol pilihan cerita di dialog NPC. Ketuk dua kali: pilihan tidak bisa diubah.
const W = preload("res://scripts/menu/widgets.gd")
const Arc = preload("res://scripts/story/arc.gd")
const Quests = preload("res://scripts/quest/quests.gd")

# "screen" adalah dialog_screen; "armed" disimpan sebagai meta di node itu.
static func add(screen, list: VBoxContainer, quest: String) -> void:
	list.add_child(W.label("Tentukan pilihanmu. Tidak bisa diubah.", 15, 740))
	for o in Arc.choices_of(quest):
		var choice: String = o.id
		var key: String = quest + ":" + choice
		var armed: bool = screen.get_meta("armed", "") == key
		var problem := Arc.choice_problem(o)
		var button: Button = screen.btn("choice_" + choice, ("Yakin? Ketuk lagi: " if armed else "") + o.label, func():
			if screen.get_meta("armed", "") != key:
				screen.set_meta("armed", key)
				screen.show_text(screen.say, quest)
				return
			screen.remove_meta("armed")
			if Quests.turn_in(quest, choice):
				screen.show_text(Game.quests[quest].done + " " + str(Arc.option(quest, choice).say))
				if quest == "m12": screen.main.menu.open_journal.call_deferred()
			else: screen.show_text(screen.say, quest), 740)
		button.disabled = problem != ""
		list.add_child(button)
		list.add_child(W.label(o.desc + ("" if problem == "" else " (%s)" % problem), 12, 740))
