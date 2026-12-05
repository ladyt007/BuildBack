extends TapScreen
## Home phase: unload the car (two methods), then check the haul against the receipt.

const BAGS := 6
const HELPER_EVERY := 2.0

var stage := "choose"   # choose, unload, check, done
var method := ""        # door or team
var car := BAGS
var door := 0
var kitchen := 0
var taps := 0
var helper_t := 0.0
var ticked: Dictionary = {}
var car_checked := false


func _setup() -> void:
	say("How do you want to unload?")


func _process(delta: float) -> void:
	if stage == "unload" and method == "team" and car > 0:
		helper_t += delta
		if helper_t >= HELPER_EVERY:
			helper_t = 0.0
			car -= 1
			kitchen += 1
			_unload_check()
			queue_redraw()


func choose(m: String) -> void:
	method = m
	stage = "unload"
	if m == "door":
		say("Take a bag from the car to the door.")
	else:
		say("%s is carrying too. Tap bags to take them inside." % GameState.parent_title)


func carry_from_car() -> void:
	if car <= 0:
		return
	taps += 1
	car -= 1
	if method == "door":
		door += 1
	else:
		kitchen += 1
	_unload_check()


func carry_from_door() -> void:
	if door <= 0:
		return
	taps += 1
	door -= 1
	kitchen += 1
	_unload_check()


func _unload_check() -> void:
	if car == 0 and door == 0 and stage == "unload":
		stage = "check"
		Sfx.play("good")
		say("Everything is inside! Check the haul against the receipt.")


## Receipt rows are tapped to tick them. One item is still in the car.
func tap_receipt(i: int) -> void:
	var name: String = Checkout.ITEMS[i].name
	if name == "Ice cream" and not car_checked:
		say("No ice cream on the counter! Look in the car.", false)
		Sfx.play("warn")
		return
	ticked[i] = true
	Sfx.play("tap")
	if ticked.size() == Checkout.ITEMS.size():
		stage = "done"
		say("Nothing is missing. Great checking!")
		Sfx.play("win")


func fetch_ice_cream() -> void:
	car_checked = true
	say("Found it under the seat! Now tick it off.")
	Sfx.play("good")


func _on_tap(id) -> void:
	match str(id):
		"menu":
			go_menu()
		"door_m":
			choose("door")
		"team_m":
			choose("team")
		"car":
			if stage == "unload":
				carry_from_car()
		"doorstep":
			if stage == "unload" and method == "door":
				carry_from_door()
		"fetch":
			fetch_ice_cream()
		"fridge":
			GameState.go_to("res://scenes/fridge.tscn")
		_:
			if str(id).begins_with("rec") and stage == "check":
				tap_receipt(int(str(id).substr(3)))


func _render() -> void:
	txt(Vector2(40, 70), "Home!", 52)
	if stage == "choose":
		big_button(Rect2(160, 220, 440, 120), "Doorstep first", "door_m")
		txt(Vector2(160, 380), "Car to the door, then door to kitchen.", 24, Color("#5a6070"))
		big_button(Rect2(680, 220, 440, 120), "Teamwork", "team_m")
		txt(Vector2(680, 380), "Two people carry at the same time.", 24, Color("#5a6070"))
		menu_button()
		return
	if stage == "unload":
		txt(Vector2(60, 200), "Car", 30)
		block(Rect2(40, 220, 300, 300), Color("#9aa5b1"), "", false, "car")
		for i in car:
			block(Rect2(60 + (i % 3) * 90, 240 + (i / 3) * 90, 80, 80), Color("#8c6b4f"))
		if method == "door":
			txt(Vector2(430, 200), "Doorstep", 30)
			block(Rect2(420, 220, 220, 300), Color("#e9e4d4"), "", false, "doorstep")
			for i in door:
				block(Rect2(440 + (i % 2) * 90, 240 + (i / 2) * 90, 80, 80), Color("#8c6b4f"))
		txt(Vector2(760, 200), "Kitchen", 30)
		block(Rect2(740, 220, 480, 300), Color("#f5e6b8"))
		for i in kitchen:
			block(Rect2(760 + (i % 5) * 90, 240 + (i / 5) * 90, 80, 80), Color("#8c6b4f"))
		txt(Vector2(40, 580), "Taps so far: %d" % taps, 26, Color("#5a6070"))
	else:
		txt(Vector2(40, 170), "Receipt", 30)
		for i in Checkout.ITEMS.size():
			var r := Rect2(40, 190 + i * 50, 420, 44)
			var on := ticked.has(i)
			block(r, Color("#d6f5d6") if on else Color("#ffffff"), ("[x] " if on else "[  ] ") + Checkout.ITEMS[i].name, false, "rec%d" % i)
		txt(Vector2(560, 170), "On the counter", 30)
		for i in Checkout.ITEMS.size():
			var here: bool = Checkout.ITEMS[i].name != "Ice cream" or car_checked
			if here:
				block(Rect2(560 + (i % 4) * 150, 190 + (i / 4) * 90, 140, 80), Color(Checkout.ITEMS[i].color), Checkout.ITEMS[i].name)
		if not car_checked:
			big_button(Rect2(560, 500, 300, 70), "Check the car", "fetch")
		if stage == "done":
			big_button(Rect2(900, 500, 340, 80), "To the fridge", "fridge")
	menu_button()
