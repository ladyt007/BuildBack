extends Node
## Level 1: follow the parent through the store without crashing into anyone.
## The 3D world renders small and is scaled up with nearest filtering for a
## chunky 32-bit look.

const HALF_W := 20.0
const HALF_D := 15.0
const SHELF_Z: Array[float] = [-9.0, -3.0, 3.0, 9.0]
const SHELF_LEN := 27.0
const LANE_Z: Array[float] = [12.0, 6.0, 0.0, -6.0, -12.0]
const LANE_NAMES: Array[String] = ["Fruit & Veg", "Dairy & Eggs", "Bakery", "Snacks", "Frozen"]
const ROUTE: Array[Vector3] = [
	Vector3(17, 0, 12), Vector3(17, 0, 6), Vector3(-17, 0, 6), Vector3(-17, 0, 0),
	Vector3(17, 0, 0), Vector3(17, 0, -6), Vector3(-17, 0, -6), Vector3(-17, 0, -12),
	Vector3(14, 0, -12),
]
const PRODUCT_COLORS: Array[Color] = [
	Color("#e63946"), Color("#f4a261"), Color("#f1c40f"), Color("#2a9d8f"),
	Color("#457b9d"), Color("#8e44ad"), Color("#ff6fb5"), Color("#90be6d"),
]

var world: Node3D
var camera: Camera3D
var cart: Cart
var sherry: Sherry
var hud: StoreHUD

var smiles := 80.0
var score_f := 0.0
var bonus := 0
var finished := false
var failed := false
var cam_heading := -PI / 2.0
var stop_credited := false
var elapsed := 0.0
var bump_cd: Dictionary = {}
var _hint_cd := 0.0
var _mood_cd := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 32
	_build_viewport()
	_build_world()
	_spawn_characters()
	_build_hud()
	Sfx.play_music()
	hud.popup("Follow %s! Push up to go." % GameState.parent_name, Color("#ffe066"))
	hud.set_smiles(smiles)


# ------------------------------------------------------------------ build
func _build_viewport() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	var container := SubViewportContainer.new()
	container.stretch = true
	container.stretch_shrink = 3
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	UIKit.full_rect(container)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(container)
	var vp := SubViewport.new()
	vp.handle_input_locally = false
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.size = Vector2i(426, 240)
	container.add_child(vp)
	world = Node3D.new()
	vp.add_child(world)
	camera = Camera3D.new()
	camera.fov = 70.0
	camera.far = 90.0
	world.add_child(camera)
	camera.current = true


func _static_box(size: Vector3, pos: Vector3, color: Color, group: String = "") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 8
	body.collision_mask = 0
	body.position = pos
	if group != "":
		body.add_to_group(group)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.add_child(CharacterBuilder.box(size, color, Vector3.ZERO))
	world.add_child(body)
	return body


func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#9ad1e6")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.light_energy = 0.85
	world.add_child(sun)

	var plane := PlaneMesh.new()
	plane.size = Vector2(HALF_W * 2.0, HALF_D * 2.0)
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = plane
	floor_mi.material_override = _checker_material()
	world.add_child(floor_mi)

	var wall_color := Color("#fdf0d5")
	_static_box(Vector3(HALF_W * 2.0 + 1.0, 3.0, 1.0), Vector3(0, 1.5, -HALF_D - 0.5), wall_color, "wall")
	_static_box(Vector3(HALF_W * 2.0 + 1.0, 3.0, 1.0), Vector3(0, 1.5, HALF_D + 0.5), wall_color, "wall")
	_static_box(Vector3(1.0, 3.0, HALF_D * 2.0), Vector3(-HALF_W - 0.5, 1.5, 0), wall_color, "wall")
	_static_box(Vector3(1.0, 3.0, HALF_D * 2.0), Vector3(HALF_W + 0.5, 1.5, 0), wall_color, "wall")

	_build_shelves()

	for i in LANE_Z.size():
		var sign_label := Label3D.new()
		sign_label.text = LANE_NAMES[i]
		sign_label.font_size = 96
		sign_label.pixel_size = 0.012
		sign_label.modulate = Color("#fff8e7")
		sign_label.outline_modulate = Color("#2d3142")
		sign_label.outline_size = 18
		sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign_label.position = Vector3(-17.0, 3.2, LANE_Z[i])
		world.add_child(sign_label)

	_static_box(Vector3(2.0, 1.0, 5.0), Vector3(17.5, 0.5, -12.0), Color("#457b9d"), "counter")
	var co := Label3D.new()
	co.text = "CHECKOUT"
	co.font_size = 96
	co.pixel_size = 0.012
	co.outline_size = 18
	co.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	co.position = Vector3(17.0, 3.2, -12.0)
	world.add_child(co)


func _checker_material() -> StandardMaterial3D:
	var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
	var a := Color("#f2ead3")
	var b := Color("#d9cfae")
	img.set_pixel(0, 0, a)
	img.set_pixel(1, 0, b)
	img.set_pixel(0, 1, b)
	img.set_pixel(1, 1, a)
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_scale = Vector3(HALF_W, HALF_D, 1.0)
	return m


