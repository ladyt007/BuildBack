class_name Portrait
extends Control
## A friendly 2D head-and-shoulders portrait used in menus and the morning routine.

var skin := Color("#d99e6c")
var hair := Color("#4a2c1a")
var outfit := Color("#8e44ad")
var style := 1          # 0 short, 1 long, 2 puffs, 3 curly, 4 none
var beard := false
var state := "normal"   # normal, happy, faint, notice
var pscale := 1.0


func _init(p_scale: float = 1.0) -> void:
	pscale = p_scale
	custom_minimum_size = Vector2(300, 380) * p_scale
	size = custom_minimum_size
	pivot_offset = Vector2(150, 300) * p_scale
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_look(p_skin: Color, p_hair: Color, p_outfit: Color, p_style: int, p_beard: bool = false) -> void:
	skin = p_skin
	hair = p_hair
	outfit = p_outfit
	style = p_style
	beard = p_beard
	queue_redraw()


func set_state(s: String) -> void:
	state = s
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(pscale, pscale))
	var c := Vector2(150, 150)
	var dark := Color("#2d3142")

	match style:
		1:
			draw_circle(c + Vector2(0, -8), 106, hair)
			draw_rect(Rect2(c.x - 106, c.y - 8, 212, 170), hair)
		2:
			draw_circle(c + Vector2(0, -12), 97, hair)
			draw_circle(c + Vector2(-88, -72), 42, hair)
			draw_circle(c + Vector2(88, -72), 42, hair)
		3:
			draw_circle(c + Vector2(0, -16), 122, hair)
		4:
			pass
		5:
			draw_circle(c + Vector2(0, -12), 97, hair)
			for a in [-62.0, -31.0, 0.0, 31.0, 62.0]:
				var dir := Vector2(sin(deg_to_rad(a)), -cos(deg_to_rad(a)))
				var side := Vector2(-dir.y, dir.x)
				var base := c + Vector2(0, -12) + dir * 86.0
				draw_colored_polygon(PackedVector2Array([base + side * 22.0, c + Vector2(0, -12) + dir * 146.0, base - side * 22.0]), hair)
		_:
			draw_circle(c + Vector2(0, -12), 97, hair)

	var shoulders := PackedVector2Array([
		Vector2(20, 380), Vector2(50, 296), Vector2(115, 262),
		Vector2(185, 262), Vector2(250, 296), Vector2(280, 380)])
	draw_colored_polygon(shoulders, outfit)
	draw_rect(Rect2(124, 222, 52, 52), skin.darkened(0.08))
	draw_circle(c, 88, skin)

	if beard:
		var chin := PackedVector2Array()
		for k in range(0, 11):
			var ab := PI * 0.1 + (PI * 0.8) * (float(k) / 10.0)
			chin.append(c + Vector2(cos(ab), sin(ab)) * 90.0)
		for k in range(10, -1, -1):
			var ab2 := PI * 0.1 + (PI * 0.8) * (float(k) / 10.0)
			chin.append(c + Vector2(cos(ab2) * 66.0, sin(ab2) * 52.0 + 4.0))
		draw_colored_polygon(chin, hair)

	# fringe
	var fringe := PackedVector2Array()
	for k in range(0, 11):
		var a := PI * 1.15 + (PI * 0.70) * (float(k) / 10.0)
		fringe.append(c + Vector2(cos(a), sin(a)) * 92.0)
	for k in range(10, -1, -1):
		var a2 := PI * 1.15 + (PI * 0.70) * (float(k) / 10.0)
		fringe.append(c + Vector2(cos(a2) * 84.0, -20.0 + sin(a2) * 34.0))
	if style != 4:
		draw_colored_polygon(fringe, hair)

	var eye_y := c.y - 2
	match state:
		"faint":
			for sx in [-32.0, 32.0]:
				var e := Vector2(c.x + sx, eye_y)
				draw_line(e + Vector2(-9, -9), e + Vector2(9, 9), dark, 5.0)
				draw_line(e + Vector2(-9, 9), e + Vector2(9, -9), dark, 5.0)
			draw_circle(c + Vector2(0, 46), 14, dark)
		"happy":
			for sx in [-32.0, 32.0]:
				draw_arc(Vector2(c.x + sx, eye_y + 6), 11, PI * 1.1, PI * 1.9, 12, dark, 5.0)
			draw_arc(c + Vector2(0, 26), 34, PI * 0.12, PI * 0.88, 20, dark, 6.0)
		"notice":
			for sx in [-32.0, 32.0]:
				draw_circle(Vector2(c.x + sx, eye_y), 9, dark)
			draw_line(c + Vector2(-16, 46), c + Vector2(16, 46), dark, 5.0)
			draw_circle(c + Vector2(84, -30), 9, Color("#8ecae6"))
		_:
			for sx in [-32.0, 32.0]:
				draw_circle(Vector2(c.x + sx, eye_y), 9, dark)
				draw_circle(Vector2(c.x + sx + 3, eye_y - 3), 3, Color.WHITE)
			draw_arc(c + Vector2(0, 28), 24, PI * 0.2, PI * 0.8, 16, dark, 5.0)

	draw_circle(c + Vector2(-56, 22), 12, Color(1, 0.45, 0.5, 0.35))
	draw_circle(c + Vector2(56, 22), 12, Color(1, 0.45, 0.5, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
