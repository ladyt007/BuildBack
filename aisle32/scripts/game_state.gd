extends Node
## Global settings, customization, and progress. Saved to the device only.
## No personal data leaves the device.

signal settings_changed

const SAVE_PATH := "user://settings.cfg"

# --- Player-facing options (all off the shelf, parent adjustable) ---
var calm_mode := false          # slower cart, longer warnings, no failing
var reduced_motion := false     # no camera sway or screen shake
var smell_effects := true       # green "stink" cloud gags in the morning routine
var brand_free := true          # true = hide sponsor logos (default until sponsors exist)
var music_volume := 0.6
var sfx_volume := 0.8

# --- Progress ---
var hint_level := 3             # fades toward 0 as the player succeeds
var morning_wins := 0
var best_stars := 0
var trunk_wins := 0
var checkout_wins := 0
var home_wins := 0
var days_done := 0
var side_quests := true         # surprise bathroom stop in the store

# --- Names and looks ---
# Original cart looks. Speedster is unlocked from the start; the rest are earned with stars.
const CART_SKINS: Array[Dictionary] = [
	{"name": "Classic", "body": "#c7ced6", "trim": "#e63946", "stars": 0, "fins": false},
	{"name": "Speedster", "body": "#2f6fe0", "trim": "#e63946", "stars": 0, "fins": true},
	{"name": "Midnight Racer", "body": "#23252e", "trim": "#e63946", "stars": 2, "fins": true},
	{"name": "Golden Aura", "body": "#ff9f1c", "trim": "#ffe066", "stars": 3, "fins": true},
]
var cart_skin := 1
var kid_name := "James"
var parent_title := "Mom"
var parent_name := "Sherry"
var favorites: Array[String] = ["Mac and cheese", "Cookies", "Fruit snacks"]
# "style" is an index into HAIR_STYLES, "skirt" 1 = skirt/dress, "beard" 1 = facial hair.
# Starting look for the birthday build: deep brown skin, short black hair, blue shirt, gray joggers.
var james := {"skin": 4, "hair": 5, "shirt": 3, "pants": 4, "style": 0, "skirt": 0}
var mom := {"skin": 2, "hair": 1, "outfit": 4, "pants": 0, "style": 1, "skirt": 0, "beard": 0}

const HAIR_STYLES: Array[String] = ["Short", "Long", "Puffs", "Curly", "None", "Spiky"]
const PARENT_TITLES: Array[String] = ["Mom", "Dad", "Grandma", "Grandpa", "Aunt", "Uncle"]

const SKIN_TONES: Array[Color] = [
	Color("#f9dcc4"), Color("#f1c27d"), Color("#d99e6c"),
	Color("#b97a50"), Color("#8d5524"), Color("#5c3a21"),
]
const HAIR_COLORS: Array[Color] = [
	Color("#2b1b12"), Color("#4a2c1a"), Color("#a0522d"), Color("#d4a017"),
	Color("#c0c0c0"), Color("#1a1a1a"), Color("#8e3b8e"), Color("#f7d117"),
]
const CLOTHES: Array[Color] = [
	Color("#e63946"), Color("#f4a261"), Color("#2a9d8f"), Color("#457b9d"),
	Color("#8e44ad"), Color("#f1c40f"), Color("#ff6fb5"), Color("#2d3142"), Color("#ff7b00"),
]
const PANTS: Array[Color] = [
	Color("#2d3142"), Color("#3a5a8c"), Color("#6b705c"), Color("#7f5539"), Color("#9a9ea5"),
]


func _ready() -> void:
	_ensure_actions()
	_ensure_buses()
	load_settings()
	get_tree().root.theme = make_theme()
	apply_audio()


# ---------------------------------------------------------------- input
func _ensure_actions() -> void:
	var map := {
		"steer_left": [KEY_LEFT, KEY_A],
		"steer_right": [KEY_RIGHT, KEY_D],
		"go": [KEY_UP, KEY_W],
		"brake": [KEY_DOWN, KEY_S, KEY_SPACE],
		"pause": [KEY_ESCAPE, KEY_P],
	}
	for action: String in map:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: int in map[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)


# ---------------------------------------------------------------- audio
func _ensure_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


func apply_audio() -> void:
	var m := AudioServer.get_bus_index("Music")
	var s := AudioServer.get_bus_index("SFX")
	if m != -1:
		AudioServer.set_bus_volume_db(m, linear_to_db(maxf(music_volume, 0.0001)))
		AudioServer.set_bus_mute(m, music_volume <= 0.001)
	if s != -1:
		AudioServer.set_bus_volume_db(s, linear_to_db(maxf(sfx_volume, 0.0001)))
		AudioServer.set_bus_mute(s, sfx_volume <= 0.001)


