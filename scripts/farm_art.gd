extends Control

signal plot_pressed(index: int)

const CROP_ATLAS: Texture2D = preload("res://assets/crops_growth.svg")
const MAP_COLS := 26
const MAP_ROWS := 22
const TILE_W := 104.0
const TILE_H := 52.0
const TILE_X := TILE_W * 0.5
const TILE_Y := TILE_H * 0.5
const MIN_ZOOM := 0.48
const MAX_ZOOM := 1.42
const CROP_SECONDS := {
	"Turnip": 120, "Carrot": 240, "Potato": 420, "Wheat": 600,
	"Tomato": 900, "Corn": 1200, "Pumpkin": 1800, "Strawberry": 2400,
	"Sunflower": 3000, "Grape": 4200, "Moonberry": 5400, "Crystalroot": 7200
}
const CROP_ARCHETYPE := {
	"Turnip": 0, "Carrot": 0, "Potato": 0,
	"Tomato": 1, "Strawberry": 1, "Moonberry": 1,
	"Wheat": 2, "Corn": 2, "Sunflower": 2, "Grape": 2, "Crystalroot": 2,
	"Pumpkin": 3
}
const AREA_BASE := {
	"Home": Vector2i(5, 5),
	"Meadow": Vector2i(15, 5),
	"Orchard": Vector2i(5, 13),
	"Riverside": Vector2i(15, 13),
	"Highlands": Vector2i(20, 4)
}
const BED_OFFSETS := [
	Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0),
	Vector2i(0, 2), Vector2i(2, 2), Vector2i(4, 2)
]

var plots: Array = []
var selected_index := -1
var built_buildings: Array[String] = []
var plot_grid_positions: Array[Vector2i] = []
var zoom := 0.68
var camera_offset := Vector2.ZERO
var animation_time := 0.0
var redraw_accumulator := 0.0

var mouse_down := false
var mouse_origin := Vector2.ZERO
var mouse_dragged := false
var touch_positions: Dictionary = {}
var touch_origins: Dictionary = {}
var touch_dragged: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	call_deferred("center_camera")
	set_process(true)

func _process(delta: float) -> void:
	animation_time += delta
	redraw_accumulator += delta
	if redraw_accumulator >= 0.075:
		redraw_accumulator = 0.0
		queue_redraw()

func set_farm_state(next_plots: Array, selected: int, buildings: Array) -> void:
	plots = next_plots.duplicate(true)
	selected_index = selected
	built_buildings.clear()
	for building_id in buildings:
		built_buildings.append(str(building_id))
	_rebuild_plot_positions()
	queue_redraw()

func _rebuild_plot_positions() -> void:
	plot_grid_positions.clear()
	var area_counts: Dictionary = {}
	for plot in plots:
		var area_id := str(plot.get("area", "Home"))
		var local_index := int(area_counts.get(area_id, 0))
		area_counts[area_id] = local_index + 1
		var base: Vector2i = AREA_BASE.get(area_id, AREA_BASE["Home"])
		var bed_offset: Vector2i = BED_OFFSETS[mini(local_index, BED_OFFSETS.size() - 1)]
		plot_grid_positions.append(base + bed_offset)

func center_camera() -> void:
	zoom = 0.68
	var map_center := _grid_position(12, 10)
	camera_offset = Vector2(size.x * 0.5, size.y * 0.48) - map_center * zoom
	_clamp_camera()
	queue_redraw()

func zoom_by(factor: float) -> void:
	_zoom_at(size * 0.5, factor)

func _zoom_at(screen_point: Vector2, factor: float) -> void:
	var world_point := (screen_point - camera_offset) / zoom
	zoom = clampf(zoom * factor, MIN_ZOOM, MAX_ZOOM)
	camera_offset = screen_point - world_point * zoom
	_clamp_camera()
	queue_redraw()

