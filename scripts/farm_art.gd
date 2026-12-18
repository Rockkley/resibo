extends Control

signal plot_pressed(index: int)
signal building_pressed(building_id: String)
signal cell_pressed(cell: Vector2i, area_id: String)

const WORLD_TEXTURE: Texture2D = preload("res://assets/farm_background.svg")
const CROP_ATLAS: Texture2D = preload("res://assets/crops_growth.svg")
const OBJECTS_ATLAS: Texture2D = preload("res://assets/farm_buildings.svg")

const WORLD_SIZE := Vector2(1600.0, 900.0)
const GRID_ORIGIN := Vector2(800.0, 58.0)
const GRID_STEP_X := 65.0
const GRID_STEP_Y := 32.0
const GRID_COLS := 16
const GRID_ROWS := 12
const TILE_WIDTH := GRID_STEP_X * 2.0
const TILE_HEIGHT := GRID_STEP_Y * 2.0
const MIN_ZOOM := 0.42
const MAX_ZOOM := 1.55
const INITIAL_ZOOM := 0.82

# Five distinct, non-overlapping estate parcels. Each parcel is a 4x4 cell
# construction zone. The farmer owns Home from the beginning.
const AREA_BOUNDS := {
	"Orchard": Rect2i(2, 4, 4, 4),
	"Home": Rect2i(6, 4, 4, 4),
	"Meadow": Rect2i(10, 4, 4, 4),
	"Riverside": Rect2i(2, 8, 4, 4),
	"Highlands": Rect2i(10, 8, 4, 4)
}

const CROP_SECONDS := {
	"Turnip": 120, "Carrot": 240, "Potato": 420, "Wheat": 600,
	"Tomato": 900, "Corn": 1200, "Pumpkin": 1800, "Strawberry": 2400,
	"Sunflower": 3000, "Grape": 4200, "Moonberry": 5400, "Crystalroot": 7200
}
const CROP_ARCHETYPE := {
	"Turnip": 0, "Potato": 0, "Crystalroot": 0,
	"Carrot": 1,
	"Wheat": 2, "Corn": 2, "Sunflower": 2,
	"Tomato": 3, "Strawberry": 3, "Moonberry": 3, "Grape": 3, "Pumpkin": 3
}
const CROP_TINTS := {
	"Turnip": Color("#fff4e2"), "Carrot": Color("#ffd0a0"), "Potato": Color("#ddc39d"),
	"Tomato": Color("#ffc1af"), "Strawberry": Color("#ffd0e0"), "Moonberry": Color("#d1caff"),
	"Wheat": Color("#fff0ba"), "Corn": Color("#ffdf83"), "Sunflower": Color("#ffe7a0"),
	"Grape": Color("#d4bbf2"), "Crystalroot": Color("#b7f4e7"), "Pumpkin": Color("#ffca7d")
}
const BUILDING_SPRITE := {
	"JamKitchen": 0, "OilPress": 1, "Mill": 2,
	"Bakery": 3, "Preserves": 4, "ArcaneStill": 5
}
const BUILDING_TINT := {
	"JamKitchen": Color("#ffe8d2"), "OilPress": Color("#fff0c1"),
	"Mill": Color.WHITE, "Bakery": Color.WHITE,
	"Preserves": Color("#e3f0c8"), "ArcaneStill": Color("#c6e5ff")
}

var plots: Array = []
var buildings: Dictionary = {}
var unlocked_areas: Dictionary = {"Home": true}
var selected_index := -1
var selected_building_id := ""
var placement_mode := ""
var placement_area := ""
var placement_valid_cells: Array[Vector2i] = []

var zoom := INITIAL_ZOOM
var camera_offset := Vector2.ZERO
var current_time := 0
var animation_time := 0.0
var elapsed_since_draw := 0.0
var mouse_down := false
var mouse_origin := Vector2.ZERO
var mouse_dragged := false
var touch_positions: Dictionary = {}
var touch_origins: Dictionary = {}
var touch_dragged: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	current_time = int(Time.get_unix_time_from_system())
	call_deferred("center_camera")
	set_process(true)

func _process(delta: float) -> void:
	animation_time += delta
	elapsed_since_draw += delta
	# Decorative animation runs at 30 Hz; crop growth itself is timestamp based.
	if elapsed_since_draw >= 1.0 / 30.0:
		elapsed_since_draw = fposmod(elapsed_since_draw, 1.0 / 30.0)
		current_time = int(Time.get_unix_time_from_system())
		queue_redraw()

