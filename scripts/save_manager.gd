class_name NightShiftSave
extends Node

const SAVE_PATH := "user://nightshift_save.json"

var profile: Dictionary = {
	"money": 0,
	"speed_level": 0,
	"handling_level": 0,
	"efficiency_level": 0,
	"completed_deliveries": 0,
	"current_day": 1,
	"clues": 0,
	"unlocked_old_lane": false
}

func _ready() -> void:
	load_profile()

func load_profile() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_profile()
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Save file could not be opened; using a fresh profile.")
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file is invalid; using default profile.")
		return

	for key in profile.keys():
		if parsed.has(key):
			profile[key] = parsed[key]

func save_profile() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write Night Shift save data.")
		return
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()

func add_money(amount: int) -> void:
	profile["money"] = maxi(0, int(profile.get("money", 0)) + amount)
	save_profile()

func buy_upgrade(kind: String) -> bool:
	var keys := {
		"speed": "speed_level",
		"handling": "handling_level",
		"efficiency": "efficiency_level"
	}
	if not keys.has(kind):
		return false

	var key: String = keys[kind]
	var level := int(profile.get(key, 0))
	if level >= 5:
		return false

	var cost := 100 + level * 125
	if int(profile.get("money", 0)) < cost:
		return false

	profile["money"] = int(profile["money"]) - cost
	profile[key] = level + 1
	save_profile()
	return true