func _build_shelves() -> void:
	for z in SHELF_Z:
		_static_box(Vector3(SHELF_LEN, 2.3, 1.0), Vector3(0, 1.15, z), Color("#a47148"), "shelf")

	var xforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	for z in SHELF_Z:
		for side in [-1.0, 1.0]:
			for row in 4:
				var y := 0.38 + row * 0.5
				var x := -SHELF_LEN / 2.0 + 0.6
				while x < SHELF_LEN / 2.0 - 0.3:
					xforms.append(Transform3D(Basis(), Vector3(x, y, z + side * 0.64)))
					colors.append(PRODUCT_COLORS[_rng.randi() % PRODUCT_COLORS.size()])
					x += 0.85
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var bm := BoxMesh.new()
	bm.size = Vector3(0.7, 0.42, 0.28)
	mm.mesh = bm
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		mm.set_instance_color(i, colors[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var pm := StandardMaterial3D.new()
	pm.vertex_color_use_as_albedo = true
	pm.roughness = 1.0
	mmi.material_override = pm
	world.add_child(mmi)


func _spawn_characters() -> void:
	cart = Cart.new()
	cart.position = Vector3(-16.5, 0, 12)
	cart.rotation.y = -PI / 2.0
	world.add_child(cart)
	cart.bumped.connect(_on_bumped)

	sherry = Sherry.new()
	sherry.route = ROUTE.duplicate()
	sherry.position = Vector3(-14.2, 0, 12)
	sherry.rotation.y = -PI / 2.0
	world.add_child(sherry)
	sherry.telegraphed.connect(_on_telegraphed)
	sherry.stop_started.connect(_on_stop_started)
	sherry.finished.connect(_on_finished)

	var walkers := [
		[Vector3(8, 0, 13.4), 1.1, 11], [Vector3(-6, 0, 4.9), 1.3, 12],
		[Vector3(5, 0, 0.8), 0.9, 13], [Vector3(-9, 0, -5.1), 1.2, 14],
	]
	for w in walkers:
		var s := Shopper.new()
		s.setup(w[0], Vector3.RIGHT, -16.0, 16.0, w[1], w[2])
		world.add_child(s)
	var crossers := [
		[Vector3(16.4, 0, -4), 0.9, 21], [Vector3(-16.4, 0, 8), 1.0, 22],
		[Vector3(15.6, 0, 9), 0.8, 23],
	]
	for c in crossers:
		var s2 := Shopper.new()
		s2.setup(c[0], Vector3.BACK, -13.0, 13.0, c[1], c[2])
		world.add_child(s2)

	camera.global_position = cart.global_position + Vector3(-4.0, 3.8, 0)
	camera.look_at(cart.global_position + Vector3(3, 0.8, 0), Vector3.UP)


func _build_hud() -> void:
	hud = StoreHUD.new()
	add_child(hud)
	hud.pause_requested.connect(_toggle_pause)
	hud.resume_requested.connect(_toggle_pause)
	hud.retry_requested.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	hud.next_requested.connect(func() -> void: GameState.go_to("res://scenes/checkout.tscn"))
	hud.menu_requested.connect(func() -> void: GameState.go_to("res://scenes/main_menu.tscn"))
	hud.favorite_chosen.connect(func(_item: String) -> void:
		bonus += 100
		Sfx.play("good")
		hud.set_score(int(score_f) + bonus))


# ------------------------------------------------------------------ play
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()


func _toggle_pause() -> void:
	if finished or failed:
		return
	var p := not get_tree().paused
	get_tree().paused = p
	if p:
		hud.show_pause()
	else:
		hud.close_overlay()


func _process(delta: float) -> void:
	if cart == null:
		return
	cam_heading = lerp_angle(cam_heading, cart.rotation.y, minf(1.0, 3.0 * delta))
	var back := Vector3(sin(cam_heading), 0.0, cos(cam_heading))
	var target := cart.global_position + back * 5.0 + Vector3(0, 3.8, 0)
	target.x = clampf(target.x, -HALF_W + 0.8, HALF_W - 0.8)
	target.z = clampf(target.z, -HALF_D + 0.8, HALF_D - 0.8)
	camera.global_position = camera.global_position.lerp(target, minf(1.0, 6.0 * delta))
	var look := cart.global_position - back * 3.0 + Vector3(0, 0.8, 0)
	if camera.global_position.distance_to(look) > 0.1:
		camera.look_at(look, Vector3.UP)

	_mood_cd -= delta
	if _mood_cd <= 0.0 and sherry:
		_mood_cd = 0.5
		var status := "is " + sherry.mood_name()
		if sherry.state == Sherry.State.TELEGRAPH:
			status = "is slowing down!"
		elif sherry.is_stopped():
			status = "has stopped. Wait for her!"
		hud.set_mood("%s %s" % [GameState.parent_name, status])


func _physics_process(delta: float) -> void:
	if finished or failed or get_tree().paused:
		return
	elapsed += delta
	_hint_cd = maxf(0.0, _hint_cd - delta)
	for k in bump_cd.keys():
		bump_cd[k] = maxf(0.0, float(bump_cd[k]) - delta)

	cart.touch_vec = hud.stick.value
	cart.touch_brake = hud.brake_pad.pressed

	var to := sherry.global_position - cart.global_position
	to.y = 0.0
	var dist := to.length()
	var sp := absf(cart.speed)
	var calm := GameState.calm_mode
	var rate := 0.0

	if dist > 12.0:
		sherry.wait_for_player = true
	elif dist < 8.0:
		sherry.wait_for_player = false

	if sherry.wait_for_player and not sherry.is_stopped():
		_hint("%s is waiting. Catch up!" % GameState.parent_name)
	elif sherry.is_stopped():
		var parked := sp < 0.5 and dist > 1.9 and dist < 7.5
		if parked:
			rate = 7.0
			if not stop_credited:
				stop_credited = true
				score_f += 50.0
				hud.popup("Smooth stop!", Color("#90be6d"))
				Sfx.play("good")
		elif dist < 3.5 and sp > 2.5:
			_hint("Slow down! %s stopped." % GameState.parent_name)
	else:
		if dist > 9.0:
			rate = -3.0
			_hint("Keep up with %s!" % GameState.parent_name)
		elif dist >= 2.0 and dist <= 6.5:
			rate = 4.5
			score_f += 12.0 * delta
		elif dist < 1.8 and sp > 1.5:
			rate = -2.0
			_hint("Too close! Give %s some room." % GameState.parent_name)

	if rate < 0.0 and calm:
		rate *= 0.4
	smiles = clampf(smiles + rate * delta, 15.0 if calm else 0.0, 100.0)
	hud.set_smiles(smiles)
	hud.set_score(int(score_f) + bonus)

	if smiles <= 0.0 and not calm:
		failed = true
		cart.frozen = true
		hud.show_fail(GameState.parent_title)


func _hint(text: String) -> void:
	if _hint_cd > 0.0:
		return
	_hint_cd = 2.5
	hud.popup(text, Color("#ffb703"))
	Sfx.play("warn")


## New players get gentler bump penalties; they fade as the hint level drops.
func _pen(base: float) -> float:
	return base * (0.6 if GameState.hint_level >= 3 else 1.0)


func _on_bumped(kind: String, strength: float) -> void:
	if finished or failed:
		return
	if float(bump_cd.get(kind, 0.0)) > 0.0:
		return
	bump_cd[kind] = 1.2
	var calm := GameState.calm_mode
	match kind:
		"sherry":
			smiles -= 5.0 if calm else _pen(10.0)
			hud.popup("Oops! Mind the heels!", Color("#f4a261"))
			Sfx.play("bump")
		"shopper":
			smiles -= 3.0 if calm else _pen(5.0)
			hud.popup("Excuse me!", Color("#f4a261"))
			Sfx.play("bump")
		_:
			if strength > 2.5:
				smiles -= 0.0 if calm else 2.0
				Sfx.play("bump")
	smiles = maxf(smiles, 15.0 if calm else 0.0)


func _on_telegraphed() -> void:
	hud.popup("%s is slowing down..." % GameState.parent_name, Color("#ffe066"))
	Sfx.play("warn")


var _potty_done := false


## A surprise bathroom stop: the game pauses on a hand-washing screen, then Sherry and you carry on.
func _potty() -> void:
	if _potty_done or finished or failed or get_tree().paused:
		return
	_potty_done = true
	get_tree().paused = true
	var layer := CanvasLayer.new()
	layer.layer = 50
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var w := ScrubBoard.new()
	w.title = "Bathroom break!"
	w.intro = "%s needs the bathroom. Wash up when you are done!" % GameState.kid_name
	w.show_menu = false
	layer.add_child(w)
	add_child(layer)
	w.cleaned.connect(func() -> void:
		await get_tree().create_timer(0.8).timeout
		layer.queue_free()
		get_tree().paused = false
		score_f += 100.0
		smiles = minf(100.0, smiles + 10.0)
		hud.popup("Fresh and clean! +100", Color("#90be6d")))


func _on_stop_started() -> void:
	if GameState.side_quests and sherry.stops_made == 3 and not _potty_done:
		get_tree().create_timer(2.0).timeout.connect(_potty)
	stop_credited = false
	get_tree().create_timer(1.0).timeout.connect(func() -> void:
		if is_instance_valid(cart):
			cart.add_item(PRODUCT_COLORS[_rng.randi() % PRODUCT_COLORS.size()]))


func _on_finished() -> void:
	if finished or failed:
		return
	finished = true
	cart.frozen = true
	var stars := 1
	if smiles >= 55.0:
		stars += 1
	if smiles >= 80.0:
		stars += 1
	bonus += int(smiles * 5.0)
	GameState.best_stars = maxi(GameState.best_stars, stars)
	GameState.save_settings()
	Sfx.play("win")
	hud.set_score(int(score_f) + bonus)
	hud.show_results(stars, int(score_f) + bonus, smiles >= 60.0,
		GameState.parent_title, GameState.favorites)
