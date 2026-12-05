extends Node
## The surprise bathroom stop pauses the store, washes hands, and resumes.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var lvl: Node = load("res://scenes/store_level.tscn").instantiate()
	add_child(lvl)
	await get_tree().process_frame
	await get_tree().process_frame
	lvl._potty()
	var paused_during: bool = get_tree().paused
	var board: ScrubBoard
	for c in lvl.get_children():
		if c is CanvasLayer and c.get_child_count() > 0 and c.get_child(0) is ScrubBoard:
			board = c.get_child(0)
	var ok: bool = paused_during and board != null
	if board:
		board.use_soap()
		for i in 8:
			board.scrub()
	await get_tree().create_timer(1.2).timeout
	ok = ok and not get_tree().paused
	print("paused_during=", paused_during, " paused_after=", get_tree().paused)
	print("RESULT: ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