func _clamp_camera() -> void:
	var map_left := _grid_position(0, MAP_ROWS - 1).x - 90.0
	var map_right := _grid_position(MAP_COLS - 1, 0).x + 90.0
	var map_top := _grid_position(0, 0).y - 90.0
	var map_bottom := _grid_position(MAP_COLS - 1, MAP_ROWS - 1).y + 90.0
	var scaled_width := (map_right - map_left) * zoom
	var scaled_height := (map_bottom - map_top) * zoom
	if scaled_width <= size.x:
		camera_offset.x = (size.x - scaled_width) * 0.5 - map_left * zoom
	else:
		camera_offset.x = clampf(camera_offset.x, size.x - map_right * zoom, -map_left * zoom)
	if scaled_height <= size.y:
		camera_offset.y = (size.y - scaled_height) * 0.5 - map_top * zoom
	else:
		camera_offset.y = clampf(camera_offset.y, size.y - map_bottom * zoom, -map_top * zoom)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#26392c"))
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
	_draw_terrain()
	_draw_paths()
	_draw_water()
	_draw_fences_and_decor()
	_draw_buildings()
	_draw_trees()
	_draw_plots()
	_draw_animals_and_helpers()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _grid_position(col: int, row: int) -> Vector2:
	return Vector2(1010.0 + (float(col - row) * TILE_X), 85.0 + (float(col + row) * TILE_Y))

func _diamond(center: Vector2, width: float = TILE_W, height: float = TILE_H) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -height * 0.5),
		center + Vector2(width * 0.5, 0),
		center + Vector2(0, height * 0.5),
		center + Vector2(-width * 0.5, 0)
	])

func _draw_terrain() -> void:
	for row in range(MAP_ROWS):
		for col in range(MAP_COLS):
			var center := _grid_position(col, row)
			var water_tile := col >= 23 and row >= 2 and row <= 19
			var variation := (col * 17 + row * 29 + col * row * 3) % 7
			var grass_colors := [
				Color("#8eb96c"), Color("#91bd70"), Color("#85ad64"),
				Color("#9ac476"), Color("#86b06a"), Color("#94bb70"), Color("#80a65e")
			]
			var tile_color: Color = Color("#3c95aa") if water_tile else grass_colors[variation]
			draw_colored_polygon(_diamond(center), tile_color)
			if not water_tile:
				draw_line(center + Vector2(-34, 0), center + Vector2(0, 17), Color("#a5c981", 0.22), 1.2)
				draw_line(center + Vector2(0, 17), center + Vector2(34, 0), Color("#658f50", 0.28), 1.2)
				if variation == 2 or variation == 5:
					draw_circle(center + Vector2(-22, 3), 2.2, Color("#d6d58a", 0.8))
					draw_circle(center + Vector2(17, -7), 1.6, Color("#e3d89b", 0.8))
			else:
				var wave := sin(animation_time * 2.4 + float(col * 3 + row)) * 3.0
				draw_line(center + Vector2(-25, -4 + wave), center + Vector2(14, -4 + wave), Color("#9ae6e2", 0.55), 2.0)
				draw_line(center + Vector2(-8, 8 - wave), center + Vector2(25, 8 - wave), Color("#d1f4d9", 0.32), 1.3)

func _draw_paths() -> void:
	for row in range(MAP_ROWS):
		for col in range(MAP_COLS):
			var center := _grid_position(col, row)
			var path_tile: bool = (row >= 4 and row <= 14 and abs(col - 10) <= 1) or (col >= 7 and col <= 18 and abs(row - 9) <= 1)
			path_tile = path_tile or (row >= 8 and row <= 17 and abs(col - 14) <= 1)
			if path_tile:
				draw_colored_polygon(_diamond(center, TILE_W * 0.94, TILE_H * 0.94), Color("#c4ad83"))
				draw_line(center + Vector2(-27, 0), center + Vector2(0, 13), Color("#e0d0aa", 0.62), 1.2)
				draw_line(center + Vector2(0, 13), center + Vector2(27, 0), Color("#9f8969", 0.5), 1.0)
				if (col + row) % 3 == 0:
					draw_circle(center + Vector2(12, -4), 2.0, Color("#9f8a68"))