func set_farm_state(next_plots: Array, next_buildings: Dictionary, next_unlocked: Dictionary, selected: int, selected_building: String, mode: String, area_id: String) -> void:
	plots = next_plots.duplicate(true)
	buildings = next_buildings.duplicate(true)
	unlocked_areas = next_unlocked.duplicate(true)
	selected_index = selected
	selected_building_id = selected_building
	placement_mode = mode
	placement_area = area_id
	_rebuild_valid_cells()
	queue_redraw()

func set_clock_now(timestamp: int) -> void:
	current_time = timestamp
	queue_redraw()

func _rebuild_valid_cells() -> void:
	placement_valid_cells.clear()
	if placement_mode == "":
		return
	var areas_to_show: Array[String] = []
	if placement_mode == "building" and placement_area == "":
		for area_id in AREA_BOUNDS.keys():
			if bool(unlocked_areas.get(area_id, false)):
				areas_to_show.append(str(area_id))
	else:
		areas_to_show.append(placement_area)
	for area_id in areas_to_show:
		var bounds: Rect2i = AREA_BOUNDS.get(area_id, Rect2i())
		for row in range(bounds.position.y, bounds.position.y + bounds.size.y):
			for col in range(bounds.position.x, bounds.position.x + bounds.size.x):
				var cell := Vector2i(col, row)
				if _cell_is_free(cell):
					placement_valid_cells.append(cell)

func center_camera() -> void:
	zoom = clampf(minf(size.x / WORLD_SIZE.x, size.y / WORLD_SIZE.y) * 1.10, MIN_ZOOM, MAX_ZOOM)
	camera_offset = (size - WORLD_SIZE * zoom) * 0.5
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
	var scaled_size := WORLD_SIZE * zoom
	if scaled_size.x <= size.x:
		camera_offset.x = (size.x - scaled_size.x) * 0.5
	else:
		camera_offset.x = clampf(camera_offset.x, size.x - scaled_size.x, 0.0)
	if scaled_size.y <= size.y:
		camera_offset.y = (size.y - scaled_size.y) * 0.5
	else:
		camera_offset.y = clampf(camera_offset.y, size.y - scaled_size.y, 0.0)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#263e36"))
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
	draw_texture_rect(WORLD_TEXTURE, Rect2(Vector2.ZERO, WORLD_SIZE), false)
	_draw_locked_zones()
	if placement_mode != "":
		_draw_placement_grid()
	_draw_world_objects()
	_draw_world_ambience()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_locked_zones() -> void:
	for area_id in AREA_BOUNDS.keys():
		if bool(unlocked_areas.get(area_id, false)):
			continue
		var bounds: Rect2i = AREA_BOUNDS[area_id]
		for row in range(bounds.position.y, bounds.position.y + bounds.size.y):
			for col in range(bounds.position.x, bounds.position.x + bounds.size.x):
				var center := _grid_to_world(Vector2i(col, row))
				draw_colored_polygon(_diamond(center, TILE_WIDTH, TILE_HEIGHT), Color(0.035, 0.08, 0.07, 0.46))
				draw_polyline(_closed_diamond(center, TILE_WIDTH, TILE_HEIGHT), Color(0.82, 0.72, 0.48, 0.16), 1.2, true)

func _draw_placement_grid() -> void:
	for cell in placement_valid_cells:
		var center := _grid_to_world(cell)
		draw_colored_polygon(_diamond(center, TILE_WIDTH - 5.0, TILE_HEIGHT - 5.0), Color(0.35, 0.85, 0.45, 0.13))
		draw_polyline(_closed_diamond(center, TILE_WIDTH - 5.0, TILE_HEIGHT - 5.0), Color(0.73, 0.94, 0.61, 0.7), 1.8, true)
	var blocked_areas: Array[String] = []
	if placement_mode == "building" and placement_area == "":
		for area_id in AREA_BOUNDS.keys():
			if bool(unlocked_areas.get(area_id, false)):
				blocked_areas.append(str(area_id))
	else:
		blocked_areas.append(placement_area)
	for area_id in blocked_areas:
		for cell in _all_cells_in_area(area_id):
			if _cell_is_free(cell):
				continue
			var center := _grid_to_world(cell)
			draw_polyline(_closed_diamond(center, TILE_WIDTH - 5.0, TILE_HEIGHT - 5.0), Color(0.95, 0.54, 0.38, 0.35), 1.5, true)

