extends Control

signal vector_changed(value: Vector2)

const RADIUS := 62.0
var _active := false
var _touch_index := -1
var _value := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(156.0, 156.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and Rect2(Vector2.ZERO, size).has_point(event.position):
			_active = true
			_touch_index = event.index
			_update_value(event.position)
		elif not event.pressed and event.index == _touch_index:
			_release()
	elif event is InputEventScreenDrag and _active and event.index == _touch_index:
		_update_value(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_active = true
			_update_value(event.position)
		else:
			_release()
	elif event is InputEventMouseMotion and _active:
		_update_value(event.position)

func _update_value(point: Vector2) -> void:
	var center := size * 0.5
	_value = ((point - center) / RADIUS).limit_length(1.0)
	vector_changed.emit(_value)
	queue_redraw()

func _release() -> void:
	_active = false
	_touch_index = -1
	_value = Vector2.ZERO
	vector_changed.emit(Vector2.ZERO)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + 9.0, Color(0.02, 0.04, 0.065, 0.55))
	draw_arc(center, RADIUS, 0.0, TAU, 64, Color(0.76, 0.56, 0.35, 0.75), 3.0, true)
	draw_circle(center, RADIUS - 4.0, Color(0.08, 0.12, 0.16, 0.66))
	draw_circle(center + _value * (RADIUS * 0.62), 27.0, Color(0.85, 0.49, 0.22, 0.92))
	draw_arc(center + _value * (RADIUS * 0.62), 27.0, 0.0, TAU, 48, Color(1.0, 0.78, 0.46), 2.0, true)
