extends Control
## Trunk packing: fit every bag into the car. Drag a bag from the tray into the trunk, tap a bag in the tray to turn it.
## Bags settle to the bottom like blocks. Nothing may rest on the eggs or the bread.

const COLS := 8
const ROWS := 5
const CELL := 76
const GRID_POS := Vector2(50, 170)
const TRAY_CELL := 26
const LIFT := Vector2(0, -70)   # held bag floats above the finger

# name, cells (col,row), color, fragile
const PIECES := [
	{"name": "Water case", "cells": [[0, 0], [1, 0], [2, 0], [3, 0]], "color": "#457b9d", "fragile": false},
	{"name": "Cereal and snacks", "cells": [[0, 0], [1, 0], [0, 1], [1, 1]], "color": "#f4a261", "fragile": false},
	{"name": "Big bag", "cells": [[0, 0], [0, 1], [0, 2], [1, 2]], "color": "#2a9d8f", "fragile": false},
	{"name": "Frozen bag", "cells": [[0, 0], [1, 0], [2, 0], [1, 1]], "color": "#8e44ad", "fragile": false},
	{"name": "Cans", "cells": [[1, 0], [2, 0], [0, 1], [1, 1]], "color": "#e63946", "fragile": false},
	{"name": "Eggs", "cells": [[0, 0], [1, 0]], "color": "#f1c40f", "fragile": true},
	{"name": "Bread", "cells": [[0, 0], [1, 0], [2, 0]], "color": "#d9b382", "fragile": true},
]

signal finished(moves: int)

var grid: Array = []                # grid[row][col] = piece id or -1
var tray: Array[Dictionary] = []    # {id, cells, color, fragile, name, placed, slot_pos}
var placed_cells: Dictionary = {}   # piece id -> Array of Vector2i
var held := -1
var held_offset := Vector2.ZERO
var pointer := Vector2.ZERO
var press_pos := Vector2.ZERO
var press_slot := -1
var moved_far := false
var message := "Drag each bag into the trunk."
var message_good := true
var moves := 0
var done := false
var _done_ui: Control


func _ready() -> void:
	UIKit.full_rect(self)
	for r in ROWS:
		var row := []
		for c in COLS:
			row.append(-1)
		grid.append(row)
	for i in PIECES.size():
		var p: Dictionary = PIECES[i]
		var cells: Array = []
		for c in p.cells:
			cells.append(Vector2i(c[0], c[1]))
		tray.append({"id": i, "cells": cells, "color": Color(p.color), "fragile": p.fragile, "name": p.name,
			"placed": false, "slot": Vector2(740 + (i % 2) * 260, 130 + (i / 2) * 135)})
	var undo := UIKit.button("Undo", undo_last, Vector2(160, 64))
	undo.position = Vector2(50, 620)
	add_child(undo)
	var menu := UIKit.button("Menu", func() -> void: GameState.go_to("res://scenes/main_menu.tscn"), Vector2(160, 64))
	menu.position = Vector2(230, 620)
	add_child(menu)
	queue_redraw()


# ---------- rules (testable without touch) ----------

static func normalized(cells: Array) -> Array:
	var minx := 999
	var miny := 999
	for c in cells:
		minx = mini(minx, c.x)
		miny = mini(miny, c.y)
	var out := []
	for c in cells:
		out.append(Vector2i(c.x - minx, c.y - miny))
	return out


static func rotated(cells: Array) -> Array:
	var out := []
	for c in cells:
		out.append(Vector2i(-c.y, c.x))
	return normalized(out)


func _free(col: int, row: int) -> bool:
	return col >= 0 and col < COLS and row >= 0 and row < ROWS and grid[row][col] == -1


func _fits(cells: Array, col: int, row: int) -> bool:
	for c in cells:
		if not _free(col + c.x, row + c.y):
			return false
	return true


## Where the piece would come to rest if dropped with its left edge at col. Returns row, or -1 if it cannot fit.
func landing_row(cells: Array, col: int) -> int:
	if not _fits(cells, col, 0):
		return -1
	var row := 0
	while _fits(cells, col, row + 1):
		row += 1
	return row


