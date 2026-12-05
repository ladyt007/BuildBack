class_name VStick
extends Control
## One-finger virtual stick: push up to go, down to brake, left/right to steer.
## Uses raw touch events so it works alongside the brake pad with two fingers.

const RADIUS := 110.0
const DEAD_ZONE := 0.15

var value := Vector2.ZERO
var _index := -1
var _origin := Vector2.ZERO
var _pos := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and _index == -1 and get_global_rect().has_point(t.position):
			_index = t.index
			_origin = t.position
			_pos = t.position
			queue_redraw()
		elif not t.pressed and t.index == _index:
			_index = -1
			value = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _index:
			_pos = d.position
			var offset := _pos - _origin
			if offset.length() > RADIUS:
				offset = offset.normalized() * RADIUS
			var v := offset / RADIUS
			value = Vector2.ZERO if v.length() < DEAD_ZONE else v
			queue_redraw()


func _draw() -> void:
	if _index == -1:
		var c := Vector2(size.x * 0.5, size.y * 0.55)
		draw_arc(c, RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.35), 6.0)
		draw_circle(c, 44.0, Color(1, 1, 1, 0.25))
		return
	var o := _origin - global_position
	var p := _pos - global_position
	if (p - o).length() > RADIUS:
		p = o + (p - o).normalized() * RADIUS
	draw_arc(o, RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.6), 6.0)
	draw_circle(p, 48.0, Color(1, 1, 1, 0.7))
