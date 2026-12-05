class_name Sherry
extends CharacterBody3D
## The parent. Walks the store route, and now and then slows down (with a clear
## "!" warning) and stops. Her moods change how often and how long, but she is
## always readable, so the game is a skill to learn rather than luck.

signal telegraphed
signal stop_started
signal stop_ended
signal finished

enum State { WALK, TELEGRAPH, STOPPED }
enum Mood { BROWSING, HURRY, CHATTING }

var route: Array[Vector3] = []
var idx := 0
var state := State.WALK
var mood := Mood.BROWSING
var speed := 0.0
var done := false
var wait_for_player := false   # set when the player has fallen far behind
var stops_made := 0
var _timer := 0.0
var _mood_timer := 0.0
var _sway := 0.0
var _model: Node3D
var _exclaim: Label3D


func _ready() -> void:
	add_to_group("sherry")
	collision_layer = 2
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.7
	cs.shape = shape
	cs.position = Vector3(0, 0.85, 0)
	add_child(cs)
	_model = CharacterBuilder.mom()
	_model.scale = Vector3.ONE * 1.05
	add_child(_model)

	_exclaim = Label3D.new()
	_exclaim.text = "!"
	_exclaim.font_size = 180
	_exclaim.pixel_size = 0.006
	_exclaim.modulate = Color("#ffb703")
	_exclaim.outline_modulate = Color("#2d3142")
	_exclaim.outline_size = 24
	_exclaim.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_exclaim.no_depth_test = true
	_exclaim.position = Vector3(0, 2.6, 0)
	_exclaim.visible = false
	add_child(_exclaim)

	_pick_mood()
	_timer = _walk_time()


func mood_name() -> String:
	match mood:
		Mood.HURRY:
			return "in a hurry"
		Mood.CHATTING:
			return "chatting"
		_:
			return "browsing"


func is_stopped() -> bool:
	return state == State.STOPPED


func _calm_scale() -> float:
	return 0.8 if GameState.calm_mode else 1.0


func _mood_speed() -> float:
	var s := 2.0
	match mood:
		Mood.HURRY:
			s = 3.0
		Mood.CHATTING:
			s = 1.7
	return s * _calm_scale()


func _walk_time() -> float:
	match mood:
		Mood.HURRY:
			return randf_range(9.0, 14.0)
		Mood.CHATTING:
			return randf_range(5.0, 9.0)
		_:
			return randf_range(4.5, 8.0)


func _stop_time() -> float:
	match mood:
		Mood.HURRY:
			return randf_range(1.5, 2.5)
		Mood.CHATTING:
			return randf_range(4.0, 6.0)
		_:
			return randf_range(2.5, 4.0)


func _pick_mood() -> void:
	var roll := randf()
	if roll < 0.5:
		mood = Mood.BROWSING
	elif roll < 0.75:
		mood = Mood.HURRY
	else:
		mood = Mood.CHATTING
	_mood_timer = randf_range(18.0, 30.0)


func _can_stop_here() -> bool:
	if idx < 1 or idx >= route.size():
		return false
	var p := global_position
	return p.distance_to(route[idx]) > 3.0 and p.distance_to(route[idx - 1]) > 3.0


func _physics_process(delta: float) -> void:
	if done:
		return
	_mood_timer -= delta
	if _mood_timer <= 0.0:
		_pick_mood()

	match state:
		State.WALK:
			if wait_for_player:
				speed = move_toward(speed, 0.0, 4.0 * delta)
				_move(delta)
				return
			speed = move_toward(speed, _mood_speed(), 3.0 * delta)
			_timer -= delta
			if _timer <= 0.0 and _can_stop_here():
				state = State.TELEGRAPH
				_timer = 2.0 if GameState.calm_mode else 1.2
				_exclaim.visible = true
				telegraphed.emit()
		State.TELEGRAPH:
			speed = move_toward(speed, 0.0, 2.6 * delta)
			_timer -= delta
			_exclaim.visible = int(_timer * 6.0) % 2 == 0
			if _timer <= 0.0:
				state = State.STOPPED
				_timer = _stop_time()
				_exclaim.visible = false
				speed = 0.0
				stops_made += 1
				stop_started.emit()
		State.STOPPED:
			speed = 0.0
			_sway += delta
			_model.rotation.z = sin(_sway * 3.0) * 0.06
			_timer -= delta
			if _timer <= 0.0:
				state = State.WALK
				_model.rotation.z = 0.0
				_timer = _walk_time()
				stop_ended.emit()

	_move(delta)


func _move(delta: float) -> void:
	if idx >= route.size():
		return
	var to := route[idx] - global_position
	to.y = 0.0
	var dist := to.length()
	if dist < 0.5:
		idx += 1
		if idx >= route.size():
			done = true
			speed = 0.0
			finished.emit()
		return
	var dir := to / dist
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), minf(1.0, 7.0 * delta))
	global_position += dir * speed * delta
	global_position.y = 0.0
