extends Node
const Settings = preload("res://scripts/settings.gd")
const Save = preload("res://scripts/save.gd")

func _ready():
	Save.dir = "user://smoke_media/"
	DirAccess.make_dir_recursive_absolute(Save.dir)
	var main = load("res://main.tscn").instantiate()
	add_child(main)
	main.new_game(1)
	main.menu.close()
	var DM = load("res://scripts/audio/debug_media.gd")
	var panel = {"main": main, "page": 8}
	for id in ["m_mons", "m_fx", "m_night", "m_sfx", "m_auto"]: DM.run(panel, id)
	for i in 20: await get_tree().process_frame
	Game.s.hp -= 5
	for i in 5: await get_tree().process_frame
	Settings.music = 75
	Settings.next_music()
	Settings.music = 0
	Settings.load_file()
	var ok = Settings.music == 100 and main.audio.music.stream != null
	print("SMOKE MEDIA OK" if ok else "SMOKE MEDIA GAGAL")
	get_tree().quit()
