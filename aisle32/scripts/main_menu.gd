extends Control

var _overlay: Control


func _ready() -> void:
	UIKit.full_rect(self)
	add_child(UIKit.color_rect(Color("#bfe3f2")))

	var floor_rect := ColorRect.new()
	floor_rect.color = Color("#f5e6b8")
	floor_rect.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	floor_rect.offset_top = -190
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(floor_rect)

	_floating_products()

	var center := CenterContainer.new()
	UIKit.full_rect(center)
	add_child(center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vb)

	var title := UIKit.outlined_label("AISLE 32", 120, Color("#e63946"), Color.WHITE, 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)
	var sub := UIKit.label("Follow along. Shop smart. Have fun.", 38)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(sub)
	vb.add_child(Control.new())

	vb.add_child(UIKit.button("Play", _on_play, Vector2(420, 96)))
	vb.add_child(UIKit.button("My characters", _on_customize, Vector2(420, 84)))
	vb.add_child(UIKit.button("Settings", _on_settings, Vector2(420, 84)))
	if not OS.has_feature("mobile") and not OS.has_feature("web"):
		vb.add_child(UIKit.button("Quit", func() -> void: get_tree().quit(), Vector2(420, 72)))

	for child in vb.get_children():
		if child is Button:
			(child as Button).size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	Sfx.play_music()


func _floating_products() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 32
	var colors := [Color("#e63946"), Color("#f4a261"), Color("#2a9d8f"), Color("#457b9d"), Color("#f1c40f"), Color("#8e44ad")]
	for i in 14:
		var r := Panel.new()
		var s := rng.randf_range(44.0, 84.0)
		r.size = Vector2(s, s * rng.randf_range(0.9, 1.5))
		# Keep the floating boxes to the sides so they never cover the title or buttons.
		var x := rng.randf_range(20.0, 300.0) if i % 2 == 0 else rng.randf_range(920.0, 1200.0)
		r.position = Vector2(x, rng.randf_range(40.0, 560.0))
		var sb := UIKit.flat(colors[i % colors.size()], 10)
		sb.border_color = Color(0, 0, 0, 0.15)
		sb.border_width_bottom = 6
		r.add_theme_stylebox_override("panel", sb)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.modulate = Color(1, 1, 1, 0.8)
		add_child(r)
		if not GameState.reduced_motion:
			var d := rng.randf_range(1.2, 2.4)
			var tw := create_tween().set_loops()
			tw.tween_property(r, "position:y", r.position.y - 22.0, d).set_trans(Tween.TRANS_SINE)
			tw.tween_property(r, "position:y", r.position.y, d).set_trans(Tween.TRANS_SINE)


func _on_play() -> void:
	GameState.go_to("res://scenes/morning.tscn")


func _on_customize() -> void:
	GameState.go_to("res://scenes/customize.tscn")


func _on_settings() -> void:
	if _overlay:
		return
	_overlay = Control.new()
	UIKit.full_rect(_overlay)
	var dim := UIKit.color_rect(Color(0, 0, 0, 0.5))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)
	var cc := CenterContainer.new()
	UIKit.full_rect(cc)
	_overlay.add_child(cc)
	var panel := SettingsPanel.new()
	panel.closed.connect(func() -> void:
		_overlay.queue_free()
		_overlay = null)
	cc.add_child(panel)
	add_child(_overlay)