# ---------------------------------------------------------------- save / load
func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("options", "calm_mode", calm_mode)
	cfg.set_value("options", "reduced_motion", reduced_motion)
	cfg.set_value("options", "smell_effects", smell_effects)
	cfg.set_value("options", "brand_free", brand_free)
	cfg.set_value("options", "music_volume", music_volume)
	cfg.set_value("options", "sfx_volume", sfx_volume)
	cfg.set_value("progress", "hint_level", hint_level)
	cfg.set_value("progress", "morning_wins", morning_wins)
	cfg.set_value("progress", "best_stars", best_stars)
	cfg.set_value("progress", "trunk_wins", trunk_wins)
	cfg.set_value("progress", "checkout_wins", checkout_wins)
	cfg.set_value("progress", "home_wins", home_wins)
	cfg.set_value("progress", "days_done", days_done)
	cfg.set_value("looks", "cart_skin", cart_skin)
	cfg.set_value("names", "kid_name", kid_name)
	cfg.set_value("names", "parent_title", parent_title)
	cfg.set_value("names", "parent_name", parent_name)
	cfg.set_value("looks", "james", james)
	cfg.set_value("looks", "mom", mom)
	cfg.save(SAVE_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	calm_mode = cfg.get_value("options", "calm_mode", calm_mode)
	reduced_motion = cfg.get_value("options", "reduced_motion", reduced_motion)
	smell_effects = cfg.get_value("options", "smell_effects", smell_effects)
	brand_free = cfg.get_value("options", "brand_free", brand_free)
	music_volume = cfg.get_value("options", "music_volume", music_volume)
	sfx_volume = cfg.get_value("options", "sfx_volume", sfx_volume)
	hint_level = cfg.get_value("progress", "hint_level", hint_level)
	morning_wins = cfg.get_value("progress", "morning_wins", morning_wins)
	best_stars = cfg.get_value("progress", "best_stars", best_stars)
	trunk_wins = cfg.get_value("progress", "trunk_wins", trunk_wins)
	checkout_wins = cfg.get_value("progress", "checkout_wins", checkout_wins)
	home_wins = cfg.get_value("progress", "home_wins", home_wins)
	days_done = cfg.get_value("progress", "days_done", days_done)
	cart_skin = cfg.get_value("looks", "cart_skin", cart_skin)
	kid_name = cfg.get_value("names", "kid_name", kid_name)
	parent_title = cfg.get_value("names", "parent_title", parent_title)
	parent_name = cfg.get_value("names", "parent_name", parent_name)
	james = _merged(james, cfg.get_value("looks", "james", {}))
	mom = _merged(mom, cfg.get_value("looks", "mom", {}))


func _merged(base: Dictionary, extra: Dictionary) -> Dictionary:
	var out := base.duplicate()
	for k in extra:
		if out.has(k):
			out[k] = extra[k]
	return out


func cart_unlocked(i: int) -> bool:
	return best_stars >= int(CART_SKINS[i].stars)


func changed() -> void:
	apply_audio()
	save_settings()
	settings_changed.emit()


# ---------------------------------------------------------------- helpers
func register_morning_win() -> void:
	morning_wins += 1
	hint_level = maxi(0, 3 - morning_wins)
	save_settings()


func go_to(path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(path)


func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 30
	var states := {
		"normal": Color("#2a9d8f"),
		"hover": Color("#34b3a3"),
		"pressed": Color("#1f7a70"),
		"focus": Color("#34b3a3"),
		"disabled": Color("#7a8a88"),
	}
	for state: String in states:
		var sb := StyleBoxFlat.new()
		sb.bg_color = states[state]
		sb.set_corner_radius_all(18)
		sb.content_margin_left = 28
		sb.content_margin_right = 28
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
		sb.border_color = Color("#16534c")
		sb.border_width_bottom = 6
		t.set_stylebox(state, "Button", sb)
	t.set_color("font_color", "Button", Color.WHITE)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#fff8e7")
	panel.set_corner_radius_all(24)
	panel.border_color = Color("#2d3142")
	panel.border_width_bottom = 8
	panel.border_width_top = 4
	panel.border_width_left = 4
	panel.border_width_right = 4
	panel.content_margin_left = 32
	panel.content_margin_right = 32
	panel.content_margin_top = 24
	panel.content_margin_bottom = 24
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_color("font_color", "Label", Color("#2d3142"))
	return t
