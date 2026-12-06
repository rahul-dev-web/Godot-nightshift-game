extends Control

var touch_id := -1
var output := Vector2.ZERO
var knob := Vector2.ZERO
const RADIUS := 62.0
const KNOB_RADIUS := 25.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(170, 170)

func get_output() -> Vector2:
	return output

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and touch_id == -1 and _inside(event.position):
			touch_id = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == touch_id:
			touch_id = -1
			output = Vector2.ZERO
			knob = Vector2.ZERO
			queue_redraw()
			accept_event()
	elif event is InputEventScreenDrag and event.index == touch_id:
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and touch_id == -1 and _inside(event.position):
			touch_id = 0
			_update_stick(event.position)
		elif not event.pressed and touch_id == 0:
			touch_id = -1
			output = Vector2.ZERO
			knob = Vector2.ZERO
			queue_redraw()
	elif event is InputEventMouseMotion and touch_id == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_stick(event.position)

func _inside(point: Vector2) -> bool:
	return point.distance_to(size * 0.5) <= RADIUS + 22.0

func _update_stick(point: Vector2) -> void:
	var delta := point - size * 0.5
	knob = delta.limit_length(RADIUS)
	output = Vector2(knob.x / RADIUS, knob.y / RADIUS)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + 5.0, Color(0.025, 0.04, 0.06, 0.36))
	draw_arc(center, RADIUS, 0, TAU, 64, Color(0.76, 0.83, 0.88, 0.42), 2.0, true)
	draw_circle(center, 35.0, Color(0.8, 0.85, 0.9, 0.08))
	draw_circle(center + knob, KNOB_RADIUS, Color(0.88, 0.76, 0.59, 0.78))
	draw_arc(center + knob, KNOB_RADIUS, 0, TAU, 48, Color(1.0, 0.91, 0.77, 0.9), 2.0, true)
