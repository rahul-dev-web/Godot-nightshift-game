class_name NightShiftState
extends Node

signal ui_state_changed(state_name: String, payload: Dictionary)
signal hud_changed(snapshot: Dictionary)
signal objective_changed(position: Vector3, is_pickup: bool)
signal objective_cleared
signal toast_requested(message: String)
signal profile_changed(profile: Dictionary)

const DELIVERY_TARGET := 5
const SHIFT_DURATION := 360.0
const SAFE_ROUTE_BONUS := 0
const SHORTCUT_BONUS := 35
const SHORTCUT_RISK := 0.20

var save_manager: NightShiftSave
var mode := "menu"
var previous_mode := "menu"
var profile: Dictionary = {}
var current_delivery_index := 0
var deliveries_completed_this_shift := 0
var shift_remaining := SHIFT_DURATION
var delivery_remaining := 80.0
var package_picked_up := false
var current_route := "safe"
var current_route_bonus := 0
var total_shift_earned := 0
var event_clock := 0.0
var event_seen_this_delivery := false
var event_sequence := 0

var deliveries: Array[Dictionary] = [
	{"shop": "MOONLIGHT MART", "customer": "RESIDENCE 17", "pickup": Vector3(-7.0, 0.0, -12.0), "drop": Vector3(-14.0, 0.0, 17.0), "reward": 105, "limit": 82.0},
	{"shop": "CHAI CORNER", "customer": "NORTH BLOCK", "pickup": Vector3(9.0, 0.0, 8.0), "drop": Vector3(21.0, 0.0, 28.0), "reward": 120, "limit": 88.0},
	{"shop": "NIGHT PHARMACY", "customer": "OLD HOUSE", "pickup": Vector3(7.0, 0.0, -12.0), "drop": Vector3(-23.0, 0.0, -17.0), "reward": 135, "limit": 92.0},
	{"shop": "LATE CAFE", "customer": "NORTH BLOCK", "pickup": Vector3(-20.0, 0.0, 4.0), "drop": Vector3(21.0, 0.0, 28.0), "reward": 145, "limit": 96.0},
	{"shop": "MOONLIGHT MART", "customer": "OLD LANE", "pickup": Vector3(-7.0, 0.0, -12.0), "drop": Vector3(-19.0, 0.0, 25.0), "reward": 160, "limit": 105.0}
]

func configure(manager: NightShiftSave) -> void:
	save_manager = manager
	profile = save_manager.profile.duplicate(true)

func start_shift() -> void:
	if profile.is_empty() and save_manager != null:
		profile = save_manager.profile.duplicate(true)
	current_delivery_index = 0
	deliveries_completed_this_shift = 0
	shift_remaining = SHIFT_DURATION
	total_shift_earned = 0
	package_picked_up = false
	current_route = "safe"
	current_route_bonus = 0
	event_clock = 0.0
	event_seen_this_delivery = false
	event_sequence = 0
	mode = "playing"
	_begin_delivery()
	toast_requested.emit("SHIFT STARTED  •  10:00 PM")
	ui_state_changed.emit("hud", {})

func _begin_delivery() -> void:
	if current_delivery_index >= deliveries.size() or current_delivery_index >= DELIVERY_TARGET:
		_finish_shift(deliveries_completed_this_shift >= DELIVERY_TARGET)
		return
	var delivery: Dictionary = deliveries[current_delivery_index]
	var efficiency := 1.0 + float(profile.get("efficiency_level", 0)) * 0.07
	delivery_remaining = float(delivery["limit"]) * efficiency
	package_picked_up = false
	current_route = "safe"
	current_route_bonus = 0
	event_clock = 0.0
	event_seen_this_delivery = false
	objective_changed.emit(delivery["pickup"], true)
	toast_requested.emit("DELIVERY %d/%d  •  PICK UP: %s" % [current_delivery_index + 1, DELIVERY_TARGET, delivery["shop"]])
	_emit_hud()