func _draw_world_objects() -> void:
	var draw_items: Array[Dictionary] = []
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		if not plot.has("cell_x") or not plot.has("cell_y"):
			continue
		var pos := _grid_to_world(Vector2i(int(plot["cell_x"]), int(plot["cell_y"])))
		draw_items.append({"kind": "plot", "index": i, "position": pos, "sort_y": pos.y})
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if not building.has("cell_x") or not building.has("cell_y"):
			continue
		var pos := _grid_to_world(Vector2i(int(building["cell_x"]), int(building["cell_y"])))
		draw_items.append({"kind": "building", "id": str(building_id), "position": pos, "sort_y": pos.y})
	draw_items.sort_custom(_sort_draw_items)
	for item in draw_items:
		if str(item["kind"]) == "plot":
			_draw_plot(int(item["index"]), Vector2(item["position"]))
		else:
			_draw_building(str(item["id"]), Vector2(item["position"]))

func _sort_draw_items(a: Dictionary, b: Dictionary) -> bool:
	return float(a["sort_y"]) < float(b["sort_y"])

func _draw_plot(index: int, center: Vector2) -> void:
	var plot: Dictionary = plots[index]
	var crop_id := str(plot.get("crop", ""))
	if crop_id == "":
		_draw_empty_bed(center)
	else:
		_draw_crop(center, crop_id, plot, index)
	if index == selected_index:
		draw_colored_polygon(_diamond(center + Vector2(0, 3), 100, 50), Color(1.0, 0.83, 0.37, 0.11))
		draw_polyline(_closed_diamond(center + Vector2(0, 3), 102, 52), Color("#ffe6a0"), 3.0, true)

func _draw_empty_bed(center: Vector2) -> void:
	# Raised bed with visible soil, wooden side faces and corner joints.
	_draw_ellipse(center + Vector2(0, 14), Vector2(58, 17), Color(0.12, 0.19, 0.12, 0.24))
	var top := _diamond(center + Vector2(0, -7), 116, 58)
	draw_colored_polygon(PackedVector2Array([top[3], top[2], top[2] + Vector2(0, 15), top[3] + Vector2(0, 15)]), Color("#87532f"))
	draw_colored_polygon(PackedVector2Array([top[2], top[1], top[1] + Vector2(0, 15), top[2] + Vector2(0, 15)]), Color("#a56a3d"))
	draw_colored_polygon(top, Color("#6e472f"))
	draw_colored_polygon(_diamond(center + Vector2(0, -11), 106, 48), Color("#503528"))
	for furrow in range(3):
		var y := -25.0 + float(furrow) * 14.0
		draw_line(center + Vector2(-34, y), center + Vector2(34, y), Color("#8a5c3b", 0.72), 2.0)
	var frame := _closed_diamond(center + Vector2(0, -11), 116, 58)
	draw_polyline(frame, Color("#d3a064"), 8.0, true)
	draw_polyline(frame, Color("#80502e"), 2.0, true)
	for bolt in [Vector2(-56, -11), Vector2(0, -40), Vector2(56, -11)]:
		draw_circle(center + bolt, 3.0, Color("#f0c77c"))


func _draw_crop(center: Vector2, crop_id: String, plot: Dictionary, index: int) -> void:
	var archetype := int(CROP_ARCHETYPE.get(crop_id, 0))
	var stage := _growth_stage(plot, crop_id)
	var source := Rect2(archetype * 96.0, stage * 96.0, 96.0, 96.0)
	var bob := 0.0
	# Sprite atlas frame includes the wooden bed and soil, so the plant grows from
	# the same ground plane as the bed rather than hovering above it.
	var destination := Rect2(center + Vector2(-66, -132 + bob), Vector2(132, 132))
	draw_texture_rect_region(CROP_ATLAS, destination, source, CROP_TINTS.get(crop_id, Color.WHITE), false, true)
	var remaining := maxi(0, int(plot.get("ready_at", 0)) - current_time)
	if remaining > 0:
		var ratio := _growth_progress(plot, crop_id)
		var bar_rect := Rect2(center + Vector2(-24, 8), Vector2(48, 4))
		draw_rect(bar_rect, Color("#45372b"))
		draw_rect(Rect2(bar_rect.position, Vector2(48.0 * ratio, 4)), Color("#8fc96a"))
	else:
		var glow := 0.42 + sin(animation_time * 3.0 + index) * 0.12
		draw_circle(center + Vector2(44, -73), 8, Color(1.0, 0.83, 0.4, glow))
		draw_circle(center + Vector2(44, -73), 4, Color("#fff0b5"))

