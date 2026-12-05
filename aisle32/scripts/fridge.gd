extends TapScreen
## Fridge phase: clean out the old food (check the dates, wipe the spill), then pack the new groceries
## where they belong. Nothing here can fail; wrong picks get a kind explanation.

const DAY := 86400
const OLD := [
	{"name": "Old milk", "offset": -12, "color": "#e8f4f8"},
	{"name": "Fuzzy cheese", "offset": -30, "color": "#9bc53d", "mold": true, "stink": true},
	{"name": "Rotten veggies", "offset": -20, "color": "#6b7f3a", "stink": true},
	{"name": "Leftovers", "offset": -6, "color": "#d4a373"},
	{"name": "Yogurt", "offset": 14, "color": "#ffd6e0"},
	{"name": "Juice", "offset": 20, "color": "#ffb347"},
]
# new item, correct zones
const NEW := [
	{"name": "Milk", "color": "#e8f4f8", "zones": ["top", "middle"], "why": "Milk likes the middle, where it stays cold."},
	{"name": "Eggs", "color": "#fff3b0", "zones": ["top", "middle"], "why": "Eggs stay safe on a shelf."},
	{"name": "Chicken", "color": "#ffadad", "zones": ["bottom"], "why": "Raw chicken goes on the bottom so it cannot drip on other food."},
	{"name": "Broccoli", "color": "#52b788", "zones": ["drawer"], "why": "Veggies go in the drawer."},
	{"name": "Ice cream", "color": "#ffc8dd", "zones": ["freezer"], "why": "Ice cream goes in the freezer."},
]
const ZONES := ["top", "middle", "bottom", "drawer", "freezer"]

var stage := "gloves"       # gloves, clean, trash, wash, pack, done
var trashed := 0
var soap := false
var scrubs := 0
var germs: Array[Vector2] = []
var germ_total := 18
var hands_rect: Array[Rect2] = [Rect2(380, 200, 250, 330), Rect2(680, 200, 250, 330)]
var gone: Dictionary = {}
var kept: Dictionary = {}
var inspect := -1
var spill_left := 3
var packed: Dictionary = {}  # new index -> zone
var selected := -1
var today := 0
var _t := 0.0


func _setup() -> void:
	today = int(Time.get_unix_time_from_system())
	say("Gloves first! Old food is yucky to touch.")


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT != 0:
		scrub_at(event.position)
	else:
		super._gui_input(event)


func _process(delta: float) -> void:
	if stage == "wash" and not GameState.reduced_motion:
		_t += delta
		queue_redraw()
	elif stage == "clean" and GameState.smell_effects and not GameState.reduced_motion:
		_t += delta
		queue_redraw()


func is_stinky(i: int) -> bool:
	return OLD[i].has("stink")


## Green wisps rising off the item, so it is obvious without reading anything.
func _vapor(r: Rect2) -> void:
	if not GameState.smell_effects:
		draw_rect(r.grow(-6), Color(0.45, 0.8, 0.2, 0.25))
		return
	for k in 5:
		var phase := fmod(_t * 0.7 + k * 0.2, 1.0)
		var x := r.position.x + 30.0 + k * 28.0 + sin((_t + k) * 2.5) * 10.0
		var y := r.position.y + 6.0 - phase * 70.0
		draw_circle(Vector2(x, y), 10.0 + phase * 8.0, Color(0.45, 0.85, 0.2, 0.55 * (1.0 - phase)))
	draw_rect(r.grow(-4), Color(0.45, 0.8, 0.2, 0.18))


