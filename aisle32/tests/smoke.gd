extends SceneTree
## Headless smoke test: loads every screen, then drives the store level with a
## simple "follow the parent" bot and checks the level plays through.
## Run: godot --headless --fixed-fps 60 --path . --script res://tests/smoke.gd [-- calm]

const MAX_FRAMES := 14000

var _frames := 0
var _level: Node
var _failures: Array[String] = []
var _calm := false


func _initialize() -> void:
	_calm = "calm" in OS.get_cmdline_user_args()
	for path in ["res://scenes/main_menu.tscn", "res://scenes/customize.tscn", "res://scenes/morning.tscn"]:
		var scene: PackedScene = load(path)
		if scene == null:
			_failures.append("could not load " + path)
			continue
		var inst := scene.instantiate()
		root.add_child(inst)
		print("loaded ", path)
		inst.queue_free()

	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.cfg"))
	root.get_node("GameState").calm_mode = _calm
	root.get_node("GameState").smell_effects = true
	root.get_node("GameState").side_quests = false
	var level_scene: PackedScene = load("res://scenes/store_level.tscn")
	_level = level_scene.instantiate()
	root.add_child(_level)
	print("store level started, calm=", _calm)


func _drive() -> void:
	var cart = _level.cart
	var sherry = _level.sherry
	var to: Vector3 = sherry.global_position - cart.global_position
	to.y = 0.0
	var dist := to.length()
	var fwd: Vector3 = -cart.global_transform.basis.z
	var angle := fwd.signed_angle_to(to.normalized(), Vector3.UP)
	var steer := clampf(-angle * 2.0, -1.0, 1.0)
	var throttle := 0.0
	if dist > 3.8:
		throttle = 1.0
	elif dist > 3.0:
		throttle = 0.35
	for a in ["go", "brake", "steer_left", "steer_right"]:
		Input.action_release(a)
	if throttle > 0.0:
		Input.action_press("go", throttle)
	else:
		Input.action_press("brake")
	if steer > 0.05:
		Input.action_press("steer_right", steer)
	elif steer < -0.05:
		Input.action_press("steer_left", -steer)


func _process(_delta: float) -> bool:
	_frames += 1
	if _level == null:
		return true
	if not (_level.finished or _level.failed):
		_drive()
	if _frames % 1200 == 0:
		print("frame ", _frames, " smiles=", snappedf(_level.smiles, 0.1),
			" cart_speed=", snappedf(_level.cart.speed, 0.1),
			" sherry_idx=", _level.sherry.idx, " stops=", _level.sherry.stops_made,
			" items=", _level.cart.items, " score=", int(_level.score_f))
	if _frames >= MAX_FRAMES or _level.finished or _level.failed:
		print("END frames=", _frames, " finished=", _level.finished, " failed=", _level.failed,
			" smiles=", snappedf(_level.smiles, 0.1), " score=", int(_level.score_f) + _level.bonus,
			" sherry_idx=", _level.sherry.idx, "/", _level.ROUTE.size(),
			" stops=", _level.sherry.stops_made, " cart_items=", _level.cart.items)
		print("DIAG cart=", _level.cart.global_position, " sherry=", _level.sherry.global_position,
			" cart_speed=", snappedf(_level.cart.speed, 0.1), " sherry_state=", _level.sherry.state)
		if _level.sherry.idx < 2:
			_failures.append("Sherry barely moved along her route")
		if _level.sherry.stops_made < 1:
			_failures.append("Sherry never stopped")
		if _calm and not _level.finished:
			_failures.append("calm mode should always be completable")
		for f in _failures:
			print("FAIL: ", f)
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.cfg"))
		print("RESULT: ", "PASS" if _failures.is_empty() else "FAIL")
		quit(0 if _failures.is_empty() else 1)
		return true
	return false