func _growth_stage(plot: Dictionary, crop_id: String) -> int:
	var ratio := _growth_progress(plot, crop_id)
	if ratio < 0.34:
		return 0
	if ratio < 0.72:
		return 1
	return 2

func _growth_progress(plot: Dictionary, crop_id: String) -> float:
	var duration := maxi(1, int(CROP_SECONDS.get(crop_id, 120)))
	var planted_at := int(plot.get("planted_at", int(plot.get("ready_at", 0)) - duration))
	return clampf(float(current_time - planted_at) / float(duration), 0.0, 1.0)

func _draw_building(building_id: String, center: Vector2) -> void:
	var sprite_col := int(BUILDING_SPRITE.get(building_id, 0))
	var source := Rect2(float(sprite_col % 3) * 256.0, float(sprite_col / 3) * 256.0, 256.0, 256.0)
	var draw_size := Vector2(224, 224)
	var bob := 0.0
	var destination := Rect2(center + Vector2(-draw_size.x * 0.5, -draw_size.y + bob), draw_size)
	var tint: Color = BUILDING_TINT.get(building_id, Color.WHITE)
	draw_texture_rect_region(OBJECTS_ATLAS, destination, source, tint, false, true)
	if building_id == "Mill":
		_draw_windmill_blades(center + Vector2(0, -165))
	if bool(buildings[building_id].get("running", false)):
		var puff := 0.45 + sin(animation_time * 3.5) * 0.12
		draw_circle(center + Vector2(34, -draw_size.y - 10), 5, Color(0.91, 0.96, 0.88, puff))
	if building_id == selected_building_id:
		draw_polyline(_closed_diamond(center + Vector2(0, 2), 176, 92), Color("#ffe3a0"), 3.0, true)

func _draw_world_ambience() -> void:
	# Small ambient details are kept separate from the cached background texture.
	for i in range(6):
		var phase := animation_time * 0.65 + float(i) * 1.08
		var water_point := Vector2(1420.0 + sin(phase) * 38.0, 560.0 + float(i) * 34.0)
		draw_arc(water_point, 5.5 + sin(phase * 1.4) * 1.5, 0.15, 2.95, 12, Color(0.78, 1.0, 0.94, 0.28), 1.8)
	for i in range(4):
		var drift := fposmod(animation_time * 0.18 + float(i) * 0.25, 1.0)
		var mote := Vector2(330.0 + float(i) * 260.0 + sin(animation_time + i) * 10.0, 270.0 - drift * 110.0)
		draw_circle(mote, 2.2 + drift * 1.4, Color(1.0, 0.91, 0.63, 0.48 * (1.0 - drift)))
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if not bool(building.get("running", false)):
			continue
		var cell := Vector2i(int(building.get("cell_x", 0)), int(building.get("cell_y", 0)))
		var origin := _grid_to_world(cell) + Vector2(42, -166)
		for puff_index in range(3):
			var phase := fposmod(animation_time * 0.38 + float(puff_index) * 0.33, 1.0)
			var smoke := origin + Vector2(sin(animation_time * 1.4 + puff_index) * 4.0, -phase * 38.0)
			draw_circle(smoke, 4.0 + phase * 6.0, Color(0.95, 0.96, 0.89, 0.18 * (1.0 - phase)))

func _draw_windmill_blades(hub: Vector2) -> void:
	for blade_index in range(4):
		var angle := animation_time * 0.72 + float(blade_index) * TAU / 4.0
		var direction := Vector2(cos(angle), sin(angle))
		var side := Vector2(-direction.y, direction.x)
		var root := hub + direction * 7.0
		var tip := hub + direction * 76.0
		var blade := PackedVector2Array([
			root - side * 5.0,
			hub + direction * 23.0 - side * 8.0,
			tip - side * 11.0,
			tip + side * 11.0,
			hub + direction * 23.0 + side * 8.0,
			root + side * 5.0
		])
		draw_colored_polygon(blade, Color("#e7d5ac"))
		var outline := blade.duplicate()
		outline.append(outline[0])
		draw_polyline(outline, Color("#765237"), 2.5, true)
		draw_line(root, tip, Color("#9b7147"), 3.0, true)
	draw_circle(hub, 10.0, Color("#d6ad6c"))
	draw_circle(hub, 5.0, Color("#694b32"))

