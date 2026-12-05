extends SceneTree
## Headless test of the teeth-brushing opener: the happy path and the funny-faint path.
## Run: godot --headless --fixed-fps 60 --path . --script res://tests/morning_test.gd

var _scene: Node
var _frames := 0
var _stage := 0
var _fails: Array[String] = []


func _reset_state() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.cfg"))
	var gs := root.get_node("GameState")
	gs.calm_mode = false
	gs.smell_effects = true
	gs.hint_level = 3
	gs.morning_wins = 0


func _initialize() -> void:
	_reset_state()
	_scene = (load("res://scenes/morning.tscn") as PackedScene).instantiate()
	root.add_child(_scene)


func _scrub_everything() -> void:
	for t in _scene.teeth:
		var p: Control = t.panel
		var c := p.get_global_rect().get_center()
		for i in 30:
			_scene._scrub(c + Vector2((i % 2) * 14 - 7, 0), 14.0)


func _process(_delta: float) -> bool:
	_frames += 1
	if _stage == 0 and _frames == 3:
		# Skip brushing: should trigger the faint gag and a retry button.
		_scene._on_go()
		_stage = 1
	elif _stage == 1 and _frames == 140:
		if _scene.mom.state != "faint":
			_fails.append("parent did not faint when brushing was skipped (state=%s)" % _scene.mom.state)
		if _scene._retry == null:
			_fails.append("no retry button after the faint gag")
		print("gag path: mom=", _scene.mom.state, " retry=", _scene._retry != null)
		_scene.queue_free()
		_scene = (load("res://scenes/morning.tscn") as PackedScene).instantiate()
		root.add_child(_scene)
		_stage = 2
		_frames = 0
	elif _stage == 2 and _frames == 3:
		_scrub_everything()
	elif _stage == 2 and _frames == 8:
		print("after scrubbing: clean=", _scene.clean_done, " progress=", snappedf(_scene.progress.value, 0.1))
		if not _scene.clean_done:
			_fails.append("teeth were not clean after scrubbing every tooth")
		if _scene.mom.state != "happy":
			_fails.append("parent should be happy once the teeth are clean")
		_scene._on_go()
		_stage = 3
		_frames = 0
	elif _stage == 3 and _frames == 140:
		var cur := current_scene
		print("after success, scene=", cur.name if cur else "none", " morning_wins=", root.get_node("GameState").morning_wins)
		if cur == null or cur.name != "shower":
			_fails.append("brushing should lead to the shower")
		_reset_state()
		for f in _fails:
			print("FAIL: ", f)
		print("RESULT: ", "PASS" if _fails.is_empty() else "FAIL")
		quit(0 if _fails.is_empty() else 1)
		return true
	return false
