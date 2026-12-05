class_name UIKit
extends RefCounted
## Small helpers so every screen can be built in code with the same look.


static func full_rect(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func color_rect(color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func label(text: String, size: int = 30, color: Color = Color("#2d3142")) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func outlined_label(text: String, size: int, color: Color, outline: Color, outline_size: int = 10) -> Label:
	var l := label(text, size, color)
	l.add_theme_color_override("font_outline_color", outline)
	l.add_theme_constant_override("outline_size", outline_size)
	return l


static func button(text: String, cb: Callable, min_size: Vector2 = Vector2(280, 80)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.pressed.connect(cb)
	b.pressed.connect(func() -> void: Sfx.play("tap"))
	return b


static func flat(color: Color, radius: int = 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	return sb


static func style_swatch(b: Button, color: Color, selected: bool) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := flat(color, 12)
		sb.border_color = Color("#2d3142") if selected else color.darkened(0.25)
		var w := 6 if selected else 2
		sb.border_width_left = w
		sb.border_width_right = w
		sb.border_width_top = w
		sb.border_width_bottom = w
		sb.content_margin_left = 0
		sb.content_margin_right = 0
		sb.content_margin_top = 0
		sb.content_margin_bottom = 0
		b.add_theme_stylebox_override(state, sb)


static func swatch(color: Color, selected: bool, size: int = 48) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	style_swatch(b, color, selected)
	return b


static func style_chip(b: Button, selected: bool) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := flat(Color("#2a9d8f") if selected else Color("#e9e4d4"), 12)
		sb.border_color = Color("#16534c") if selected else Color("#b9b29a")
		sb.set_border_width_all(3)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(state, sb)
	var fc := Color.WHITE if selected else Color("#2d3142")
	for prop in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(prop, fc)


static func chip(text: String, selected: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 24)
	b.custom_minimum_size = Vector2(0, 46)
	style_chip(b, selected)
	return b


static func star_row(filled: int, total: int = 3) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	for i in total:
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(72, 72)
		var poly := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 10:
			var a := -PI / 2.0 + k * PI / 5.0
			var r := 34.0 if k % 2 == 0 else 15.0
			pts.append(Vector2(36, 38) + Vector2(cos(a), sin(a)) * r)
		poly.polygon = pts
		poly.color = Color("#f4c20d") if i < filled else Color("#cfd3d6")
		holder.add_child(poly)
		row.add_child(holder)
	return row
