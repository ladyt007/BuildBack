class_name Checkout
extends TapScreen
## Checkout and bagging: tap an item, then tap a bag.
## Heavy things go in first, eggs and bread go on top, cold things share the cold bag.
## Also shows the running total next to the budget so the numbers feel real.

const BUDGET := 45
const BAG_CAP := 4

# kind: heavy, light, fragile, cold
const ITEMS := [
	{"name": "Cans", "price": 6, "kind": "heavy", "color": "#e63946"},
	{"name": "Water", "price": 5, "kind": "heavy", "color": "#457b9d"},
	{"name": "Cereal", "price": 4, "kind": "light", "color": "#f4a261"},
	{"name": "Chips", "price": 3, "kind": "light", "color": "#f1c40f"},
	{"name": "Eggs", "price": 4, "kind": "fragile", "color": "#fff3b0"},
	{"name": "Bread", "price": 3, "kind": "fragile", "color": "#d9b382"},
	{"name": "Milk", "price": 4, "kind": "cold", "color": "#e8f4f8"},
	{"name": "Ice cream", "price": 5, "kind": "cold", "color": "#ffc8dd"},
	{"name": "Chicken", "price": 9, "kind": "cold", "color": "#ffadad"},
]
const BAG_NAMES := ["Bag 1", "Bag 2", "Cold bag"]

signal finished(stars: int)

var bags: Array = [[], [], []]       # item indexes, bottom to top
var bagged: Dictionary = {}
var selected := -1
var done := false
var mistakes := 0


func _setup() -> void:
	say("Tap an item, then tap a bag.")


## Returns "" if the item went in, otherwise a kind reason.
func try_bag(item: int, bag: int) -> String:
	var it: Dictionary = ITEMS[item]
	var contents: Array = bags[bag]
	var is_cold_bag := bag == 2
	if it.kind == "cold" and not is_cold_bag:
		return "%s is cold. Use the cold bag!" % it.name
	if it.kind != "cold" and is_cold_bag:
		return "The cold bag is only for cold things."
	if contents.size() >= BAG_CAP:
		return "That bag is full. Try another one."
	if not contents.is_empty() and ITEMS[contents.back()].kind == "fragile" and it.kind != "fragile":
		return "That would squish the %s. Eggs and bread go on top!" % ITEMS[contents.back()].name
	if it.kind == "heavy" and contents.any(func(i): return ITEMS[i].kind == "light"):
		return "Heavy things go in first, on the bottom."
	contents.append(item)
	bagged[item] = true
	return ""


## Take the top item back out of a bag, so no one gets stuck.
func pop(bag: int) -> void:
	if bags[bag].is_empty():
		return
	var item: int = bags[bag].pop_back()
	bagged.erase(item)
	say("Took the %s back out." % ITEMS[item].name)


func total() -> int:
	var t := 0
	for i in ITEMS.size():
		t += ITEMS[i].price
	return t


func _on_tap(id) -> void:
	if done:
		if id == "next":
			GameState.go_to("res://scenes/trunk_pack.tscn")
		elif id == "menu":
			go_menu()
		return
	if id is String and id == "menu":
		go_menu()
	elif id is String and id.begins_with("item"):
		selected = int(id.substr(4))
		Sfx.play("tap")
		say("Which bag for the %s?" % ITEMS[selected].name)
	elif id is String and id.begins_with("pop") and selected < 0:
		pop(int(id.substr(3)))
	elif id is String and (id.begins_with("bag") or id.begins_with("pop")) and selected >= 0:
		var msg := try_bag(selected, int(id.substr(3)))
		if msg == "":
			Sfx.play("good")
			selected = -1
			say("Nice!")
			_check_done()
		else:
			mistakes += 1
			Sfx.play("warn")
			say(msg, false)


func _check_done() -> void:
	if bagged.size() < ITEMS.size():
		return
	done = true
	var stars := 3 if mistakes <= 2 else (2 if mistakes <= 5 else 1)
	if total() > BUDGET:
		stars = maxi(1, stars - 1)
	GameState.checkout_wins += 1
	GameState.save_settings()
	Sfx.play("win")
	say("All bagged! Total $%d of $%d." % [total(), BUDGET])
	finished.emit(stars)


func _render() -> void:
	txt(Vector2(40, 70), "Checkout", 52)
	# receipt
	var under := total() <= BUDGET
	txt(Vector2(900, 70), "Total $%d  Budget $%d" % [total(), BUDGET], 28,
		Color("#2a7f3f") if under else Color("#b5382b"))
	# belt items
	txt(Vector2(40, 170), "On the belt", 24, Color("#5a6070"))
	var n := 0
	for i in ITEMS.size():
		if bagged.has(i):
			continue
		var r := Rect2(40 + (n % 5) * 150, 190 + (n / 5) * 100, 140, 86)
		block(r, Color(ITEMS[i].color), "%s $%d" % [ITEMS[i].name, ITEMS[i].price], selected == i, "item%d" % i)
		n += 1
	# bags
	for b in 3:
		var base := Rect2(40 + b * 300, 400, 270, 220)
		draw_rect(base, Color("#8c6b4f") if b < 2 else Color("#7aa6c2"))
		draw_rect(base, Color(0, 0, 0, 0.35), false, 4.0)
		txt(base.position + Vector2(10, -8), BAG_NAMES[b], 26)
		for k in bags[b].size():
			var it: Dictionary = ITEMS[bags[b][k]]
			var ir := Rect2(base.position.x + 10, base.position.y + base.size.y - 50 * (k + 1) - 6, 250, 44)
			block(ir, Color(it.color), it.name, false, ("pop%d" % b) if k == bags[b].size() - 1 else null)
		tappable(base, "bag%d" % b)
	if done:
		big_button(Rect2(940, 530, 300, 80), "Load the car", "next")
	txt_wrap(Vector2(940, 410), "Heavy first. Eggs and bread on top. Tap the top item in a bag to take it out.", 300, 22, Color("#5a6070"))
	menu_button()
