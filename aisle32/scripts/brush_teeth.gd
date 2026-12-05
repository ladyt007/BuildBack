extends Control
## Morning opener: scrub every tooth, then say good morning.
## Skip the brushing and the cartoon smell cloud makes the parent faint, with an instant retry.

const TEETH_PER_ROW := 8
const CLEAN_LIMIT := 0.12

var teeth: Array[Dictionary] = []
var mom: Portrait
var brush: Control
var progress: ProgressBar
var go_button: Button
var bubble: Label
var hint: Polygon2D
var sparkle: CPUParticles2D
var mouth: Panel
var clean_done := false
var busy := false
var _tap_cd := 0.0
var _t := 0.0
var _retry: Button


func _ready() -> void:
	UIKit.full_rect(self)
	add_child(UIKit.color_rect(Color("#bfe3f2")))
	var wall := ColorRect.new()
	wall.color = Color("#a8d5e5")
	wall.position = Vector2(0, 600)
	wall.size = Vector2(1280, 120)
	wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wall)

	var title := UIKit.label("Brush every tooth!", 52)
	title.position = Vector2(40, 22)
	add_child(title)

	_build_parent()
	_build_mouth()
	_build_brush()

	bubble = UIKit.label("Time to brush! Scrub until they sparkle.", 32)
	bubble.position = Vector2(400, 120)
	bubble.custom_minimum_size = Vector2(700, 0)
	add_child(bubble)

	progress = ProgressBar.new()
	progress.position = Vector2(400, 490)
	progress.custom_minimum_size = Vector2(560, 34)
	progress.size = Vector2(560, 34)
	progress.min_value = 0
	progress.max_value = 100
	progress.show_percentage = false
	var fill := UIKit.flat(Color("#2a9d8f"), 10)
	progress.add_theme_stylebox_override("fill", fill)
	progress.add_theme_stylebox_override("background", UIKit.flat(Color("#ffffff"), 10))
	add_child(progress)

	go_button = UIKit.button("Good morning, %s!" % GameState.parent_title, _on_go, Vector2(560, 92))
	go_button.position = Vector2(400, 548)
	go_button.size = Vector2(560, 92)
	add_child(go_button)

	var skip := UIKit.button("Back", func() -> void: GameState.go_to("res://scenes/main_menu.tscn"), Vector2(150, 64))
	skip.position = Vector2(1090, 24)
	add_child(skip)

	sparkle = CPUParticles2D.new()
	sparkle.position = mouth.position + mouth.size / 2.0
	sparkle.amount = 40
	sparkle.lifetime = 1.0
	sparkle.one_shot = true
	sparkle.explosiveness = 1.0
	sparkle.emitting = false
	sparkle.direction = Vector2(0, -1)
	sparkle.spread = 180.0
	sparkle.gravity = Vector2.ZERO
	sparkle.initial_velocity_min = 80.0
	sparkle.initial_velocity_max = 240.0
	sparkle.scale_amount_min = 4.0
	sparkle.scale_amount_max = 9.0
	sparkle.color = Color("#ffe066")
	sparkle.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sparkle.emission_rect_extents = Vector2(260, 100)
	add_child(sparkle)

	hint = Polygon2D.new()
	hint.polygon = PackedVector2Array([Vector2(-18, 0), Vector2(18, 0), Vector2(0, 26)])
	hint.color = Color("#ffb703")
	hint.visible = false
	add_child(hint)

	_update_progress()


func _build_parent() -> void:
	mom = Portrait.new(1.0)
	var m: Dictionary = GameState.mom
	mom.set_look(GameState.SKIN_TONES[m.skin], GameState.HAIR_COLORS[m.hair], GameState.CLOTHES[m.outfit], int(m.style), int(m.beard) == 1)
	mom.position = Vector2(40, 280)
	add_child(mom)


func _build_mouth() -> void:
	mouth = Panel.new()
	mouth.position = Vector2(400, 190)
	mouth.size = Vector2(560, 260)
	var sb := UIKit.flat(Color("#b3263f"), 60)
	sb.border_color = Color("#7a1426")
	sb.set_border_width_all(6)
	mouth.add_theme_stylebox_override("panel", sb)
	mouth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(mouth)

	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for row in 2:
		for i in TEETH_PER_ROW:
			var tooth := Panel.new()
			tooth.size = Vector2(56, 78)
			tooth.position = mouth.position + Vector2(32 + i * 62, 28 if row == 0 else 154)
			var tsb := UIKit.flat(Color("#ffffff"), 14)
			tsb.border_color = Color("#c8d6dd")
			tsb.set_border_width_all(3)
			tooth.add_theme_stylebox_override("panel", tsb)
			tooth.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(tooth)

			var plaque := Panel.new()
			plaque.size = tooth.size
			plaque.add_theme_stylebox_override("panel", UIKit.flat(Color("#b5a642"), 14))
			plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tooth.add_child(plaque)

			var dirt := rng.randf_range(0.75, 1.0)
			if GameState.calm_mode:
				dirt *= 0.7
			plaque.self_modulate.a = dirt * 0.85
			var gunk: Array[Panel] = []
			for g in 3:
				var blob := Panel.new()
				var bs := rng.randf_range(10.0, 18.0)
				blob.size = Vector2(bs, bs)
				blob.position = Vector2(rng.randf_range(2.0, 56.0 - bs), rng.randf_range(4.0, 78.0 - bs))
				var gc := Color("#5a8f29") if g < 2 else Color("#c9a24a")   # green bits and old food crumbs
				blob.add_theme_stylebox_override("panel", UIKit.flat(gc, int(bs * 0.5)))
				blob.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tooth.add_child(blob)
				gunk.append(blob)
			teeth.append({"panel": tooth, "plaque": plaque, "dirt": dirt, "gunk": gunk})