func _draw_water() -> void:
	for row in range(3, 19):
		var bank_center := _grid_position(22, row)
		draw_colored_polygon(PackedVector2Array([
			bank_center + Vector2(6, -TILE_Y),
			bank_center + Vector2(TILE_X + 8, 0),
			bank_center + Vector2(8, TILE_Y + 2),
			bank_center + Vector2(-TILE_X + 1, 0)
		]), Color("#6c8c55"))
		if row % 3 == 0:
			var ripple_x := 24.0 + sin(animation_time * 1.4 + row) * 10.0
			draw_arc(bank_center + Vector2(7, 0), 11.0, 0.2, 2.5, 18, Color("#b1f0e9", 0.6), 2.0)
			draw_circle(bank_center + Vector2(ripple_x, 8), 2.5, Color("#e1f3c2", 0.65))
	for col in range(22, 26):
		var top := _grid_position(col, 2)
		draw_colored_polygon(_diamond(top, TILE_W * 0.95, TILE_H * 0.9), Color("#3c9aac"))
	# A soft white cascade at the lower end of the stream.
	var waterfall := _grid_position(24, 17)
	for i in range(4):
		var sway := sin(animation_time * 4.0 + i) * 5.0
		draw_line(waterfall + Vector2(-15 + i * 9 + sway, -28), waterfall + Vector2(-12 + i * 9 + sway, 28), Color(0.75, 0.94, 0.91, 0.42), 3.0)

func _draw_fences_and_decor() -> void:
	# Fence runs around the central homestead and meadow.
	for col in range(4, 12):
		_draw_fence(_grid_position(col, 4), true)
	for row in range(4, 11):
		_draw_fence(_grid_position(4, row), false)
	for col in range(14, 22):
		_draw_fence(_grid_position(col, 4), true)
	for row in range(4, 11):
		_draw_fence(_grid_position(21, row), false)
	for i in range(8):
		var p := _grid_position(7 + i, 19)
		if i % 2 == 0:
			draw_circle(p + Vector2(0, -4), 4, Color("#e5d18d"))
			draw_circle(p + Vector2(5, -3), 2, Color("#a4cd67"))

func _draw_fence(p: Vector2, horizontal: bool) -> void:
	var d := Vector2(25, -13) if horizontal else Vector2(25, 13)
	var d2 := Vector2(25, -13) if horizontal else Vector2(-25, -13)
	draw_line(p + Vector2(-d.x, -d.y), p + Vector2(d.x, d.y), Color("#754a2d"), 6.0)
	draw_line(p + Vector2(-d2.x, -d2.y) + Vector2(0, -8), p + Vector2(d2.x, d2.y) + Vector2(0, -8), Color("#c08a4e"), 4.0)
	draw_line(p + Vector2(-d2.x, -d2.y) + Vector2(0, 2), p + Vector2(d2.x, d2.y) + Vector2(0, 2), Color("#9a683b"), 3.0)
	for side in [-1.0, 1.0]:
		draw_rect(Rect2(p + Vector2(side * d.x - 3, side * d.y - 13), Vector2(6, 25)), Color("#9a673d"))
		draw_rect(Rect2(p + Vector2(side * d.x - 4, side * d.y - 14), Vector2(8, 4)), Color("#dfb36c"))

func _draw_buildings() -> void:
	_draw_house(_grid_position(8, 3), "#56769a")
	_draw_barn(_grid_position(4, 8))
	_draw_windmill(_grid_position(14, 5))
	if built_buildings.has("Bakery"):
		_draw_bakery(_grid_position(18, 8))
	else:
		_draw_workshop(_grid_position(18, 8), "#95633e", false)
	if built_buildings.has("OilPress") or built_buildings.has("ArcaneStill"):
		_draw_workshop(_grid_position(21, 13), "#557b7d", true)
	if built_buildings.has("Mill"):
		_draw_workshop(_grid_position(12, 4), "#8b6946", false)
	if built_buildings.has("JamKitchen"):
		_draw_workshop(_grid_position(20, 7), "#9b6548", true)
	if built_buildings.has("Preserves"):
		_draw_workshop(_grid_position(17, 12), "#71805a", true)

