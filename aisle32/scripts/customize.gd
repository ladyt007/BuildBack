extends Control
## Lets the family make the characters look like themselves:
## the child can be a boy or a girl, the parent can be Mom, Dad, Grandma and so on.

var _kid: Portrait
var _parent: Portrait
var _parent_edit: LineEdit
var _parent_name_edit: LineEdit
var _updaters: Array[Callable] = []


func _ready() -> void:
	UIKit.full_rect(self)
	add_child(UIKit.color_rect(Color("#bfe3f2")))

	var margin := MarginContainer.new()
	UIKit.full_rect(margin)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	margin.add_child(outer)
	outer.add_child(UIKit.label("My characters", 48))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(cols)
	cols.add_child(_build_column(true))
	cols.add_child(_build_column(false))

	var done := UIKit.button("Done", func() -> void: GameState.go_to("res://scenes/main_menu.tscn"), Vector2(260, 72))
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	outer.add_child(done)
	_refresh()


func _build_column(is_kid: bool) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	vb.add_child(top)
	var portrait := Portrait.new(0.5)
	top.add_child(portrait)

	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 4)
	top.add_child(names)
	names.add_child(UIKit.label("Name" if is_kid else "Parent's name", 24, Color("#5a6070")))
	var edit := _line_edit(GameState.kid_name if is_kid else GameState.parent_name, func(t: String) -> void:
		if is_kid:
			GameState.kid_name = t
		else:
			GameState.parent_name = t)
	names.add_child(edit)

	var look: Dictionary = GameState.james if is_kid else GameState.mom
	if is_kid:
		_kid = portrait
		var cart_names: Array = []
		for i in GameState.CART_SKINS.size():
			var cs: Dictionary = GameState.CART_SKINS[i]
			cart_names.append(cs.name if GameState.cart_unlocked(i) else "%s (%d stars)" % [cs.name, int(cs.stars)])
		vb.add_child(_chip_row("Cart", cart_names, func() -> int: return GameState.cart_skin,
			func(i: int) -> void:
				if GameState.cart_unlocked(i):
					GameState.cart_skin = i))
	else:
		_parent = portrait
		names.add_child(UIKit.label("Title", 24, Color("#5a6070")))
		_parent_edit = _line_edit(GameState.parent_title, func(t: String) -> void: GameState.parent_title = t)
		names.add_child(_parent_edit)
		vb.add_child(_chip_row("Who", GameState.PARENT_TITLES, func() -> int:
			return GameState.PARENT_TITLES.find(GameState.parent_title),
			func(i: int) -> void:
				GameState.parent_title = GameState.PARENT_TITLES[i]
				_parent_edit.text = GameState.parent_title))

	vb.add_child(_swatch_row("Skin", GameState.SKIN_TONES, look, "skin"))
	vb.add_child(_swatch_row("Hair", GameState.HAIR_COLORS, look, "hair"))
	vb.add_child(_swatch_row("Shirt" if is_kid else "Top", GameState.CLOTHES, look, "shirt" if is_kid else "outfit"))
	vb.add_child(_chip_row("Style", GameState.HAIR_STYLES, func() -> int: return int(look.style),
		func(i: int) -> void: look.style = i))
	vb.add_child(_chip_row("Bottom", ["Pants", "Skirt"], func() -> int: return int(look.skirt),
		func(i: int) -> void: look.skirt = i))
	vb.add_child(_swatch_row("Color", GameState.PANTS, look, "pants"))
	if not is_kid:
		vb.add_child(_chip_row("Beard", ["None", "Beard"], func() -> int: return int(look.beard),
			func(i: int) -> void: look.beard = i))
	return panel


func _line_edit(initial: String, on_clean: Callable) -> LineEdit:
	var edit := LineEdit.new()
	edit.max_length = 12
	edit.custom_minimum_size = Vector2(200, 50)
	edit.add_theme_font_size_override("font_size", 28)
	edit.text = initial
	edit.text_changed.connect(func(t: String) -> void:
		var clean := t.strip_edges()
		if clean == "":
			return
		on_clean.call(clean)
		GameState.save_settings())
	return edit


func _swatch_row(title: String, colors: Array[Color], target: Dictionary, key: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var l := UIKit.label(title, 24)
	l.custom_minimum_size = Vector2(84, 0)
	row.add_child(l)
	var flow := _flow()
	row.add_child(flow)
	var buttons: Array[Button] = []
	for i in colors.size():
		var b := UIKit.swatch(colors[i], int(target[key]) == i, 40)
		var idx := i
		b.pressed.connect(func() -> void:
			target[key] = idx
			GameState.save_settings()
			Sfx.play("tap")
			_refresh())
		flow.add_child(b)
		buttons.append(b)
	_updaters.append(func() -> void:
		for i in buttons.size():
			UIKit.style_swatch(buttons[i], colors[i], int(target[key]) == i))
	return row


func _chip_row(title: String, options: Array, get_sel: Callable, set_sel: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var l := UIKit.label(title, 24)
	l.custom_minimum_size = Vector2(84, 0)
	row.add_child(l)
	var flow := _flow()
	row.add_child(flow)
	var chips: Array[Button] = []
	for i in options.size():
		var c := UIKit.chip(str(options[i]), get_sel.call() == i)
		c.add_theme_font_size_override("font_size", 20)
		var idx := i
		c.pressed.connect(func() -> void:
			set_sel.call(idx)
			GameState.save_settings()
			Sfx.play("tap")
			_refresh())
		flow.add_child(c)
		chips.append(c)
	_updaters.append(func() -> void:
		for i in chips.size():
			UIKit.style_chip(chips[i], get_sel.call() == i))
	return row


func _flow() -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	return flow


func _refresh() -> void:
	for u in _updaters:
		u.call()
	var j: Dictionary = GameState.james
	_kid.set_look(GameState.SKIN_TONES[j.skin], GameState.HAIR_COLORS[j.hair],
		GameState.CLOTHES[j.shirt], int(j.style))
	var m: Dictionary = GameState.mom
	_parent.set_look(GameState.SKIN_TONES[m.skin], GameState.HAIR_COLORS[m.hair],
		GameState.CLOTHES[m.outfit], int(m.style), int(m.beard) == 1)
