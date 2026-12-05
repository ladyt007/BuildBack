class_name TapScreen
extends Control
## Shared base for the simple tap-and-place screens (checkout, unloading, fridge).
## Subclasses override _render() and _on_tap(id). Anything drawn with tappable() becomes a hit region.

var regions: Array[Dictionary] = []
var message := ""
var message_good := true


func _ready() -> void:
	UIKit.full_rect(self)
	_setup()
	queue_redraw()


func _setup() -> void:
	pass


func _render() -> void:
	pass


func _on_tap(_id) -> void:
	pass


func say(text: String, good: bool = true) -> void:
	message = text
	message_good = good
	queue_redraw()


func _draw() -> void:
	regions.clear()
	draw_rect(Rect2(Vector2.ZERO, size), Color("#bfe3f2"))
	_render()
	if message != "":
		txt(Vector2(40, 112), message, 30, Color("#2d3142") if message_good else Color("#b5382b"))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap_at(event.position)


func tap_at(pos: Vector2) -> void:
	for i in range(regions.size() - 1, -1, -1):
		if regions[i].rect.has_point(pos):
			_on_tap(regions[i].id)
			queue_redraw()
			return


func tappable(rect: Rect2, id) -> void:
	regions.append({"rect": rect, "id": id})


func txt(pos: Vector2, text: String, font_size: int = 26, color: Color = Color("#2d3142")) -> void:
	draw_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func block(rect: Rect2, color: Color, label: String = "", selected: bool = false, id = null) -> void:
	draw_rect(rect, color)
	draw_rect(rect, Color("#2d3142") if selected else Color(0, 0, 0, 0.3), false, 6.0 if selected else 3.0)
	if label != "":
		var fs := fit_size(label, 22, rect.size.x - 16)
		txt(rect.position + Vector2(8, rect.size.y * 0.5 + fs * 0.35), label, fs, Color("#1f2430"))
	if id != null:
		tappable(rect, id)


func big_button(rect: Rect2, label: String, id) -> void:
	# Same chunky rounded look as the menu buttons.
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#2a9d8f")
	sb.border_color = Color("#16534c")
	sb.border_width_bottom = 6
	sb.set_corner_radius_all(18)
	draw_style_box(sb, rect)
	var fs := fit_size(label, 28, rect.size.x - 24)
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	txt(rect.position + Vector2((rect.size.x - w) * 0.5, (rect.size.y - 6) * 0.5 + fs * 0.35), label, fs, Color.WHITE)
	tappable(rect, id)


## Largest font size (down to 14) at which the text fits in max_width.
func fit_size(text: String, font_size: int, max_width: float) -> int:
	var font := ThemeDB.fallback_font
	var fs := font_size
	while fs > 14 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_width:
		fs -= 1
	return fs


## Text that wraps onto more lines inside the given width.
func txt_wrap(pos: Vector2, text: String, width: float, font_size: int = 26, color: Color = Color("#2d3142")) -> void:
	draw_multiline_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, -1, color)


func go_menu() -> void:
	GameState.go_to("res://scenes/main_menu.tscn")


func menu_button() -> void:
	big_button(Rect2(1060, 640, 190, 60), "Menu", "menu")