func _rests_on_fragile(cells: Array, col: int, row: int) -> bool:
	for c in cells:
		var below_r: int = row + c.y + 1
		var below_c: int = col + c.x
		if below_r < ROWS and grid[below_r][below_c] != -1:
			var below_id: int = grid[below_r][below_c]
			var is_own := false
			for cc in cells:
				if row + cc.y == below_r and col + cc.x == below_c:
					is_own = true
			if not is_own and tray[below_id].fragile:
				return true
	return false


## Try to place a piece. Returns "" when placed, otherwise a kind message.
func try_place(id: int, col: int) -> String:
	var p: Dictionary = tray[id]
	var row := landing_row(p.cells, col)
	if row < 0:
		return "That does not fit there. Try another spot."
	if _rests_on_fragile(p.cells, col, row):
		return "Careful! Nothing goes on the eggs or bread."
	var spots: Array[Vector2i] = []
	for c in p.cells:
		var s := Vector2i(col + c.x, row + c.y)
		grid[s.y][s.x] = id
		spots.append(s)
	placed_cells[id] = spots
	p.placed = true
	moves += 1
	Sfx.play("tap")
	_after_change()
	return ""


func undo_last() -> void:
	if done or placed_cells.is_empty():
		return
	var last: int = placed_cells.keys().back()
	_remove(last)
	message = "Put it back. No problem!"
	message_good = true
	Sfx.play("tap")
	queue_redraw()


func _remove(id: int) -> void:
	for s in placed_cells[id]:
		grid[s.y][s.x] = -1
	placed_cells.erase(id)
	tray[id].placed = false
	# anything that was resting on it drops down again
	_settle()


func _settle() -> void:
	var changed := true
	while changed:
		changed = false
		for id in placed_cells.keys():
			var spots: Array = placed_cells[id]
			var can_fall := true
			for s in spots:
				var below := Vector2i(s.x, s.y + 1)
				if below.y >= ROWS:
					can_fall = false
				elif grid[below.y][below.x] != -1 and grid[below.y][below.x] != id:
					can_fall = false
			if can_fall:
				for s in spots:
					grid[s.y][s.x] = -1
				var moved: Array[Vector2i] = []
				for s in spots:
					grid[s.y + 1][s.x] = id
					moved.append(Vector2i(s.x, s.y + 1))
				placed_cells[id] = moved
				changed = true


func _after_change() -> void:
	var all := true
	for p in tray:
		if not p.placed:
			all = false
	if all:
		_win()
	else:
		message = "Nice fit!"
		message_good = true
	queue_redraw()


func _win() -> void:
	done = true
	message = "Everything fits!"
	Sfx.play("win")
	GameState.trunk_wins += 1
	GameState.save_settings()
	finished.emit(moves)
	_done_ui = VBoxContainer.new()
	_done_ui.position = Vector2(740, 520)
	add_child(_done_ui)
	_done_ui.add_child(UIKit.button("Drive home", func() -> void: GameState.go_to("res://scenes/home.tscn"), Vector2(420, 84)))


# ---------- input ----------

func _slot_at(p: Vector2) -> int:
	for t in tray:
		if t.placed:
			continue
		var r := _tray_rect(t)
		if r.has_point(p):
			return t.id
	return -1


func _tray_rect(t: Dictionary) -> Rect2:
	var size := _extent(t.cells)
	return Rect2(t.slot - Vector2(8, 8), Vector2(size.x, size.y) * TRAY_CELL + Vector2(16, 16)).grow_individual(0, 0, 0, 0)


func _extent(cells: Array) -> Vector2i:
	var mx := 0
	var my := 0
	for c in cells:
		mx = maxi(mx, c.x)
		my = maxi(my, c.y)
	return Vector2i(mx + 1, my + 1)


func _gui_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			press_pos = event.position
			pointer = event.position
			press_slot = _slot_at(event.position)
			moved_far = false
		else:
			_release(event.position)
	elif event is InputEventMouseMotion and press_slot >= 0:
		pointer = event.position
		if not moved_far and pointer.distance_to(press_pos) > 14.0:
			moved_far = true
			held = press_slot
		queue_redraw()


