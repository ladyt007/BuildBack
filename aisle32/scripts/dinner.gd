extends TapScreen
## The reward scene: wash up, sit down, eat the favorite food you earned, then wipe the sticky table.

const BITES := 4

var stage := "wash"    # wash, choose, eat, wipe, done
var board: ScrubBoard
var food := ""
var bites := 0


func _setup() -> void:
	_start_wash()


func _start_wash() -> void:
	board = ScrubBoard.new()
	board.title = "Wash up for dinner"
	board.intro = "Dinner is ready! Wash your hands first."
	board.show_menu = false
	add_child(board)
	board.cleaned.connect(func() -> void:
		await get_tree().create_timer(0.8).timeout
		_remove_board()
		stage = "choose"
		say("Sit down. What are you having?")
		queue_redraw())


func _start_wipe() -> void:
	board = ScrubBoard.new()
	board.title = "Wipe the sticky table"
	board.surfaces = [Rect2(380, 220, 520, 280)]
	board.surface_color = Color("#d9b382")
	board.blob_color = Color("#e0a030")
	board.blob_count = 14
	board.blob_eyes = false
	board.needs_soap = false
	board.rub_label = "Wipe (tap or rub)"
	board.done_label = "Table's done!"
	board.intro = "Sticky spots! Rub them away."
	board.early_text = "%d sticky spots left."
	board.show_menu = false
	add_child(board)
	board.cleaned.connect(func() -> void:
		await get_tree().create_timer(0.8).timeout
		_remove_board()
		stage = "done"
		GameState.days_done += 1
		GameState.save_settings()
		Sfx.play("win")
		say("The whole day is done. Great job, %s!" % GameState.kid_name)
		queue_redraw())


func _remove_board() -> void:
	if is_instance_valid(board):
		board.queue_free()
	board = null


func choose_food(name: String) -> void:
	food = name
	stage = "eat"
	bites = 0
	say("Yum! Tap the plate to take a bite.")


func take_bite() -> void:
	if stage != "eat":
		return
	bites += 1
	Sfx.play("pop")
	if bites >= BITES:
		stage = "wipe"
		say("All gone! Now the table is sticky.")
		_start_wipe()


func _on_tap(id) -> void:
	var s := str(id)
	if s == "menu":
		go_menu()
	elif s.begins_with("food") and stage == "choose":
		choose_food(GameState.favorites[int(s.substr(4))])
	elif s == "plate":
		take_bite()


func _render() -> void:
	if board != null:
		return
	txt(Vector2(40, 70), "Dinner time", 52)
	if stage == "choose":
		for i in GameState.favorites.size():
			big_button(Rect2(40, 200 + i * 100, 420, 80), GameState.favorites[i], "food%d" % i)
	elif stage == "eat":
		var left := 1.0 - float(bites) / BITES
		draw_circle(Vector2(640, 380), 170, Color("#ffffff"))
		draw_circle(Vector2(640, 380), 170, Color("#b8c4cc"), false, 6.0)
		draw_circle(Vector2(640, 380), 120.0 * maxf(left, 0.05), Color("#f4a261"))
		txt(Vector2(540, 600), food, 32)
		tappable(Rect2(470, 210, 340, 340), "plate")
	elif stage == "done":
		txt(Vector2(300, 360), "Everything is done!", 56)
		big_button(Rect2(480, 460, 320, 80), "Back to menu", "menu")
	if stage != "done":
		menu_button()
