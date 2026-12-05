class_name Cart
extends CharacterBody3D
## The shopping cart James pushes. Forgiving, slightly floaty arcade steering.

signal bumped(kind: String, strength: float)

const MAX_SPEED := 4.6
const ACCEL := 6.5
const BRAKE := 13.0
const FRICTION := 3.5
const TURN_RATE := 2.3

var speed := 0.0
var touch_vec := Vector2.ZERO
var touch_brake := false
var frozen := false
var items := 0
var _basket: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 2 | 4 | 8
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.95, 1.0, 1.5)
	cs.shape = shape
	cs.position = Vector3(0, 0.6, -0.1)
	add_child(cs)
	_build_visual()


func _build_visual() -> void:
	var skin: Dictionary = GameState.CART_SKINS[clampi(GameState.cart_skin, 0, GameState.CART_SKINS.size() - 1)]
	var metal := Color(skin.body)
	var trim := Color(skin.trim)
	_basket = Node3D.new()
	add_child(_basket)
	_basket.add_child(CharacterBuilder.box(Vector3(0.92, 0.07, 1.2), metal.darkened(0.15), Vector3(0, 0.5, -0.15)))
	_basket.add_child(CharacterBuilder.box(Vector3(0.92, 0.42, 0.06), metal, Vector3(0, 0.74, -0.75)))
	_basket.add_child(CharacterBuilder.box(Vector3(0.06, 0.42, 1.2), metal, Vector3(-0.46, 0.74, -0.15)))
	_basket.add_child(CharacterBuilder.box(Vector3(0.06, 0.42, 1.2), metal, Vector3(0.46, 0.74, -0.15)))
	_basket.add_child(CharacterBuilder.box(Vector3(0.92, 0.42, 0.06), metal, Vector3(0, 0.74, 0.45)))
	add_child(CharacterBuilder.box(Vector3(0.96, 0.07, 0.07), trim, Vector3(0, 1.08, 0.6)))
	if skin.fins:
		# speed fins and a stripe down the basket
		for x in [-0.4, 0.4]:
			var fin := CharacterBuilder.box(Vector3(0.05, 0.3, 0.4), trim, Vector3(x, 0.98, -0.78))
			fin.rotation.x = -0.35
			_basket.add_child(fin)
		_basket.add_child(CharacterBuilder.box(Vector3(0.12, 0.06, 1.2), trim, Vector3(0, 0.55, -0.15)))
	for x in [-0.36, 0.36]:
		for z in [-0.6, 0.35]:
			add_child(CharacterBuilder.box(Vector3(0.1, 0.22, 0.2), Color("#2d3142"), Vector3(x, 0.12, z)))
	var kid := CharacterBuilder.james()
	kid.scale = Vector3.ONE * 0.85
	kid.position = Vector3(0, 0, 1.05)
	add_child(kid)


func add_item(color: Color) -> void:
	if items >= 16:
		return
	var col := items % 4
	var row := items / 4
	var pos := Vector3(-0.3 + col * 0.2, 0.62 + (row / 2) * 0.16, -0.55 + (row % 2) * 0.4)
	_basket.add_child(CharacterBuilder.box(Vector3(0.17, 0.15, 0.3), color, pos))
	items += 1


func _physics_process(delta: float) -> void:
	if frozen:
		speed = move_toward(speed, 0.0, BRAKE * delta)
	else:
		var steer := clampf(Input.get_axis("steer_left", "steer_right") + touch_vec.x, -1.0, 1.0)
		var throttle := clampf(Input.get_axis("brake", "go") - touch_vec.y, -1.0, 1.0)
		var vmax := MAX_SPEED * (0.72 if GameState.calm_mode else 1.0)
		if throttle > 0.1:
			speed = move_toward(speed, vmax * throttle, ACCEL * delta)
		elif throttle < -0.1 or touch_brake:
			speed = move_toward(speed, 0.0, BRAKE * delta)
		else:
			speed = move_toward(speed, 0.0, FRICTION * delta)
		var turn_scale := clampf(0.4 + speed / vmax, 0.0, 1.0)
		rotation.y -= steer * TURN_RATE * turn_scale * delta

	var pre_speed := speed
	velocity = -global_transform.basis.z * speed
	move_and_slide()
	global_position.y = 0.0

	var hit := false
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var other := col.get_collider() as Node
		if other == null:
			continue
		var kind := "wall"
		if other.is_in_group("sherry"):
			kind = "sherry"
		elif other.is_in_group("shopper"):
			kind = "shopper"
		bumped.emit(kind, absf(pre_speed))
		hit = true
	if hit:
		speed = minf(speed, get_real_velocity().length())
