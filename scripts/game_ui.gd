class_name NightShiftUI
extends CanvasLayer

signal start_requested
signal action_requested
signal garage_requested
signal route_selected(route: String)
signal event_choice_requested(choice: String)
signal upgrade_requested(kind: String)
signal continue_requested
signal menu_requested
signal joystick_changed(value: Vector2)

var root: Control
var hud: Control
var clock_label: Label
var stats_label: Label
var objective_label: Label
var toast_label: Label
var screen_overlay: Control
var joystick: Control
var action_button: Button

func _ready() -> void:
	_build_base()

func _build_base() -> void:
	root = Control.new()
	root.name = "UIRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(hud)

	var top := PanelContainer.new()
	top.position = Vector2(22.0, 20.0)
	top.custom_minimum_size = Vector2(320.0, 118.0)
	top.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.035, 0.06, 0.92)))
	hud.add_child(top)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 5)
	top.add_child(top_box)
	clock_label = _label("10:00 PM  •  DAY 1", 21, Color(1.0, 0.71, 0.39))
	top_box.add_child(clock_label)
	stats_label = _label("₹0   •   DELIVERY 1/5   •   CLUES 0/3", 14, Color(0.83, 0.88, 0.9))
	top_box.add_child(stats_label)
	objective_label = _label("PICK UP: MOONLIGHT MART", 15, Color(0.3, 0.86, 0.78))
	top_box.add_child(objective_label)

	var garage_button := _button("GARAGE", 14)
	garage_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	garage_button.position = Vector2(-152.0, 22.0)
	garage_button.size = Vector2(130.0, 48.0)
	garage_button.pressed.connect(func(): garage_requested.emit())
	hud.add_child(garage_button)

	var joystick_script := load("res://scripts/virtual_joystick.gd")
	joystick = joystick_script.new()
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(26.0, -178.0)
	joystick.vector_changed.connect(func(value: Vector2): joystick_changed.emit(value))
	hud.add_child(joystick)

	action_button = _button("INTERACT", 17)
	action_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_button.position = Vector2(-176.0, -104.0)
	action_button.size = Vector2(148.0, 70.0)
	action_button.pressed.connect(func(): action_requested.emit())
	hud.add_child(action_button)

	var look_hint := _label("DRAG RIGHT SIDE TO LOOK", 12, Color(0.63, 0.75, 0.78))
	look_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	look_hint.position = Vector2(-430.0, -52.0)
	look_hint.size = Vector2(230.0, 24.0)
	look_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	look_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(look_hint)

	toast_label = _label("", 18, Color(1.0, 0.78, 0.48))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	toast_label.position = Vector2(0.0, 156.0)
	toast_label.size = Vector2(1280.0, 38.0)
	toast_label.visible = false
	hud.add_child(toast_label)

func _label(text_value: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label

func _button(caption: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(210.0, 52.0)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.98, 0.94, 0.86))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.76, 0.45))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.08, 0.17, 0.2, 0.98), Color(0.23, 0.51, 0.5)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.12, 0.25, 0.27, 1.0), Color(0.93, 0.57, 0.27)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.16, 0.19, 0.22, 1.0), Color(0.93, 0.57, 0.27)))
	return button