func _draw_house(p: Vector2, roof_color: String) -> void:
	draw_colored_polygon(_diamond(p + Vector2(0, 12), 116, 58), Color("#4c573b"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-45, -12), p + Vector2(0, 14), p + Vector2(0, 70), p + Vector2(-45, 43)]), Color("#9c704c"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 14), p + Vector2(47, -12), p + Vector2(47, 43), p + Vector2(0, 70)]), Color("#765139"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-58, -18), p + Vector2(0, -54), p + Vector2(58, -18), p + Vector2(0, 19)]), Color(roof_color))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-58, -18), p + Vector2(0, 19), p + Vector2(0, 31), p + Vector2(-58, -6)]), Color("#314e70"))
	draw_line(p + Vector2(-53, -18), p + Vector2(0, -49), Color("#b9d1d1"), 3.0)
	draw_line(p + Vector2(0, -49), p + Vector2(54, -18), Color("#b9d1d1"), 3.0)
	draw_rect(Rect2(p + Vector2(-29, 3), Vector2(17, 25)), Color("#f6ca75"))
	draw_rect(Rect2(p + Vector2(-26, 7), Vector2(11, 16)), Color("#8fd0cf"))
	draw_rect(Rect2(p + Vector2(11, 18), Vector2(16, 39)), Color("#563a2b"))
	draw_circle(p + Vector2(20, 39), 2.2, Color("#e2bb70"))
	draw_rect(Rect2(p + Vector2(23, -23), Vector2(11, 20)), Color("#8e8170"))
	draw_circle(p + Vector2(30, -27 - sin(animation_time * 2.0) * 3.0), 7, Color(0.9, 0.9, 0.82, 0.25))
	draw_circle(p + Vector2(34, -38 - sin(animation_time * 2.0 + 1.0) * 4.0), 5, Color(0.9, 0.9, 0.82, 0.14))

func _draw_barn(p: Vector2) -> void:
	draw_colored_polygon(_diamond(p + Vector2(0, 13), 88, 45), Color("#66523d"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-34, -7), p + Vector2(0, 11), p + Vector2(0, 56), p + Vector2(-34, 38)]), Color("#9b673d"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 11), p + Vector2(36, -8), p + Vector2(36, 39), p + Vector2(0, 56)]), Color("#70482e"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-45, -9), p + Vector2(0, -41), p + Vector2(46, -9), p + Vector2(0, 19)]), Color("#8b4b3e"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-45, -9), p + Vector2(0, 19), p + Vector2(0, 28), p + Vector2(-45, 0)]), Color("#693a34"))
	draw_line(p + Vector2(-27, 17), p + Vector2(0, 32), Color("#d4a16b"), 3.0)
	draw_line(p + Vector2(27, 17), p + Vector2(0, 32), Color("#d4a16b"), 3.0)
	draw_rect(Rect2(p + Vector2(-12, 15), Vector2(24, 39)), Color("#593a2a"))
	draw_line(p + Vector2(-12, 15), p + Vector2(12, 54), Color("#c08b50"), 2.0)
	draw_line(p + Vector2(12, 15), p + Vector2(-12, 54), Color("#c08b50"), 2.0)

func _draw_windmill(p: Vector2) -> void:
	_draw_workshop(p + Vector2(0, 18), "#8c6d4b", false)
	var angle := animation_time * 0.48
	var hub := p + Vector2(0, -42)
	for i in range(4):
		var a := angle + float(i) * PI * 0.5
		var tip := hub + Vector2(cos(a), sin(a)) * 52.0
		var side := Vector2(-sin(a), cos(a)) * 9.0
		draw_colored_polygon(PackedVector2Array([hub + side * 0.25, tip + side, tip - side, hub - side * 0.25]), Color("#e9d4a1"))
		draw_line(hub, tip, Color("#8e673f"), 3.0)
	draw_circle(hub, 7, Color("#ba8346"))
	draw_circle(hub, 3, Color("#f1ce7c"))

