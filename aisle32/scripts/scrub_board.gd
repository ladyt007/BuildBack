class_name ScrubBoard
extends TapScreen
## A reusable "rub the yucky stuff away" screen: dirty hands, a muddy kid in the shower, a sticky table.
## Configure the fields (or subclass and set them in _setup) then add it. Emits cleaned when every blob is gone.

signal cleaned

var title := "Wash your hands"
var surfaces: Array[Rect2] = [Rect2(380, 200, 250, 330), Rect2(680, 200, 250, 330)]
var surface_color := Color("#d99e6c")
var blob_color := Color("#5a8f29")
var blob_count := 18
var blob_eyes := true            # germs have little eyes; mud and syrup do not
var needs_soap := true
var rub_label := "Scrub (tap or rub)"
var done_label := "Hands up, done!"
var intro := "Look at those germs! Get soap, then scrub them away."
var early_text := "Still yucky! %d left. Keep scrubbing."
var show_menu := true

var soap := false
var finished := false
var blobs: Array[Vector2] = []
var scrubs := 0
var _t := 0.0
var _per := 3


func _setup() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	blobs.clear()
	for k in blob_count:
		var r: Rect2 = surfaces[k % surfaces.size()]
		blobs.append(r.position + Vector2(rng.randf_range(30.0, r.size.x - 30.0), rng.randf_range(30.0, r.size.y - 30.0)))
	_per = int(ceil(float(blob_count) / 6.0))
	say(intro)


func _process(delta: float) -> void:
	if not finished and not GameState.reduced_motion:
		_t += delta
		queue_redraw()


func use_soap() -> void:
	soap = true
	say("Soapy! Now rub it all off.")
	queue_redraw()


## One tap rubs off about a sixth of the yucky stuff.
func scrub() -> void:
	if finished:
		return
	if needs_soap and not soap:
		say("Get some soap first.", false)
		return
	scrubs += 1
	Sfx.play("tap")
	for k in _per:
		if not blobs.is_empty():
			blobs.remove_at(blobs.size() - 1)
	_check()


## Dragging rubs off whatever is under the finger.
func scrub_at(pos: Vector2) -> void:
	if finished or (needs_soap and not soap):
		return
	for i in range(blobs.size() - 1, -1, -1):
		if blobs[i].distance_to(pos) < 46.0:
			blobs.remove_at(i)
	_check()
	queue_redraw()


func hands_up() -> void:
	if blobs.is_empty():
		_check()
	else:
		Sfx.play("warn")
		say(early_text % blobs.size(), false)
		early.emit()


signal early


func _check() -> void:
	if blobs.is_empty() and not finished:
		finished = true
		Sfx.play("good")
		say("All clean!")
		cleaned.emit()


func _on_tap(id) -> void:
	match str(id):
		"menu":
			go_menu()
		"soap":
			use_soap()
		"scrub":
			scrub()
		"done":
			hands_up()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT != 0:
		scrub_at(event.position)
	else:
		super._gui_input(event)


func _render() -> void:
	txt(Vector2(40, 70), title, 52)
	var y := 200
	if needs_soap:
		big_button(Rect2(40, y, 300, 80), "Soap" if not soap else "Soap on!", "soap")
		y += 100
	block(Rect2(40, y, 300, 80), Color("#9ad1f5"), rub_label, false, "scrub")
	y += 100
	big_button(Rect2(40, y, 300, 80), done_label, "done")
	for r in surfaces:
		draw_rect(r, surface_color)
		draw_rect(r, surface_color.darkened(0.3), false, 4.0)
		if soap:
			for k in 6:
				draw_circle(r.position + Vector2(40 + (k % 3) * 80, 60 + (k / 3) * 150), 22, Color(1, 1, 1, 0.5))
	for i in blobs.size():
		var wob := Vector2.ZERO
		if not GameState.reduced_motion:
			wob = Vector2(sin(_t * 4.0 + i), cos(_t * 3.0 + i * 2.0)) * 4.0
		var gp := blobs[i] + wob
		draw_circle(gp, 20, blob_color)
		if blob_eyes:
			draw_circle(gp + Vector2(-6, -4), 3.5, Color.WHITE)
			draw_circle(gp + Vector2(6, -4), 3.5, Color.WHITE)
			for h in 6:
				var ang := h * TAU / 6.0
				draw_line(gp + Vector2(cos(ang), sin(ang)) * 18, gp + Vector2(cos(ang), sin(ang)) * 27, blob_color, 3.0)
	if show_menu:
		menu_button()