func date_text(offset: int) -> String:
	var d := Time.get_date_dict_from_unix_time(today + offset * DAY)
	return "%s %d" % [["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][d.month], d.day]


func is_expired(i: int) -> bool:
	return OLD[i].offset < 0


## Returns "" if the choice was right, else a kind message.
func decide(i: int, toss: bool) -> String:
	if toss and not is_expired(i):
		return "That one is still good. We will keep it."
	if not toss and is_expired(i):
		return "Sniff... that one is past its date! Toss it."
	if toss:
		gone[i] = true
	else:
		kept[i] = true
	inspect = -1
	_clean_check()
	return ""


func put_on_gloves() -> void:
	stage = "clean"
	Sfx.play("good")
	say("Gloves on. Tap something to check it.")


func _make_germs() -> void:
	germs.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for k in germ_total:
		var r: Rect2 = hands_rect[k % 2]
		germs.append(r.position + Vector2(rng.randf_range(30.0, r.size.x - 30.0), rng.randf_range(30.0, r.size.y - 30.0)))


func take_out_trash() -> void:
	trashed = gone.size()
	stage = "wash"
	_make_germs()
	Sfx.play("good")
	say("Trash is out! Gloves off. Look at those germs! Wash them away.")


func use_soap() -> void:
	soap = true
	say("Soapy hands. Scrub, scrub, scrub!")


## One tap-scrub rubs off about a sixth of the germs. Dragging over the hands rubs off the ones under your finger.
func scrub() -> void:
	if not soap:
		say("Get some soap first.", false)
		return
	scrubs += 1
	Sfx.play("tap")
	var per := int(ceil(float(germ_total) / 6.0))
	for k in per:
		if not germs.is_empty():
			germs.remove_at(germs.size() - 1)
	_wash_check()


func scrub_at(pos: Vector2) -> void:
	if not soap or stage != "wash":
		return
	for i in range(germs.size() - 1, -1, -1):
		if germs[i].distance_to(pos) < 46.0:
			germs.remove_at(i)
	_wash_check()
	queue_redraw()


func _wash_check() -> void:
	if germs.is_empty() and stage == "wash":
		stage = "pack"
		Sfx.play("good")
		say("Squeaky clean hands! Now pack the groceries. Tap one, then tap where it goes.")


## Hands up, "I'm done": only works once every germ is gone.
func hands_up() -> void:
	if not germs.is_empty():
		say("Still yucky! %d germs left on your hands. Keep scrubbing." % germs.size(), false)
		Sfx.play("warn")
	else:
		_wash_check()


func wipe() -> void:
	if spill_left > 0:
		spill_left -= 1
		_clean_check()


func _clean_check() -> void:
	if stage != "clean" or spill_left > 0:
		return
	for i in OLD.size():
		if not gone.has(i) and not kept.has(i):
			return
	stage = "trash"
	Sfx.play("good")
	say("Fridge is clean! Now take the trash out.")


func try_pack(item: int, zone: String) -> String:
	if not zone in NEW[item].zones:
		return NEW[item].why
	packed[item] = zone
	if packed.size() == NEW.size():
		stage = "done"
		GameState.home_wins += 1
		GameState.save_settings()
		Sfx.play("win")
	return ""


func _on_tap(id) -> void:
	var s := str(id)
	if s == "menu":
		go_menu()
	elif s == "dinner":
		GameState.go_to("res://scenes/dinner.tscn")
	elif s == "gloves" and stage == "gloves":
		put_on_gloves()
	elif stage == "gloves":
		say("Gloves first!", false)
	elif s == "trash" and stage == "trash":
		take_out_trash()
	elif stage == "wash":
		if s == "soap":
			use_soap()
		elif s == "scrub":
			scrub()
		elif s == "done":
			hands_up()
	elif stage == "clean":
		if s.begins_with("old"):
			inspect = int(s.substr(3))
			var it: Dictionary = OLD[inspect]
			if is_stinky(inspect):
				say("Phew! %s is rotten. Nobody should eat that. Toss it!" % it.name)
			else:
				say("%s. Use by %s. Today is %s." % [it.name, date_text(it.offset), date_text(0)])
			Sfx.play("tap")
		elif s == "toss" or s == "keep":
			if inspect < 0:
				return
			var msg := decide(inspect, s == "toss")
			if msg != "":
				say(msg, false)
				Sfx.play("warn")
		elif s == "spill":
			wipe()
	elif stage == "pack":
		if s.begins_with("new"):
			selected = int(s.substr(3))
			say("Where does the %s go?" % NEW[selected].name)
		elif s.begins_with("zone") and selected >= 0:
			var msg := try_pack(selected, s.substr(4))
			if msg == "":
				say("Perfect!" if stage != "done" else "Dinner is ready to cook. You did the whole day!")
				selected = -1
			else:
				say(msg, false)
				Sfx.play("warn")


func _zone_rect(z: String) -> Rect2:
	match z:
		"top": return Rect2(420, 160, 400, 90)
		"middle": return Rect2(420, 260, 400, 90)
		"bottom": return Rect2(420, 360, 400, 90)
		"drawer": return Rect2(420, 460, 400, 90)
		_: return Rect2(840, 160, 380, 120)


func _render() -> void:
	txt(Vector2(40, 70), "The fridge", 52)
	# fridge body
	draw_rect(Rect2(400, 140, 840, 430), Color("#dfe6ea"))
	draw_rect(Rect2(400, 140, 840, 430), Color("#4b4f5c"), false, 6.0)
	for z in ZONES:
		var r := _zone_rect(z)
		draw_rect(r, Color("#eef3f6") if z != "freezer" else Color("#cfe8f3"))
		draw_rect(r, Color(0, 0, 0, 0.25), false, 3.0)
		txt(r.position + Vector2(8, 24), z.capitalize(), 20, Color("#5a6070"))
		if stage == "pack":
			tappable(r, "zone" + z)
	if stage == "gloves":
		big_button(Rect2(40, 200, 300, 80), "Put on gloves", "gloves")
	elif stage == "trash":
		txt(Vector2(40, 190), "%d things in the trash bag" % gone.size(), 26)
		block(Rect2(40, 220, 200, 200), Color("#2d3142"), "Trash bag", false, "trash")
		big_button(Rect2(40, 450, 300, 70), "Take it out", "trash")
	elif stage == "wash":
		txt(Vector2(40, 190), "Wash your hands", 30)
		big_button(Rect2(40, 220, 300, 80), "Soap" if not soap else "Soap on!", "soap")
		block(Rect2(40, 320, 300, 80), Color("#9ad1f5"), "Scrub (tap or rub)", false, "scrub")
		big_button(Rect2(40, 420, 300, 80), "Hands up, done!", "done")
		var skin: Color = GameState.SKIN_TONES[GameState.james.skin]
		for r in hands_rect:
			draw_rect(r, skin)
			draw_rect(r, skin.darkened(0.3), false, 4.0)
			if soap:
				for k in 6:
					draw_circle(r.position + Vector2(40 + k * 36, 60 + (k % 3) * 90), 22, Color(1, 1, 1, 0.55))
		for i in germs.size():
			var gp: Vector2 = germs[i] + (Vector2(sin(_t * 4.0 + i), cos(_t * 3.0 + i * 2.0)) * 4.0 if not GameState.reduced_motion else Vector2.ZERO)
			draw_circle(gp, 20, Color("#5a8f29"))
			draw_circle(gp + Vector2(-6, -4), 3.5, Color.WHITE)
			draw_circle(gp + Vector2(6, -4), 3.5, Color.WHITE)
			for h in 6:
				var ang := h * TAU / 6.0
				draw_line(gp + Vector2(cos(ang), sin(ang)) * 18, gp + Vector2(cos(ang), sin(ang)) * 27, Color("#5a8f29"), 3.0)
	elif stage == "clean":
		var n := 0
		for i in OLD.size():
			if gone.has(i):
				continue
			var r := Rect2(430 + (n % 2) * 190, 200 + (n / 2) * 85, 175, 72)
			block(r, Color(OLD[i].color), OLD[i].name, inspect == i, "old%d" % i)
			if is_stinky(i) and not kept.has(i):
				_vapor(r)
			n += 1
		if spill_left > 0:
			var sp := Rect2(860, 400, 140 + spill_left * 20, 40)
			draw_rect(sp, Color(0.75, 0.55, 0.2, 0.7))
			tappable(sp.grow(20), "spill")
			txt(Vector2(850, 480), "Tap the spill to wipe it", 22, Color("#5a6070"))
		if inspect >= 0:
			big_button(Rect2(40, 200, 300, 80), "Toss it", "toss")
			big_button(Rect2(40, 300, 300, 80), "Keep it", "keep")
	else:
		var n2 := 0
		for i in NEW.size():
			if packed.has(i):
				var r2 := _zone_rect(packed[i])
				block(Rect2(r2.position + Vector2(100 + (i % 3) * 90, 28), Vector2(80, 54)), Color(NEW[i].color), NEW[i].name.substr(0, 6))
				continue
			block(Rect2(40, 170 + n2 * 80, 300, 70), Color(NEW[i].color), NEW[i].name, selected == i, "new%d" % i)
			n2 += 1
	if stage == "done":
		big_button(Rect2(40, 200, 300, 80), "To dinner", "dinner")
	menu_button()
