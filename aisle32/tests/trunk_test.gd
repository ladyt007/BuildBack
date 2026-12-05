extends Node
## Rules checks plus a full solve of the trunk.

func _ready() -> void:
	var t: Control = load("res://scenes/trunk_pack.tscn").instantiate()
	add_child(t)
	await get_tree().process_frame
	var ok := true
	# eggs (id 5) on the floor, then a bag over them must be refused
	assert(t.try_place(5, 0) == "")
	var msg: String = t.try_place(1, 0)   # 2x2 over eggs
	print("on eggs: ", msg)
	ok = ok and msg.begins_with("Careful")
	assert(t.grid[4][0] == 5)
	# undo removes it
	t.undo_last()
	ok = ok and t.grid[4][0] == -1
	# solve: place big pieces left to right on the floor, fragile on top
	var order := [[0, 0], [1, 4], [2, 6], [3, 5], [4, 2]]
	var results := []
	for pair in order:
		results.append(t.try_place(pair[0], pair[1]))
	print("placements: ", results)
	print("remaining unplaced: ", t.tray.filter(func(p): return not p.placed).map(func(p): return p.name))
	# place fragile last on free spots
	for id in [6, 5]:
		for col in 8:
			var cells = t.tray[id].cells
			var row: int = t.landing_row(cells, col)
			if row >= 0 and t.try_place(id, col) == "":
				break
	print("done=", t.done, " moves=", t.moves)
	ok = ok and t.done
	print("RESULT: ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
