extends VBoxContainer
# Jurnal cerita: bab, pilihan beserta dampaknya, dan epilog setelah tamat.
const W = preload("res://scripts/menu/widgets.gd")
const Arc = preload("res://scripts/story/arc.gd")

var main
var buttons := {}

static func text() -> String:
	var out := []
	var epilogue := Arc.epilogue()
	if epilogue != "": out.append("— TAMAT —\n" + epilogue)
	var current := Arc.chapter()
	for c in Game.story.chapters:
		var done: bool = c.quests.all(Arc.quest_done)
		var line := "%s%s\n%s" % [c.title, " (selesai)" if done else "", c.text]
		if c == current:
			var count: int = c.quests.filter(Arc.quest_done).size()
			line += "\nSedang berjalan: %d/%d misi · saran Level %d (kamu %d)" % [count, c.quests.size(), int(c.level), int(Game.s.lvl)]
			if Arc.xp_mult() > 1.0:
				line += "\nLevelmu di bawah saran: XP monster +%d%%." % roundi((Arc.xp_mult() - 1.0) * 100)
		out.append(line)
		# Bab berikutnya belum diceritakan.
		if c == current: break
	var picked := []
	for o in Arc.taken(): picked.append("• %s\n  %s" % [o.label, o.desc])
	if not picked.is_empty(): out.append("PILIHANMU\n" + "\n".join(picked))
	return "\n\n".join(out)

func _ready():
	add_child(W.scroll_text(text()))
	var back := W.button("Misi", func(): main.menu.open_quests())
	var close := W.button("Tutup", main.menu.close)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	for pair in [["quests", back], ["close", close]]:
		pair[1].custom_minimum_size = Vector2(200, 44)
		buttons[pair[0]] = pair[1]
		foot.add_child(pair[1])
	add_child(foot)