func _draw_bakery(p: Vector2) -> void:
	_draw_workshop(p, "#5a7192", false)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-30, -11), p + Vector2(1, -31), p + Vector2(32, -12), p + Vector2(1, 8)]), Color("#9a5941"))
	draw_rect(Rect2(p + Vector2(-12, 21), Vector2(25, 21)), Color("#e8a344"))
	draw_arc(p + Vector2(0, 31), 13.0, PI, TAU, 18, Color("#ffdf91"), 3.0)
	draw_circle(p + Vector2(22, -8), 5, Color("#f5d07b"))

func _draw_workshop(p: Vector2, roof_color: String, glowing: bool) -> void:
	draw_colored_polygon(_diamond(p + Vector2(0, 15), 100, 50), Color("#4d5e42"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-38, -8), p + Vector2(0, 13), p + Vector2(0, 66), p + Vector2(-38, 44)]), Color("#9b6c47"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 13), p + Vector2(39, -8), p + Vector2(39, 44), p + Vector2(0, 66)]), Color("#6d4933"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-48, -11), p + Vector2(0, -41), p + Vector2(49, -11), p + Vector2(0, 19)]), Color(roof_color))
	draw_rect(Rect2(p + Vector2(-21, 15), Vector2(15, 25)), Color("#61412d"))
	draw_rect(Rect2(p + Vector2(9, 22), Vector2(13, 15)), Color("#f2c674"))
	draw_rect(Rect2(p + Vector2(23, -44), Vector2(10, 31)), Color("#7d7770"))
	if glowing:
		draw_circle(p + Vector2(27, -47 - sin(animation_time * 2.3) * 3.0), 9, Color(0.5, 0.92, 0.9, 0.23))
		draw_circle(p + Vector2(27, -48 - sin(animation_time * 2.3) * 3.0), 4, Color("#7fe4d6"))
	var puff := sin(animation_time * 1.6 + p.x * 0.01) * 3.0
	draw_circle(p + Vector2(28, -57 - puff), 7, Color(0.9, 0.92, 0.86, 0.22))
	draw_circle(p + Vector2(33, -69 - puff), 5, Color(0.9, 0.92, 0.86, 0.14))

func _draw_trees() -> void:
	var trees := [
		Vector2i(2, 3), Vector2i(14, 2), Vector2i(22, 4), Vector2i(3, 11),
		Vector2i(10, 18), Vector2i(20, 18), Vector2i(24, 20), Vector2i(2, 19)
	]
	for i in range(trees.size()):
		var grid: Vector2i = trees[i]
		_draw_tree(_grid_position(grid.x, grid.y), i)

func _draw_tree(p: Vector2, variant: int) -> void:
	draw_colored_polygon(_diamond(p + Vector2(0, 8), 58, 29), Color("#587946"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -2), p + Vector2(8, -2), p + Vector2(9, 34), p + Vector2(-7, 34)]), Color("#785032"))
	var leaf_colors := [Color("#477e4b"), Color("#639b4c"), Color("#8caa51"), Color("#a96e87")]
	var base_color: Color = leaf_colors[variant % leaf_colors.size()]
	var bob := sin(animation_time * 1.4 + variant) * 1.4
	draw_circle(p + Vector2(-13, -25 + bob), 26, base_color.darkened(0.12))
	draw_circle(p + Vector2(14, -31 - bob), 25, base_color)
	draw_circle(p + Vector2(0, -47 + bob), 24, base_color.lightened(0.08))
	draw_circle(p + Vector2(-18, -39), 4, Color("#b9d276", 0.8))
	draw_circle(p + Vector2(16, -20), 3, Color("#d6bf70", 0.85))
	if variant % 3 == 0:
		draw_circle(p + Vector2(-6, -42), 4, Color("#e35e4d"))
		draw_circle(p + Vector2(18, -34), 4, Color("#e35e4d"))
	elif variant % 3 == 1:
		for n in range(5):
			var a := float(n) * TAU / 5.0
			draw_circle(p + Vector2(cos(a) * 17.0, -39 + sin(a) * 13.0), 3.0, Color("#f2b3ce"))

