extends Node
## Builds every hair style x skirt x beard combo for the 3D people and portraits, then loads the customize screen.

func _ready() -> void:
	var ok := true
	var n := 0
	for style in 6:
		for skirt in [false, true]:
			for beard in [false, true]:
				var p := CharacterBuilder.build_person(Color("#d99e6c"), Color("#4a2c1a"), Color.RED, Color.BLUE, style, skirt, beard)
				assert(p.get_child_count() > 5)
				p.free()
				var pt := Portrait.new(0.5)
				pt.set_look(Color("#d99e6c"), Color("#4a2c1a"), Color.RED, style, beard)
				pt.free()
				n += 1
	print("LOOKS OK combos=", n)
	var gs = GameState
	gs.parent_title = "Dad"
	gs.mom.beard = 1
	var scn: Control = load("res://scripts/customize.gd").new()
	add_child(scn)
	await get_tree().process_frame
	await get_tree().process_frame
	print("CUSTOMIZE OK")
	for i in gs.CART_SKINS.size():
		gs.cart_skin = i
		var c := Cart.new()
		add_child(c)
		await get_tree().process_frame
		c.queue_free()
	ok = ok and gs.cart_unlocked(1) and not gs.cart_unlocked(3)
	print("CARTS OK ", ok)
	get_tree().quit(0 if ok else 1)