func _panel_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color(0.58, 0.38, 0.22, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(13)
	style.set_content_margin_all(16)
	return style

func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(10)
	return style

func update_hud(data: Dictionary) -> void:
	if clock_label == null:
		return
	clock_label.text = "%s  •  DAY %d" % [str(data.get("clock", "10:00 PM")), int(data.get("day", 1))]
	stats_label.text = "₹%d   •   DELIVERY %d/%d   •   CLUES %d/3" % [
		int(data.get("money", 0)), int(data.get("delivery", 1)), int(data.get("target", 5)), int(data.get("clues", 0))
	]
	var action := "PICK UP" if bool(data.get("pickup", true)) else "DELIVER TO"
	objective_label.text = "%s: %s  •  %ds" % [action, str(data.get("place", "")), int(data.get("remaining", 0))]

func show_hud() -> void:
	_clear_screen()
	hud.visible = true
	joystick.visible = true
	action_button.visible = true

func show_menu(data: Dictionary) -> void:
	hud.visible = false
	var panel := _open_panel("NIGHT SHIFT", "A late-night ride through the city. Deliver every parcel. Follow the clues.")
	_add_note(panel, "DELIVERY  •  NIGHT  •  MYSTERY")
	_add_note(panel, "DAY %d     |     WALLET ₹%d" % [int(data.get("current_day", 1)), int(data.get("money", 0))])
	_add_panel_button(panel, "START SHIFT", func(): start_requested.emit())
	_add_panel_button(panel, "GARAGE", func(): garage_requested.emit())
	_add_panel_button(panel, "SETTINGS  •  SOON", func(): _show_notice(panel, "Audio, language and control settings will be added in a later batch."))

func show_route_choice(destination: String) -> void:
	hud.visible = false
	var panel := _open_panel("CHOOSE YOUR ROUTE", "Destination: %s\nA shortcut can save time, but may cost you 10 seconds." % destination)
	_add_panel_button(panel, "SAFE ROUTE  •  NO RISK", func(): route_selected.emit("safe"))
	_add_panel_button(panel, "SHORTCUT  •  +₹35 / 20% RISK", func(): route_selected.emit("shortcut"))

func show_event(data: Dictionary) -> void:
	hud.visible = false
	var panel := _open_panel(str(data.get("title", "NIGHT ENCOUNTER")), str(data.get("text", "")))
	_add_panel_button(panel, "INVESTIGATE  •  FIND A CLUE", func(): event_choice_requested.emit("investigate"))
	_add_panel_button(panel, "LEAVE IT  •  KEEP RIDING", func(): event_choice_requested.emit("leave"))

func show_garage(data: Dictionary) -> void:
	hud.visible = false
	var panel := _open_panel("GARAGE", "Cash: ₹%d\nTune the scooter before the next delivery." % int(data.get("money", 0)))
	_add_upgrade_button(panel, "SPEED", "speed", int(data.get("speed_level", 0)))
	_add_upgrade_button(panel, "HANDLING", "handling", int(data.get("handling_level", 0)))
	_add_upgrade_button(panel, "EFFICIENCY", "efficiency", int(data.get("efficiency_level", 0)))
	_add_panel_button(panel, "CONTINUE", func(): continue_requested.emit())
	_add_panel_button(panel, "MAIN MENU", func(): menu_requested.emit())

func _add_upgrade_button(panel: VBoxContainer, label_text: String, kind: String, level: int) -> void:
	var cost := 100 + level * 125
	var caption := "%s  •  LV %d/5  •  ₹%d" % [label_text, level, cost] if level < 5 else "%s  •  MAXED" % label_text
	_add_panel_button(panel, caption, func(): upgrade_requested.emit(kind))

func show_results(data: Dictionary) -> void:
	hud.visible = false
	var succeeded := bool(data.get("success", false))
	var panel := _open_panel("SHIFT COMPLETE" if succeeded else "SHIFT ENDED", "%d/%d deliveries completed\nEarned this shift: ₹%d\nWallet balance: ₹%d\nMystery clues: %d/3" % [
		int(data.get("completed", 0)), int(data.get("target", 5)), int(data.get("earned", 0)), int(data.get("money", 0)), int(data.get("clues", 0))
	])
	_add_panel_button(panel, "NEXT SHIFT", func(): start_requested.emit())
	_add_panel_button(panel, "GARAGE", func(): garage_requested.emit())
	_add_panel_button(panel, "MAIN MENU", func(): menu_requested.emit())

func show_toast(message: String) -> void:
	if toast_label == null:
		return
	toast_label.text = message
	toast_label.visible = true
	await get_tree().create_timer(2.8).timeout
	if is_instance_valid(toast_label):
		toast_label.visible = false

func _open_panel(title_text: String, description: String) -> VBoxContainer:
	_clear_screen()
	var overlay := ColorRect.new()
	overlay.color = Color(0.004, 0.012, 0.024, 0.62)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(overlay)
	screen_overlay = overlay

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(470.0, 360.0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.034, 0.058, 0.98)))
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	var title := _label(title_text, 30, Color(1.0, 0.7, 0.38))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var desc := _label(description, 16, Color(0.81, 0.86, 0.89))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(400.0, 70.0)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(desc)
	return column

func _add_note(panel: VBoxContainer, text_value: String) -> void:
	var note := _label(text_value, 14, Color(0.44, 0.78, 0.73))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(note)

func _add_panel_button(panel: VBoxContainer, caption: String, callback: Callable) -> void:
	var button := _button(caption, 15)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(button)
	button.pressed.connect(callback)

func _show_notice(panel: VBoxContainer, message: String) -> void:
	var label := _label(message, 13, Color(0.8, 0.8, 0.8))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(label)

func _clear_screen() -> void:
	if screen_overlay != null and is_instance_valid(screen_overlay):
		screen_overlay.queue_free()
	screen_overlay = null