func _draw_plots() -> void:
	_rebuild_plot_positions_if_needed()
	for i in range(plots.size()):
		if i >= plot_grid_positions.size():
			continue
		var grid: Vector2i = plot_grid_positions[i]
		var p := _grid_position(grid.x, grid.y)
		var plot: Dictionary = plots[i]
		var crop_id := str(plot.get("crop", ""))
		if crop_id == "":
			_draw_empty_bed(p)
		else:
			_draw_crop_sprite(p, plot)
		if i == selected_index:
			draw_colored_polygon(_diamond(p + Vector2(0, 2), 128, 64), Color(1.0, 0.84, 0.37, 0.13))
			var outline := _diamond(p + Vector2(0, 2), 132, 68)
			outline.append(outline[0])
			draw_polyline(outline, Color("#fff0a4"), 4.0, true)
		if crop_id != "" and _plot_ready(plot):
			draw_circle(p + Vector2(44, -42), 11, Color("#f1c85f"))
			draw_circle(p + Vector2(44, -42), 7, Color("#fff2a8"))
			draw_line(p + Vector2(44, -48), p + Vector2(44, -42), Color("#8b612b"), 2.0)

func _rebuild_plot_positions_if_needed() -> void:
	if plot_grid_positions.size() != plots.size():
		_rebuild_plot_positions()

func _draw_empty_bed(p: Vector2) -> void:
	draw_colored_polygon(_diamond(p + Vector2(0, 11), 124, 62), Color("#5c4934"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-56, -2), p + Vector2(0, 27), p + Vector2(0, 39), p + Vector2(-56, 10)]), Color("#89552e"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 27), p + Vector2(56, -2), p + Vector2(56, 10), p + Vector2(0, 39)]), Color("#6d4328"))
	draw_colored_polygon(_diamond(p + Vector2(0, 1), 116, 56), Color("#60412c"))
	for i in range(3):
		draw_line(p + Vector2(-42, -7 + i * 10), p + Vector2(42, -7 + i * 10), Color("#805438"), 2.0)
	draw_line(p + Vector2(-59, -2), p + Vector2(0, 28), Color("#d6a05c"), 5.0)
	draw_line(p + Vector2(0, 28), p + Vector2(59, -2), Color("#c48a4b"), 5.0)
	draw_line(p + Vector2(-59, -2), p + Vector2(0, -31), Color("#d6a05c"), 5.0)
	draw_line(p + Vector2(0, -31), p + Vector2(59, -2), Color("#c48a4b"), 5.0)
	for bolt in [Vector2(-55, -2), Vector2(0, -30), Vector2(55, -2)]:
		draw_circle(p + bolt, 2.4, Color("#f1c77e"))

func _draw_crop_sprite(p: Vector2, plot: Dictionary) -> void:
	var crop_id := str(plot.get("crop", "Turnip"))
	var archetype := int(CROP_ARCHETYPE.get(crop_id, 0))
	var stage := _growth_stage(plot)
	var source := Rect2(archetype * 96.0, stage * 96.0, 96.0, 96.0)
	var destination := Rect2(p + Vector2(-70, -83), Vector2(140, 140))
	draw_texture_rect_region(CROP_ATLAS, destination, source, Color.WHITE, false, true)
	var remaining := maxi(0, int(plot.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))
	if remaining > 0:
		var bar_width := 36.0
		var progress := _growth_progress(plot)
		draw_rect(Rect2(p + Vector2(-bar_width * 0.5, 36), Vector2(bar_width, 4)), Color("#453b2c"))
		draw_rect(Rect2(p + Vector2(-bar_width * 0.5, 36), Vector2(bar_width * progress, 4)), Color("#8acb62"))

func _growth_stage(plot: Dictionary) -> int:
	var progress := _growth_progress(plot)
	if progress < 0.34:
		return 0
	if progress < 0.72:
		return 1
	return 2

func _growth_progress(plot: Dictionary) -> float:
	var crop_id := str(plot.get("crop", "Turnip"))
	var duration := maxi(1, int(CROP_SECONDS.get(crop_id, 120)))
	var planted_at := int(plot.get("planted_at", int(plot.get("ready_at", 0)) - duration))
	var elapsed := int(Time.get_unix_time_from_system()) - planted_at
	return clampf(float(elapsed) / float(duration), 0.0, 1.0)