func _process(delta: float) -> void:
	if mode != "playing":
		return

	shift_remaining = maxf(0.0, shift_remaining - delta)
	delivery_remaining = maxf(0.0, delivery_remaining - delta)

	if package_picked_up and not event_seen_this_delivery:
		event_clock += delta
		if event_clock >= 11.0:
			_open_event()

	if shift_remaining <= 0.0:
		_finish_shift(false)
		return

	if delivery_remaining <= 0.0 and mode == "playing":
		_fail_delivery()
	_emit_hud()

func interact(player_position: Vector3) -> void:
	if mode != "playing":
		return

	var delivery: Dictionary = deliveries[current_delivery_index]
	if not package_picked_up:
		var pickup: Vector3 = delivery["pickup"]
		if _flat_distance(player_position, pickup) <= 3.1:
			package_picked_up = true
			objective_changed.emit(delivery["drop"], false)
			mode = "route"
			ui_state_changed.emit("route", {"destination": delivery["customer"]})
			return
		toast_requested.emit("MOVE CLOSER TO THE PICKUP")
		return

	var target: Vector3 = delivery["drop"]
	if _flat_distance(player_position, target) <= 3.2:
		_complete_delivery()
	else:
		toast_requested.emit("FOLLOW THE MARKER TO THE CUSTOMER")

func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))

func choose_route(route: String) -> void:
	if mode != "route":
		return
	current_route = "shortcut" if route == "shortcut" else "safe"
	current_route_bonus = SHORTCUT_BONUS if current_route == "shortcut" else SAFE_ROUTE_BONUS

	if current_route == "shortcut":
		if randf() < SHORTCUT_RISK:
			delivery_remaining = maxf(5.0, delivery_remaining - 10.0)
			toast_requested.emit("SHORTCUT BLOCKED  •  10 SECONDS LOST")
		else:
			toast_requested.emit("SHORTCUT CLEARED  •  +₹35 BONUS")
	else:
		toast_requested.emit("SAFE ROUTE SELECTED")

	mode = "playing"
	event_clock = 0.0
	_emit_hud()
	ui_state_changed.emit("hud", {})

func _open_event() -> void:
	event_seen_this_delivery = true
	mode = "event"
	event_sequence += 1
	var scenes := [
		{"title": "THE EMPTY BUS STOP", "text": "A soaked commuter is waiting beside a bus stop that has been closed for years. A parcel tag is caught under the bench."},
		{"title": "THE LIGHT IN OLD LANE", "text": "A dim teal light flickers behind a shutter. Someone has left a delivery receipt with the address scratched out."},
		{"title": "THE UNKNOWN CALLER", "text": "Your phone vibrates. A distorted voice asks why you are delivering to an address that no longer exists."}
	]
	var item: Dictionary = scenes[(event_sequence - 1) % scenes.size()]
	ui_state_changed.emit("event", item)

func resolve_event(choice: String) -> void:
	if mode != "event":
		return
	if choice == "investigate":
		profile["clues"] = int(profile.get("clues", 0)) + 1
		toast_requested.emit("CLUE FOUND  •  %d/3" % int(profile["clues"]))
		if int(profile["clues"]) >= 3 and not bool(profile.get("unlocked_old_lane", false)):
			profile["unlocked_old_lane"] = true
			toast_requested.emit("OLD LANE UNLOCKED")
	else:
		toast_requested.emit("YOU KEEP RIDING")

	_save_profile()
	mode = "playing"
	ui_state_changed.emit("hud", {})
	profile_changed.emit(profile.duplicate(true))