func _build_brush() -> void:
	brush = Control.new()
	brush.size = Vector2(200, 40)
	brush.position = Vector2(1000, 480)
	brush.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var handle := ColorRect.new()
	handle.color = Color("#457b9d")
	handle.size = Vector2(150, 22)
	handle.position = Vector2(0, 9)
	brush.add_child(handle)
	var head := ColorRect.new()
	head.color = Color("#ffffff")
	head.size = Vector2(50, 36)
	head.position = Vector2(150, 2)
	brush.add_child(head)
	var tuft := ColorRect.new()
	tuft.color = Color("#e63946")
	tuft.size = Vector2(50, 10)
	tuft.position = Vector2(150, 2)
	brush.add_child(tuft)
	add_child(brush)


func _process(delta: float) -> void:
	_t += delta
	_tap_cd = maxf(0.0, _tap_cd - delta)
	_update_hint()
	if clean_done and not busy:
		var s := 1.0 + sin(_t * 6.0) * 0.025
		go_button.pivot_offset = go_button.size / 2.0
		go_button.scale = Vector2(s, s)


func _update_hint() -> void:
	if clean_done or busy or not (GameState.hint_level > 0 or GameState.calm_mode):
		hint.visible = false
		return
	var best := -1
	var worst := CLEAN_LIMIT
	for i in teeth.size():
		if teeth[i].dirt > worst:
			worst = teeth[i].dirt
			best = i
	if best == -1:
		hint.visible = false
		return
	var p: Panel = teeth[best].panel
	hint.visible = true
	hint.position = p.position + Vector2(p.size.x / 2.0, -34.0 + sin(_t * 6.0) * 6.0)


func _input(event: InputEvent) -> void:
	if busy:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_move_brush(t.position)
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		_move_brush(d.position)
		_scrub(d.position, d.relative.length())


func _move_brush(pos: Vector2) -> void:
	brush.position = pos - Vector2(185, 20)


func _scrub(pos: Vector2, amount: float) -> void:
	var touched := false
	var boost := 1.5 if GameState.calm_mode else 1.0
	for t in teeth:
		var p: Panel = t.panel
		if p.get_global_rect().grow(10.0).has_point(pos) and t.dirt > 0.0:
			t.dirt = maxf(0.0, t.dirt - amount * 0.0045 * boost)
			(t.plaque as Panel).self_modulate.a = t.dirt * 0.85
			_fade_gunk(t)
			touched = true
	if touched and _tap_cd <= 0.0:
		Sfx.play("pop")
		_tap_cd = 0.2
	_update_progress()


## Green bits and crumbs stay put until the tooth is almost clean.
func _fade_gunk(t: Dictionary) -> void:
	var a := clampf((t.dirt - 0.15) / 0.5, 0.0, 1.0)
	for b in t.gunk:
		(b as Panel).self_modulate.a = a


func _update_progress() -> void:
	var total := 0.0
	var worst := 0.0
	for t in teeth:
		total += t.dirt
		worst = maxf(worst, t.dirt)
	progress.value = (1.0 - total / float(teeth.size())) * 100.0
	if worst <= CLEAN_LIMIT and not clean_done:
		_on_clean()


func _on_clean() -> void:
	clean_done = true
	for t in teeth:
		(t.plaque as Panel).self_modulate.a = 0.0
		for b in t.gunk:
			(b as Panel).self_modulate.a = 0.0
	progress.value = 100
	Sfx.play("good")
	sparkle.restart()
	mom.set_state("happy")
	bubble.text = "Sparkling clean! Say good morning."


func _on_go() -> void:
	if busy:
		return
	if clean_done:
		busy = true
		go_button.scale = Vector2.ONE
		mom.set_state("happy")
		bubble.text = "Good morning, %s! Minty fresh!" % GameState.kid_name
		Sfx.play("win")
		await get_tree().create_timer(1.6).timeout
		GameState.go_to("res://scenes/shower.tscn")
	elif GameState.smell_effects and not GameState.calm_mode:
		busy = true
		await _gag()
	else:
		mom.set_state("notice")
		bubble.text = "Hmm! Let's brush a little more first."
		Sfx.play("warn")


func _gag() -> void:
	Sfx.play("pop")
	var target := mom.position + Vector2(150, 150)
	var start := mouth.position + mouth.size / 2.0
	for i in 7:
		var puff := Panel.new()
		var s := 60.0 + i * 8.0
		puff.size = Vector2(s, s)
		var sb := UIKit.flat(Color(0.45, 0.8, 0.25, 0.55), int(s / 2.0))
		puff.add_theme_stylebox_override("panel", sb)
		puff.mouse_filter = Control.MOUSE_FILTER_IGNORE
		puff.position = start - puff.size / 2.0
		add_child(puff)
		var tw := create_tween()
		tw.tween_interval(i * 0.07)
		tw.tween_property(puff, "position", target - puff.size / 2.0 + Vector2(i * 6, -i * 4), 0.7)
		tw.parallel().tween_property(puff, "modulate:a", 0.0, 0.9)
		tw.tween_callback(puff.queue_free)
	await get_tree().create_timer(0.75).timeout
	mom.set_state("faint")
	Sfx.play("faint")
	bubble.text = "Oops! Let's try that again."
	var fall := create_tween()
	fall.set_parallel(true)
	fall.tween_property(mom, "rotation", 1.25, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	fall.tween_property(mom, "position:y", mom.position.y + 70.0, 0.5)
	await get_tree().create_timer(0.9).timeout
	_retry = UIKit.button("Try again", func() -> void: get_tree().reload_current_scene(), Vector2(360, 96))
	_retry.position = Vector2(460, 300)
	add_child(_retry)