func _plot_ready(plot: Dictionary) -> bool:
	return str(plot.get("crop", "")) != "" and int(plot.get("ready_at", 0)) <= int(Time.get_unix_time_from_system())

func _draw_animals_and_helpers() -> void:
	_draw_farmer(_grid_position(10, 8))
	_draw_robot(_grid_position(12, 7))
	_draw_chicken(_grid_position(5, 10), 0.0)
	_draw_chicken(_grid_position(6, 10), 1.4)
	_draw_sheep(_grid_position(3, 17))

func _draw_farmer(p: Vector2) -> void:
	var bob := sin(animation_time * 4.0) * 2.0
	_draw_ellipse(p + Vector2(0, 5), Vector2(13, 6), Color(0.15, 0.2, 0.13, 0.28))
	draw_line(p + Vector2(-4, 9 + bob), p + Vector2(-7, 22 + bob), Color("#513b2e"), 5.0)
	draw_line(p + Vector2(4, 9 - bob), p + Vector2(7, 22 - bob), Color("#513b2e"), 5.0)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-11, -11 + bob), p + Vector2(0, -17 + bob), p + Vector2(11, -11 + bob), p + Vector2(8, 12 + bob), p + Vector2(-8, 12 + bob)]), Color("#567d9a"))
	draw_line(p + Vector2(-9, -5 + bob), p + Vector2(-17, 5 + bob), Color("#c99b70"), 4.0)
	draw_line(p + Vector2(9, -5 + bob), p + Vector2(17, 2 + bob), Color("#c99b70"), 4.0)
	draw_circle(p + Vector2(0, -22 + bob), 8, Color("#d7a77f"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(-10, -25 + bob), p + Vector2(-6, -37 + bob), p + Vector2(7, -37 + bob), p + Vector2(11, -25 + bob)]), Color("#755035"))
	draw_rect(Rect2(p + Vector2(-8, -28 + bob), Vector2(16, 3)), Color("#b78749"))

func _draw_robot(p: Vector2) -> void:
	var bob := sin(animation_time * 2.8 + 1.0) * 2.0
	_draw_ellipse(p + Vector2(0, 5), Vector2(18, 7), Color(0.12, 0.18, 0.18, 0.3))
	draw_line(p + Vector2(-9, 5 + bob), p + Vector2(-11, 17 + bob), Color("#9a7247"), 5.0)
	draw_line(p + Vector2(9, 5 + bob), p + Vector2(11, 17 + bob), Color("#9a7247"), 5.0)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-15, -9 + bob), p + Vector2(-10, -22 + bob), p + Vector2(10, -22 + bob), p + Vector2(15, -9 + bob), p + Vector2(11, 7 + bob), p + Vector2(-11, 7 + bob)]), Color("#b58b4c"))
	draw_circle(p + Vector2(0, -30 + bob), 13, Color("#a97b43"))
	draw_circle(p + Vector2(0, -30 + bob), 9, Color("#293c42"))
	draw_circle(p + Vector2(-4, -31 + bob), 2.5, Color("#8cf0db"))
	draw_circle(p + Vector2(4, -31 + bob), 2.5, Color("#8cf0db"))
	draw_circle(p + Vector2(0, -7 + bob), 3.0, Color("#7ce2d0"))

func _draw_chicken(p: Vector2, phase: float) -> void:
	var bob := sin(animation_time * 4.0 + phase) * 1.6
	_draw_ellipse(p + Vector2(0, 5), Vector2(10, 4), Color(0.1, 0.16, 0.1, 0.22))
	_draw_ellipse(p + Vector2(0, -2 + bob), Vector2(9, 7), Color("#f4ead0"))
	draw_circle(p + Vector2(7, -8 + bob), 4, Color("#fff3df"))
	draw_circle(p + Vector2(9, -9 + bob), 1.0, Color("#29221c"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(12, -8 + bob), p + Vector2(18, -6 + bob), p + Vector2(12, -4 + bob)]), Color("#e8a449"))
	draw_circle(p + Vector2(7, -13 + bob), 2.0, Color("#d95e4d"))

