extends RefCounted
const ItemDB = preload("res://scripts/item_db.gd")

static func equipped(db: Dictionary, equipment: Dictionary) -> Dictionary:
	var slot = equipment.get("main_hand", {})
	var id = str(slot.get("id", "")) if slot is Dictionary else ""
	var item = db.get(id, {})
	if item is Dictionary and str(item.get("weapon_type", "")) != "":
		return item.duplicate(true)
	return {"name":"Tangan Kosong", "weapon_type":"sword", "damage":4, "range":48, "cooldown":0.5, "animation":"slash", "projectile_speed":0}

static func attack_data(db: Dictionary, equipment: Dictionary, base_attack: int) -> Dictionary:
	var w = equipped(db, equipment)
	w.damage = maxi(1, int(w.get("damage", 4)) + maxi(0, base_attack - 10))
	return w