func _release(pos: Vector2) -> void:
	if press_slot >= 0 and not moved_far:
		# a tap turns the bag
		var t: Dictionary = tray[press_slot]
		t.cells = rotated(t.cells)
		Sfx.play("tap")
	elif held >= 0:
		drop_at(held, pos + LIFT)
	held = -1
	press_slot = -1
	queue_redraw()


func drop_at(id: int, pos: Vector2) -> void:
	var p: Dictionary = tray[id]
	var local := pos - GRID_POS
	var size := _extent(p.cells)
	var col := int(floor(local.x / CELL - size.x * 0.5 + 0.5))
	if local.x < -CELL or local.x > COLS * CELL + CELL or local.y < -CELL * 2 or local.y > ROWS * CELL + CELL:
		message = "Drop bags inside the trunk."
		message_good = false
		return
	var msg := try_place(id, clampi(col, 0, COLS - size.x))
	if msg != "":
		message = msg
		message_good = false


# ---------- drawing ----------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#bfe3f2"))
	draw_rect(Rect2(0, 640, 1280, 80), Color("#8a8f98"))
	draw_string(ThemeDB.fallback_font, Vector2(50, 70), "Pack the trunk", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("#2d3142"))
	draw_string(ThemeDB.fallback_font, Vector2(50, 118), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 30,
		Color("#2d3142") if message_good else Color("#b5382b"))
	# trunk
	var tr := Rect2(GRID_POS - Vector2(12, 12), Vector2(COLS * CELL, ROWS * CELL) + Vector2(24, 24))
	draw_rect(tr, Color("#4b4f5c"))
	draw_rect(Rect2(GRID_POS, Vector2(COLS * CELL, ROWS * CELL)), Color("#d8d3c4"))
	for r in ROWS:
		for c in COLS:
			var rect := Rect2(GRID_POS + Vector2(c, r) * CELL, Vector2(CELL, CELL))
			draw_rect(rect, Color(0, 0, 0, 0.07), false, 2.0)
			if grid[r][c] != -1:
				_draw_block(rect, tray[grid[r][c]])
	# tray
	for t in tray:
		if t.placed:
			continue
		var is_held: bool = t.id == held
		var origin: Vector2 = t.slot
		draw_rect(_tray_rect(t), Color(1, 1, 1, 0.55 if not is_held else 0.2))
		for c in t.cells:
			var rect := Rect2(origin + Vector2(c.x, c.y) * TRAY_CELL, Vector2(TRAY_CELL, TRAY_CELL))
			_draw_block(rect, t, 0.35 if is_held else 1.0)
		draw_string(ThemeDB.fallback_font, origin + Vector2(0, _extent(t.cells).y * TRAY_CELL + 26), t.name,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#2d3142"))
	if not done:
		draw_string(ThemeDB.fallback_font, Vector2(740, 108), "Tap a bag to turn it. Drag it in.", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#5a6070"))
	# held piece and landing preview
	if held >= 0:
		var p: Dictionary = tray[held]
		var size_c := _extent(p.cells)
		var top_left := pointer + LIFT - Vector2(size_c.x, size_c.y) * CELL * 0.5
		for c in p.cells:
			_draw_block(Rect2(top_left + Vector2(c.x, c.y) * CELL, Vector2(CELL, CELL)), p, 0.8)
		var local := pointer + LIFT - GRID_POS
		var col := clampi(int(floor(local.x / CELL - size_c.x * 0.5 + 0.5)), 0, COLS - size_c.x)
		var row := landing_row(p.cells, col)
		if row >= 0:
			for c in p.cells:
				draw_rect(Rect2(GRID_POS + Vector2(col + c.x, row + c.y) * CELL, Vector2(CELL, CELL)), Color(p.color, 0.3))


func _draw_block(rect: Rect2, t: Dictionary, alpha: float = 1.0) -> void:
	var col: Color = t.color
	col.a = alpha
	draw_rect(rect.grow(-1), col)
	draw_rect(rect.grow(-1), Color(0, 0, 0, 0.35 * alpha), false, 3.0)
	if t.fragile:
		var c := rect.get_center()
		draw_circle(c, rect.size.x * 0.12, Color(1, 1, 1, 0.8 * alpha))
