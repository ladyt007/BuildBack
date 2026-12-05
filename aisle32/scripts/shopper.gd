class_name Shopper
extends CharacterBody3D
## Other shoppers who stroll back and forth. They never block Sherry,
## but the cart has to steer around them.

var axis := Vector3.RIGHT
var lo := -16.0
var hi := 16.0
var speed := 1.0
var dir := 1.0
var _pause := 0.0
var _seed := 0


func setup(start: Vector3, p_axis: Vector3, p_lo: float, p_hi: float, p_speed: float, seed_value: int) -> void:
	position = start
	axis = p_axis
	lo = p_lo
	hi = p_hi
	speed = p_speed * (0.75 if GameState.calm_mode else 1.0)
	_seed = seed_value


func _ready() -> void:
	add_to_group("shopper")
	collision_layer = 4
	collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.7
	cs.shape = shape
	cs.position = Vector3(0, 0.85, 0)
	add_child(cs)

	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var person := CharacterBuilder.build_person(
		GameState.SKIN_TONES[rng.randi() % GameState.SKIN_TONES.size()],
		GameState.HAIR_COLORS[rng.randi() % GameState.HAIR_COLORS.size()],
		GameState.CLOTHES[rng.randi() % GameState.CLOTHES.size()],
		GameState.PANTS[rng.randi() % GameState.PANTS.size()],
		rng.randi() % 5, rng.randf() < 0.3, rng.randf() < 0.15)
	add_child(person)
	add_child(CharacterBuilder.box(Vector3(0.7, 0.45, 0.9), Color("#aab4be"), Vector3(0, 0.6, -0.95)))
	_face()


func _face() -> void:
	var d := axis * dir
	rotation.y = atan2(-d.x, -d.z)


func _physics_process(delta: float) -> void:
	if _pause > 0.0:
		_pause -= delta
		return
	if randf() < 0.0015:
		_pause = randf_range(1.0, 3.0)
	var along := position.dot(axis)
	position += axis * dir * speed * delta
	along = position.dot(axis)
	if along > hi:
		dir = -1.0
		_face()
	elif along < lo:
		dir = 1.0
		_face()