func _draw_sheep(p: Vector2) -> void:
	var bob := sin(animation_time * 1.8) * 1.0
	_draw_ellipse(p + Vector2(0, 7), Vector2(17, 6), Color(0.1, 0.16, 0.1, 0.22))
	for i in range(6):
		var a := float(i) * TAU / 6.0
		draw_circle(p + Vector2(cos(a) * 8.0, sin(a) * 6.0 - 2 + bob), 6, Color("#f1ead8"))
	draw_circle(p + Vector2(13, -4 + bob), 6, Color("#d6b9a1"))
	draw_circle(p + Vector2(15, -5 + bob), 1.0, Color("#342d27"))

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var a := float(i) * TAU / 20.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				mouse_down = true
				mouse_origin = event.position
				mouse_dragged = false
			else:
				if mouse_down and not mouse_dragged:
					_handle_tap(event.position)
				mouse_down = false
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at(event.position, 1.12)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at(event.position, 0.89)
	elif event is InputEventMouseMotion and mouse_down:
		if event.relative.length() > 1.0:
			camera_offset += event.relative
			_clamp_camera()
			if event.position.distance_to(mouse_origin) > 8.0:
				mouse_dragged = true
			queue_redraw()
	elif event is InputEventScreenTouch:
		if event.pressed:
			touch_positions[event.index] = event.position
			touch_origins[event.index] = event.position
			touch_dragged[event.index] = false
		else:
			if touch_positions.has(event.index):
				var origin: Vector2 = touch_origins.get(event.index, event.position)
				var moved := bool(touch_dragged.get(event.index, false))
				if touch_positions.size() == 1 and not moved:
					_handle_tap(event.position)
				touch_positions.erase(event.index)
				touch_origins.erase(event.index)
				touch_dragged.erase(event.index)
	elif event is InputEventScreenDrag:
		if touch_positions.has(event.index):
			var old_positions: Array = touch_positions.values()
			touch_positions[event.index] = event.position
			if touch_positions.size() >= 2:
				var touch_keys: Array = touch_positions.keys()
				var key_a: int = int(touch_keys[0])
				var key_b: int = int(touch_keys[1])
				var old_a: Vector2 = Vector2(old_positions[0])
				var old_b: Vector2 = Vector2(old_positions[1])
				var new_a: Vector2 = Vector2(touch_positions[key_a])
				var new_b: Vector2 = Vector2(touch_positions[key_b])
				var old_mid: Vector2 = (old_a + old_b) * 0.5
				var new_mid: Vector2 = (new_a + new_b) * 0.5
				var old_distance: float = old_a.distance_to(old_b)
				var new_distance: float = new_a.distance_to(new_b)
				if old_distance > 1.0:
					_zoom_at(old_mid, new_distance / old_distance)
				camera_offset += new_mid - old_mid
				_clamp_camera()
			else:
				camera_offset += event.relative
				_clamp_camera()
			var origin: Vector2 = touch_origins.get(event.index, event.position)
			if event.position.distance_to(origin) > 8.0:
				touch_dragged[event.index] = true
			queue_redraw()
	elif event is InputEventMagnifyGesture:
		_zoom_at(event.position, event.factor)

func _handle_tap(screen_point: Vector2) -> void:
	var world_point := (screen_point - camera_offset) / zoom
	var best_index := -1
	var best_distance := INF
	for i in range(plot_grid_positions.size()):
		var grid: Vector2i = plot_grid_positions[i]
		var center := _grid_position(grid.x, grid.y)
		var dx := absf(world_point.x - center.x)
		var dy := absf(world_point.y - center.y)
		if dx <= 66.0 and dy <= 42.0:
			var distance := dx + dy * 1.4
			if distance < best_distance:
				best_distance = distance
				best_index = i
	if best_index >= 0:
		plot_pressed.emit(best_index)