func _complete_delivery() -> void:
	var delivery: Dictionary = deliveries[current_delivery_index]
	var time_bonus := roundi(maxf(0.0, delivery_remaining) * 0.38)
	var reward := int(delivery["reward"]) + time_bonus + current_route_bonus
	total_shift_earned += reward
	deliveries_completed_this_shift += 1
	profile["money"] = int(profile.get("money", 0)) + reward
	profile["completed_deliveries"] = int(profile.get("completed_deliveries", 0)) + 1
	if save_manager != null:
		save_manager.profile = profile.duplicate(true)
		save_manager.save_profile()

	package_picked_up = false
	objective_cleared.emit()
	toast_requested.emit("DELIVERY COMPLETE  •  +₹%d  (TIME +₹%d)" % [reward, time_bonus])
	profile_changed.emit(profile.duplicate(true))
	current_delivery_index += 1

	if deliveries_completed_this_shift >= DELIVERY_TARGET:
		_finish_shift(true)
	else:
		_begin_delivery()

func _fail_delivery() -> void:
	package_picked_up = false
	objective_cleared.emit()
	toast_requested.emit("DELIVERY MISSED  •  NO REWARD")
	current_delivery_index += 1
	_begin_delivery()

func _finish_shift(success: bool) -> void:
	mode = "results"
	package_picked_up = false
	objective_cleared.emit()
	if success:
		profile["current_day"] = int(profile.get("current_day", 1)) + 1
	_save_profile()
	ui_state_changed.emit("results", {
		"success": success,
		"completed": deliveries_completed_this_shift,
		"target": DELIVERY_TARGET,
		"earned": total_shift_earned,
		"money": int(profile.get("money", 0)),
		"clues": int(profile.get("clues", 0))
	})

func open_garage() -> void:
	if mode == "route" or mode == "event":
		return
	previous_mode = mode
	mode = "garage"
	ui_state_changed.emit("garage", profile.duplicate(true))

func resume_from_garage() -> void:
	if mode != "garage":
		return
	if previous_mode == "playing":
		mode = "playing"
		ui_state_changed.emit("hud", {})
	else:
		mode = "menu"
		ui_state_changed.emit("menu", profile.duplicate(true))

func purchase_upgrade(kind: String) -> bool:
	if mode != "garage" or save_manager == null:
		return false
	if not save_manager.buy_upgrade(kind):
		toast_requested.emit("NOT ENOUGH CASH OR UPGRADE MAXED")
		return false
	profile = save_manager.profile.duplicate(true)
	profile_changed.emit(profile.duplicate(true))
	ui_state_changed.emit("garage", profile.duplicate(true))
	toast_requested.emit("%s UPGRADED" % kind.to_upper())
	return true

func return_to_menu() -> void:
	mode = "menu"
	package_picked_up = false
	objective_cleared.emit()
	ui_state_changed.emit("menu", profile.duplicate(true))

func get_hud_snapshot() -> Dictionary:
	var minutes_elapsed := int(SHIFT_DURATION - shift_remaining)
	var hour24 := (22 + int(minutes_elapsed / 60)) % 24
	var minute := minutes_elapsed % 60
	var suffix := "AM" if hour24 < 12 else "PM"
	var display_hour := hour24 % 12
	if display_hour == 0:
		display_hour = 12
	var current_shop := ""
	var current_customer := ""
	if current_delivery_index < deliveries.size():
		current_shop = str(deliveries[current_delivery_index]["shop"])
		current_customer = str(deliveries[current_delivery_index]["customer"])
	return {
		"clock": "%02d:%02d %s" % [display_hour, minute, suffix],
		"money": int(profile.get("money", 0)),
		"delivery": min(current_delivery_index + 1, DELIVERY_TARGET),
		"target": DELIVERY_TARGET,
		"pickup": not package_picked_up,
		"place": current_shop if not package_picked_up else current_customer,
		"remaining": int(ceil(delivery_remaining)),
		"day": int(profile.get("current_day", 1)),
		"clues": int(profile.get("clues", 0)),
		"route": current_route.to_upper()
	}

func _emit_hud() -> void:
	hud_changed.emit(get_hud_snapshot())

func _save_profile() -> void:
	if save_manager != null:
		save_manager.profile = profile.duplicate(true)
		save_manager.save_profile()
