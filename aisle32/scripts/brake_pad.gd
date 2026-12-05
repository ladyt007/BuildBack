class_name BrakePad
extends Control
## Hold anywhere on the right side of the screen to brake.

var pressed := false
var _index := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and _index == -1 and get_global_rect().has_point(t.position):
			_index = t.index
			pressed = true
			queue_redraw()
		elif not t.pressed and t.index == _index:
			_index = -1
			pressed = false
			queue_redraw()


func _draw() -> void:
	var c := Vector2(size.x * 0.5, size.y * 0.55)
	var col := Color("#e63946")
	col.a = 0.75 if pressed else 0.4
	draw_circle(c, 86.0, col)
	draw_arc(c, 86.0, 0.0, TAU, 40, Color(1, 1, 1, 0.7), 6.0)
	var font := ThemeDB.fallback_font
	draw_string(font, c + Vector2(-44, 12), "STOP", HORIZONTAL_ALIGNMENT_CENTER, 88.0, 34, Color.WHITE)
