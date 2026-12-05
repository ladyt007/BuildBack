class_name StoreHUD
extends CanvasLayer
## Heads-up display, touch controls, and the pause / try-again / results panels.

signal pause_requested
signal resume_requested
signal retry_requested
signal menu_requested
signal next_requested
signal favorite_chosen(item: String)

var stick: VStick
var brake_pad: BrakePad
var smile_bar: ProgressBar
var score_label: Label
var mood_label: Label
var popup_label: Label
var _popup_tween: Tween
var _overlay: Control
var _root: Control
var _bar_fill: StyleBoxFlat


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	UIKit.full_rect(_root)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	stick = VStick.new()
	stick.anchor_left = 0.0
	stick.anchor_top = 0.3
	stick.anchor_right = 0.55
	stick.anchor_bottom = 1.0
	_root.add_child(stick)

	brake_pad = BrakePad.new()
	brake_pad.anchor_left = 0.6
	brake_pad.anchor_top = 0.3
	brake_pad.anchor_right = 1.0
	brake_pad.anchor_bottom = 1.0
	_root.add_child(brake_pad)

	var smiles_title := UIKit.outlined_label("Smiles", 28, Color.WHITE, Color("#2d3142"), 8)
	smiles_title.position = Vector2(24, 12)
	_root.add_child(smiles_title)
	smile_bar = ProgressBar.new()
	smile_bar.position = Vector2(24, 52)
	smile_bar.custom_minimum_size = Vector2(380, 30)
	smile_bar.size = Vector2(380, 30)
	smile_bar.min_value = 0
	smile_bar.max_value = 100
	smile_bar.show_percentage = false
	_bar_fill = UIKit.flat(Color("#2a9d8f"), 10)
	smile_bar.add_theme_stylebox_override("fill", _bar_fill)
	smile_bar.add_theme_stylebox_override("background", UIKit.flat(Color(1, 1, 1, 0.7), 10))
	_root.add_child(smile_bar)

	mood_label = UIKit.outlined_label("", 28, Color.WHITE, Color("#2d3142"), 8)
	mood_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	mood_label.offset_left = -300
	mood_label.offset_right = 300
	mood_label.offset_top = 14
	mood_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(mood_label)

	var right := HBoxContainer.new()
	right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right.offset_left = -320
	right.offset_right = -20
	right.offset_top = 12
	right.alignment = BoxContainer.ALIGNMENT_END
	right.add_theme_constant_override("separation", 16)
	_root.add_child(right)
	score_label = UIKit.outlined_label("0", 40, Color.WHITE, Color("#2d3142"), 10)
	score_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right.add_child(score_label)
	var pause_btn := UIKit.button("II", func() -> void: pause_requested.emit(), Vector2(76, 68))
	right.add_child(pause_btn)

	popup_label = UIKit.outlined_label("", 56, Color.WHITE, Color("#2d3142"), 14)
	popup_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	popup_label.offset_left = -480
	popup_label.offset_right = 480
	popup_label.offset_top = 110
	popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_label.modulate.a = 0.0
	_root.add_child(popup_label)


func set_smiles(v: float) -> void:
	smile_bar.value = v
	var col := Color("#2a9d8f")
	if v < 25.0:
		col = Color("#e63946")
	elif v < 50.0:
		col = Color("#f4a261")
	_bar_fill.bg_color = col


func set_score(s: int) -> void:
	score_label.text = str(s)


func set_mood(text: String) -> void:
	mood_label.text = text


func popup(text: String, color: Color = Color.WHITE) -> void:
	popup_label.text = text
	popup_label.add_theme_color_override("font_color", color)
	popup_label.modulate.a = 1.0
	if _popup_tween:
		_popup_tween.kill()
	_popup_tween = create_tween()
	_popup_tween.tween_interval(1.2)
	_popup_tween.tween_property(popup_label, "modulate:a", 0.0, 0.5)


# ------------------------------------------------------------------ panels
func close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null


func _make_overlay() -> VBoxContainer:
	close_overlay()
	_overlay = Control.new()
	UIKit.full_rect(_overlay)
	var dim := UIKit.color_rect(Color(0, 0, 0, 0.55))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)
	var cc := CenterContainer.new()
	UIKit.full_rect(cc)
	_overlay.add_child(cc)
	var panel := PanelContainer.new()
	cc.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.custom_minimum_size = Vector2(560, 0)
	panel.add_child(vb)
	_root.add_child(_overlay)
	return vb


func show_pause() -> void:
	var vb := _make_overlay()
	vb.add_child(_centered(UIKit.label("Paused", 56)))
	vb.add_child(UIKit.button("Resume", func() -> void: resume_requested.emit(), Vector2(480, 88)))
	var calm := CheckButton.new()
	calm.text = "Calm mode"
	calm.button_pressed = GameState.calm_mode
	calm.add_theme_font_size_override("font_size", 34)
	calm.toggled.connect(func(v: bool) -> void:
		GameState.calm_mode = v
		GameState.changed())
	vb.add_child(calm)
	vb.add_child(UIKit.button("Quit to menu", func() -> void: menu_requested.emit(), Vector2(480, 76)))


func show_fail(parent_title: String) -> void:
	var vb := _make_overlay()
	vb.add_child(_centered(UIKit.label("Let's try again!", 56)))
	var msg := UIKit.label("%s got a little ahead. Take a breath. You can do it." % parent_title, 30)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(500, 0)
	vb.add_child(msg)
	vb.add_child(UIKit.button("Try again", func() -> void: retry_requested.emit(), Vector2(480, 92)))
	vb.add_child(UIKit.button("Menu", func() -> void: menu_requested.emit(), Vector2(480, 76)))


func show_results(stars: int, score: int, can_convince: bool, parent_title: String, favorites: Array[String]) -> void:
	var vb := _make_overlay()
	vb.add_child(_centered(UIKit.label("Nice following!", 58)))
	vb.add_child(UIKit.star_row(stars))
	vb.add_child(_centered(UIKit.label("Score: %d" % score, 38)))

	var treat_box := VBoxContainer.new()
	treat_box.add_theme_constant_override("separation", 10)
	vb.add_child(treat_box)
	if can_convince:
		treat_box.add_child(_centered(UIKit.label("Ask %s for something you love:" % parent_title, 30)))
		for item in favorites:
			var picked := item
			treat_box.add_child(UIKit.button(picked, func() -> void:
				for c in treat_box.get_children():
					c.queue_free()
				var yes := UIKit.label("Yes! %s put %s in the cart." % [parent_title, picked], 32)
				yes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				yes.custom_minimum_size = Vector2(500, 0)
				treat_box.add_child(yes)
				favorite_chosen.emit(picked), Vector2(480, 72)))
	else:
		var tip := UIKit.label("Keep the smiles up next time to earn a treat!", 28, Color("#5a6070"))
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.custom_minimum_size = Vector2(500, 0)
		treat_box.add_child(tip)

	vb.add_child(UIKit.button("Next: checkout", func() -> void: next_requested.emit(), Vector2(480, 84)))
	vb.add_child(UIKit.button("Play again", func() -> void: retry_requested.emit(), Vector2(480, 72)))
	vb.add_child(UIKit.button("Menu", func() -> void: menu_requested.emit(), Vector2(480, 72)))


func _centered(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
