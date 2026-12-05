extends Node
## Checkout bagging rules, unloading flow and fridge flow.

func _ready() -> void:
	var ok := true
	var c: Control = load("res://scenes/checkout.tscn").instantiate()
	add_child(c)
	await get_tree().process_frame
	ok = ok and c.try_bag(6, 0).begins_with("Milk")            # cold item in a normal bag
	ok = ok and c.try_bag(2, 0) == ""                          # cereal first
	ok = ok and c.try_bag(0, 0).begins_with("Heavy")           # heavy after light refused
	ok = ok and c.try_bag(0, 1) == ""                          # cans in bag 2
	ok = ok and c.try_bag(4, 1) == ""                          # eggs on top
	ok = ok and c.try_bag(1, 1).begins_with("That would squish")
	ok = ok and c.try_bag(2, 2).begins_with("The cold bag")
	# dead end: water has nowhere to go until we take something back out
	ok = ok and c.try_bag(1, 0).begins_with("Heavy") and c.try_bag(1, 1).begins_with("That would squish")
	c.pop(1)    # eggs out
	c.pop(0)    # cereal out
	for pair in [[1, 0], [3, 0], [5, 1], [6, 2], [7, 2], [8, 2]]:
		var m: String = c.try_bag(pair[0], pair[1])
		if m != "":
			print("bag step ", pair, " -> ", m)
	ok = ok and c.try_bag(2, 0) == "" and c.try_bag(4, 0) == ""
	c.bagged = c.bagged
	c._check_done()
	print("checkout done=", c.done, " bagged=", c.bagged.size())
	ok = ok and c.done

	var h: Control = load("res://scenes/home.tscn").instantiate()
	add_child(h)
	await get_tree().process_frame
	h.choose("door")
	for i in 6:
		h.carry_from_car()
	for i in 6:
		h.carry_from_door()
	ok = ok and h.stage == "check" and h.taps == 12
	for i in Checkout.ITEMS.size():
		h.tap_receipt(i)
	ok = ok and h.stage == "check"          # ice cream blocks it
	h.fetch_ice_cream()
	h.tap_receipt(7)
	ok = ok and h.stage == "done"
	var h2: Control = load("res://scenes/home.tscn").instantiate()
	add_child(h2)
	await get_tree().process_frame
	h2.choose("team")
	for i in 3:
		h2.carry_from_car()
	h2.helper_t = 99.0
	h2._process(0.1)
	h2._process(0.1)
	print("team: car=", h2.car, " kitchen=", h2.kitchen, " taps=", h2.taps)
	ok = ok and h2.taps == 3 and h2.kitchen >= 4

	var f: Control = load("res://scenes/fridge.tscn").instantiate()
	add_child(f)
	await get_tree().process_frame
	ok = ok and f.stage == "gloves"
	f._on_tap("old0")
	ok = ok and f.stage == "gloves"
	f.put_on_gloves()
	ok = ok and f.decide(4, true).begins_with("That one is still good")
	ok = ok and f.decide(0, false).begins_with("Sniff")
	ok = ok and f.is_stinky(1) and f.is_stinky(2) and not f.is_stinky(0)
	f._t = 1.3
	f.queue_redraw()
	for i in f.OLD.size():
		f.decide(i, f.is_expired(i))
	f.wipe(); f.wipe(); f.wipe()
	ok = ok and f.stage == "trash"
	f.take_out_trash()
	f.scrub()
	ok = ok and f.scrubs == 0
	f.use_soap()
	f.scrub()
	f.scrub()
	f.queue_redraw()
	await get_tree().process_frame
	ok = ok and f.germs.size() == f.germ_total - 6 and f.stage == "wash"
	f.hands_up()
	ok = ok and f.stage == "wash"          # still germs: not done yet
	f.scrub_at(f.germs[0])
	for i in 4:
		f.scrub()
	ok = ok and f.stage == "pack" and f.trashed == 4 and f.germs.is_empty()
	ok = ok and f.try_pack(2, "top") != ""
	for pair in [[0, "middle"], [1, "top"], [2, "bottom"], [3, "drawer"], [4, "freezer"]]:
		ok = ok and f.try_pack(pair[0], pair[1]) == ""
	print("fridge stage=", f.stage, " date today=", f.date_text(0))
	ok = ok and f.stage == "done"
	# render each screen once to catch draw errors
	for s in [c, h, h2, f]:
		s.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	# shower: leaving early makes the parent faint, scrubbing clears the mud
	var sh: Control = load("res://scenes/shower.tscn").instantiate()
	sh.navigate = false
	add_child(sh)
	await get_tree().process_frame
	sh.hands_up()
	ok = ok and sh.parent_face.state in ["faint", "notice"]
	sh.use_soap()
	var guard := 0
	while not sh.finished and guard < 20:
		sh.scrub()
		guard += 1
	ok = ok and sh.finished
	# dinner: wash, choose, eat, wipe
	var d: Control = load("res://scenes/dinner.tscn").instantiate()
	add_child(d)
	await get_tree().process_frame
	ok = ok and d.stage == "wash"
	d.board.use_soap()
	for i in 8:
		d.board.scrub()
	await get_tree().create_timer(1.0).timeout
	ok = ok and d.stage == "choose"
	d.choose_food("Cookies")
	for i in 4:
		d.take_bite()
	ok = ok and d.stage == "wipe"
	for i in 8:
		d.board.scrub()
	await get_tree().create_timer(1.0).timeout
	print("dinner stage=", d.stage, " days_done=", GameState.days_done)
	ok = ok and d.stage == "done" and GameState.days_done >= 1
	print("RESULT: ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