func _grid_to_world(cell: Vector2i) -> Vector2:
	return Vector2(
		GRID_ORIGIN.x + float(cell.x - cell.y) * GRID_STEP_X,
		GRID_ORIGIN.y + float(cell.x + cell.y) * GRID_STEP_Y
	)

func _all_cells_in_area(area_id: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not AREA_BOUNDS.has(area_id):
		return result
	var bounds: Rect2i = AREA_BOUNDS[area_id]
	for row in range(bounds.position.y, bounds.position.y + bounds.size.y):
		for col in range(bounds.position.x, bounds.position.x + bounds.size.x):
			result.append(Vector2i(col, row))
	return result

func _area_for_cell(cell: Vector2i) -> String:
	for area_id in AREA_BOUNDS.keys():
		var bounds: Rect2i = AREA_BOUNDS[area_id]
		if bounds.has_point(cell):
			return str(area_id)
	return ""

func _cell_is_free(cell: Vector2i) -> bool:
	var area_id := _area_for_cell(cell)
	if area_id == "" or not bool(unlocked_areas.get(area_id, false)):
		return false
	for plot in plots:
		var dx: int = abs(int(plot.get("cell_x", -99)) - cell.x)
		var dy: int = abs(int(plot.get("cell_y", -99)) - cell.y)
		if dx <= 1 and dy <= 1:
			return false
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		var dx: int = abs(int(building.get("cell_x", -99)) - cell.x)
		var dy: int = abs(int(building.get("cell_y", -99)) - cell.y)
		if dx <= 1 and dy <= 1:
			return false
	return true

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := float(i) * TAU / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _diamond(center: Vector2, width: float, height: float) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -height * 0.5),
		center + Vector2(width * 0.5, 0),
		center + Vector2(0, height * 0.5),
		center + Vector2(-width * 0.5, 0)
	])

func _closed_diamond(center: Vector2, width: float, height: float) -> PackedVector2Array:
	var points := _diamond(center, width, height)
	points.append(points[0])
	return points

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
				if touch_positions.size() == 1 and not bool(touch_dragged.get(event.index, false)):
					_handle_tap(event.position)
				touch_positions.erase(event.index)
				touch_origins.erase(event.index)
				touch_dragged.erase(event.index)
	elif event is InputEventScreenDrag:
		if touch_positions.has(event.index):
			var previous: Vector2 = touch_positions[event.index]
			touch_positions[event.index] = event.position
			if touch_positions.size() >= 2:
				var other_key := -1
				for key in touch_positions.keys():
					if int(key) != event.index:
						other_key = int(key)
						break
				if other_key >= 0:
					var other_position: Vector2 = touch_positions[other_key]
					var old_mid: Vector2 = (previous + other_position) * 0.5
					var new_mid: Vector2 = (event.position + other_position) * 0.5
					var old_distance: float = previous.distance_to(other_position)
					var new_distance: float = event.position.distance_to(other_position)
					if old_distance > 1.0:
						_zoom_at(old_mid, new_distance / old_distance)
					camera_offset += new_mid - old_mid
					touch_dragged[other_key] = true
					touch_dragged[event.index] = true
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
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		var cell := Vector2i(int(building.get("cell_x", -99)), int(building.get("cell_y", -99)))
		var center := _grid_to_world(cell)
		var bounds := Rect2(center + Vector2(-116, -230), Vector2(232, 245))
		if bounds.has_point(world_point):
			building_pressed.emit(str(building_id))
			return
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		var cell := Vector2i(int(plot.get("cell_x", -99)), int(plot.get("cell_y", -99)))
		var center := _grid_to_world(cell)
		var crop_bounds := Rect2(center + Vector2(-76, -148), Vector2(152, 168))
		if crop_bounds.has_point(world_point):
			plot_pressed.emit(i)
			return
	if placement_mode != "":
		var delta := world_point - GRID_ORIGIN
		var u := delta.x / GRID_STEP_X
		var v := delta.y / GRID_STEP_Y
		var col := int(round((u + v) * 0.5))
		var row := int(round((v - u) * 0.5))
		var cell := Vector2i(col, row)
		var area_id := _area_for_cell(cell)
		if area_id != "" and _cell_is_free(cell):
			cell_pressed.emit(cell, area_id)
