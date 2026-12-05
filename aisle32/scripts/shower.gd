extends ScrubBoard
## Morning shower: scrub the mud off. Say you are done too early and the parent faints from the smell.

var parent_face: Portrait
var _busy := false
var navigate := true   # tests switch this off


func _setup() -> void:
	title = "Shower time"
	var skin: Color = GameState.SKIN_TONES[GameState.james.skin]
	surfaces = [Rect2(560, 170, 220, 440)]
	surface_color = skin
	blob_color = Color("#7b5a3a")
	blob_count = 20
	blob_eyes = false
	rub_label = "Scrub (tap or rub)"
	done_label = "I'm done!"
	intro = "Mud everywhere! Get soap and scrub it off."
	early_text = "%d mud spots left! Keep scrubbing."
	super._setup()
	parent_face = Portrait.new(0.6)
	var m: Dictionary = GameState.mom
	parent_face.set_look(GameState.SKIN_TONES[m.skin], GameState.HAIR_COLORS[m.hair], GameState.CLOTHES[m.outfit], int(m.style), int(m.beard) == 1)
	parent_face.position = Vector2(900, 260)
	add_child(parent_face)
	early.connect(_on_early)
	cleaned.connect(func() -> void:
		parent_face.set_state("happy")
		GameState.register_morning_win()
		await get_tree().create_timer(1.4).timeout
		if navigate:
			GameState.go_to("res://scenes/store_level.tscn"))


func _on_early() -> void:
	if _busy:
		return
	_busy = true
	parent_face.set_state("faint" if GameState.smell_effects and not GameState.calm_mode else "notice")
	await get_tree().create_timer(1.6).timeout
	if is_instance_valid(parent_face):
		parent_face.set_state("normal")
	_busy = false
