class_name SettingsPanel
extends PanelContainer
## Parent and player options. Used from the main menu and the pause screen.

signal closed


func _ready() -> void:
	custom_minimum_size = Vector2(820, 0)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	add_child(vb)
	vb.add_child(UIKit.label("Settings", 46))

	_toggle(vb, "Calm mode", "Slower cart, longer warnings, and no failing.",
		GameState.calm_mode, func(v: bool) -> void: GameState.calm_mode = v)
	_toggle(vb, "Reduce motion", "No camera sway or screen shake.",
		GameState.reduced_motion, func(v: bool) -> void: GameState.reduced_motion = v)
	_toggle(vb, "Silly smell clouds", "Cartoon green clouds in the morning routine. Turn off for a gentler version.",
		GameState.smell_effects, func(v: bool) -> void: GameState.smell_effects = v)
	_toggle(vb, "Brand-free mode", "Hides any sponsor logos and products.",
		GameState.brand_free, func(v: bool) -> void: GameState.brand_free = v)

	_slider(vb, "Music", GameState.music_volume, func(v: float) -> void: GameState.music_volume = v)
	_slider(vb, "Sounds", GameState.sfx_volume, func(v: float) -> void: GameState.sfx_volume = v)

	var done := UIKit.button("Done", func() -> void: closed.emit(), Vector2(260, 76))
	vb.add_child(done)


func _toggle(parent: Control, title: String, desc: String, value: bool, setter: Callable) -> void:
	var box := VBoxContainer.new()
	var cb := CheckButton.new()
	cb.text = title
	cb.button_pressed = value
	cb.add_theme_font_size_override("font_size", 32)
	cb.toggled.connect(func(v: bool) -> void:
		setter.call(v)
		GameState.changed()
		Sfx.play("tap"))
	box.add_child(cb)
	var d := UIKit.label(desc, 22, Color("#5a6070"))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(740, 0)
	box.add_child(d)
	parent.add_child(box)


func _slider(parent: Control, title: String, value: float, setter: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var l := UIKit.label(title, 32)
	l.custom_minimum_size = Vector2(160, 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(480, 44)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v: float) -> void:
		setter.call(v)
		GameState.changed())
	row.add_child(s)
	parent.add_child(row)
