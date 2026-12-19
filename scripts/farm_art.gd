extends Control

signal plot_pressed(index: int)
signal building_pressed(building_id: String)
signal cell_pressed(cell: Vector2i, area_id: String)
signal entity_pressed(entity_id: String)

const WORLD_TEXTURE: Texture2D = preload("res://assets/farm_world.svg")
const CROP_ATLAS: Texture2D = preload("res://assets/crops_growth.svg")
const OBJECTS_ATLAS: Texture2D = preload("res://assets/farm_buildings.svg")

const WORLD_SIZE := Vector2(1600.0, 900.0)
const STATIC_BED_GROUND_POINTS := [Vector2(800, 516), Vector2(605, 594), Vector2(995, 594), Vector2(415, 699), Vector2(800, 729), Vector2(1180, 724)]
const STATIC_BUILDING_HOTSPOTS := {
	"Mill": Rect2(650, 175, 335, 370),
	"Bakery": Rect2(980, 165, 355, 395),
	"ArcaneStill": Rect2(1345, 300, 245, 330)
}
const STATIC_ENTITY_HOTSPOTS := {
	"Farmhouse": Rect2(85, 135, 520, 420),
	"Barn": Rect2(5, 340, 250, 290),
	"Farmer": Rect2(900, 555, 115, 155),
	"Dog": Rect2(1000, 620, 120, 105),
	"Cow": Rect2(1070, 710, 225, 150),
	"Chicken": Rect2(335, 640, 180, 115),
	"Waterwheel": Rect2(1360, 420, 230, 245),
	"Tree": Rect2(22, 635, 205, 245),
	"Well": Rect2(190, 620, 180, 165)
}
const GRID_ORIGIN := Vector2(600.0, 250.0)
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
	"Orchard": Rect2i(7, 9, 3, 3),
	"Home": Rect2i(10, 8, 3, 3),
	"Meadow": Rect2i(13, 5, 3, 3),
	"Riverside": Rect2i(13, 2, 3, 3),
	"Highlands": Rect2i(10, 1, 3, 3)
}

const CROP_SECONDS := {
	"Turnip": 120, "Carrot": 240, "Potato": 420, "Wheat": 600,
	"Tomato": 900, "Corn": 1200, "Pumpkin": 1800, "Strawberry": 2400,
	"Sunflower": 3000, "Grape": 4200, "Moonberry": 5400, "Crystalroot": 7200
}
const CROP_ARCHETYPE := {
	"Turnip": 0, "Carrot": 1, "Potato": 2, "Wheat": 3,
	"Tomato": 4, "Corn": 5, "Pumpkin": 6, "Strawberry": 7,
	"Sunflower": 8, "Grape": 9, "Moonberry": 10, "Crystalroot": 11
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
var animal_state: Dictionary = {}
var render_settings: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	current_time = int(Time.get_unix_time_from_system())
	call_deferred("center_camera")
	set_process(true)

func _process(delta: float) -> void:
	animation_time += delta
	elapsed_since_draw += delta
	# Animation quality can be reduced on slower devices without changing farm timers.
	var frame_interval := 0.5 if bool(render_settings.get("reduce_animations", false)) else 1.0 / 30.0
	if elapsed_since_draw >= frame_interval:
		elapsed_since_draw = fposmod(elapsed_since_draw, frame_interval)
		current_time = int(Time.get_unix_time_from_system())
		queue_redraw()

func set_farm_state(next_plots: Array, next_buildings: Dictionary, next_unlocked: Dictionary, selected: int, selected_building: String, mode: String, area_id: String, next_animals: Dictionary = {}, next_settings: Dictionary = {}) -> void:
	plots = next_plots.duplicate(true)
	buildings = next_buildings.duplicate(true)
	unlocked_areas = next_unlocked.duplicate(true)
	animal_state = next_animals.duplicate(true)
	render_settings = next_settings.duplicate(true)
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
	# Construction cells only appear during an active placement action.
	if placement_mode != "" and bool(render_settings.get("show_build_grid", true)):
		_draw_placement_grid()
	_draw_world_objects()
	_draw_world_ambience()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_locked_zones() -> void:
	# The full world illustration already communicates each parcel boundary.
	# Avoid the oversized black diamond masks that obscured the previous map.
	pass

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
		var pos := _plot_world_position(plot, i)
		draw_items.append({"kind": "plot", "index": i, "position": pos, "sort_y": pos.y})
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("backdrop", false)):
			continue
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

func _plot_world_position(plot: Dictionary, index: int) -> Vector2:
	var slot := int(plot.get("slot", index))
	if slot >= 0 and slot < STATIC_BED_GROUND_POINTS.size():
		return STATIC_BED_GROUND_POINTS[slot]
	if plot.has("cell_x") and plot.has("cell_y"):
		return _grid_to_world(Vector2i(int(plot["cell_x"]), int(plot["cell_y"])))
	return STATIC_BED_GROUND_POINTS[index % STATIC_BED_GROUND_POINTS.size()]

func _sort_draw_items(a: Dictionary, b: Dictionary) -> bool:
	return float(a["sort_y"]) < float(b["sort_y"])

func _draw_plot(index: int, center: Vector2) -> void:
	var plot: Dictionary = plots[index]
	var crop_id := str(plot.get("crop", ""))
	var slot := int(plot.get("slot", index))
	if crop_id == "":
		# The six starting beds are painted into the background illustration.
		if slot < 0 or slot >= STATIC_BED_GROUND_POINTS.size():
			_draw_empty_bed(center)
	else:
		_draw_crop(center, crop_id, plot, index)
	if index == selected_index:
		draw_colored_polygon(_diamond(center + Vector2(0, -70), 236, 126), Color(1.0, 0.83, 0.37, 0.10))
		draw_polyline(_closed_diamond(center + Vector2(0, -70), 240, 130), Color("#ffe6a0"), 4.0, true)

func _draw_empty_bed(center: Vector2) -> void:
	# Larger, grounded raised bed with wooden bevels, dark tilled soil and metal corner caps.
	_draw_ellipse(center + Vector2(0, 19), Vector2(88, 24), Color(0.08, 0.14, 0.09, 0.28))
	var top := _diamond(center + Vector2(0, -8), 180, 92)
	draw_colored_polygon(PackedVector2Array([top[3], top[2], top[2] + Vector2(0, 23), top[3] + Vector2(0, 23)]), Color("#77472a"))
	draw_colored_polygon(PackedVector2Array([top[2], top[1], top[1] + Vector2(0, 23), top[2] + Vector2(0, 23)]), Color("#a36a3b"))
	draw_colored_polygon(top, Color("#765034"))
	draw_colored_polygon(_diamond(center + Vector2(0, -14), 164, 76), Color("#473026"))
	draw_colored_polygon(_diamond(center + Vector2(0, -19), 150, 68), Color("#60402d"))
	for furrow in range(4):
		var y := -42.0 + float(furrow) * 15.0
		draw_line(center + Vector2(-55, y), center + Vector2(55, y), Color("#9b6d45", 0.72), 2.5, true)
		draw_line(center + Vector2(-54, y + 2), center + Vector2(54, y + 2), Color("#352820", 0.48), 1.2, true)
	var frame := _closed_diamond(center + Vector2(0, -14), 180, 92)
	draw_polyline(frame, Color("#deb27a"), 11.0, true)
	draw_polyline(frame, Color("#80502f"), 2.2, true)
	draw_line(center + Vector2(-90, -14), center + Vector2(0, 32), Color("#f1cc91"), 2.0, true)
	draw_line(center + Vector2(0, -60), center + Vector2(90, -14), Color("#f1cc91"), 2.0, true)
	for bolt in [Vector2(-88, -14), Vector2(0, -60), Vector2(88, -14), Vector2(0, 32)]:
		draw_circle(center + bolt, 5.0, Color("#694329"))
		draw_circle(center + bolt + Vector2(-1, -1), 2.5, Color("#f3d39a"))

func _draw_crop(center: Vector2, crop_id: String, plot: Dictionary, index: int) -> void:
	var archetype := int(CROP_ARCHETYPE.get(crop_id, 0))
	var stage := _growth_stage(plot, crop_id)
	var source := Rect2(archetype * 96.0, stage * 96.0, 96.0, 96.0)
	var slot := int(plot.get("slot", index))
	var sprite_size := 220.0 if slot >= 0 and slot < STATIC_BED_GROUND_POINTS.size() else 116.0
	var destination := Rect2(center + Vector2(-sprite_size * 0.5, -sprite_size + 3.0), Vector2(sprite_size, sprite_size))
	draw_texture_rect_region(CROP_ATLAS, destination, source, Color.WHITE, false, true)
	var remaining := maxi(0, int(plot.get("ready_at", 0)) - current_time)
	var factor := sprite_size / 220.0
	if remaining > 0:
		var ratio := _growth_progress(plot, crop_id)
		var bar_rect := Rect2(center + Vector2(-32.0 * factor, -10.0 * factor), Vector2(64.0 * factor, 5.0 * factor))
		draw_rect(bar_rect, Color("#45372b"))
		draw_rect(Rect2(bar_rect.position, Vector2(64.0 * factor * ratio, 5.0 * factor)), Color("#8fc96a"))
	else:
		var glow := 0.45 + sin(animation_time * 3.0 + index) * 0.16
		draw_circle(center + Vector2(76.0 * factor, -112.0 * factor), 13.0 * factor, Color(1.0, 0.83, 0.4, glow))
		draw_circle(center + Vector2(76.0 * factor, -112.0 * factor), 5.0 * factor, Color("#fff0b5"))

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
	var source := Rect2(float(sprite_col % 3) * 256.0, float(floori(float(sprite_col) / 3.0)) * 256.0, 256.0, 256.0)
	var draw_size := Vector2(196, 210)
	var bob := 0.0
	var destination := Rect2(center + Vector2(-draw_size.x * 0.5, -draw_size.y + 38 + bob), draw_size)
	var tint: Color = BUILDING_TINT.get(building_id, Color.WHITE)
	draw_texture_rect_region(OBJECTS_ATLAS, destination, source, tint, false, true)
	if building_id == "Mill":
		_draw_rotor(center + Vector2(0, -118), 86.0, animation_time * 0.72, 8.0, 6.0, Color("#e7d5ac"), Color("#765237"))
	if bool(buildings[building_id].get("running", false)):
		var puff := 0.45 + sin(animation_time * 3.5) * 0.12
		draw_circle(center + Vector2(34, -draw_size.y - 10), 5, Color(0.91, 0.96, 0.88, puff))
	if building_id == selected_building_id:
		draw_polyline(_closed_diamond(center + Vector2(0, 28), 134, 68), Color("#ffe3a0"), 3.0, true)

func _draw_world_ambience() -> void:
	# Interactive landmarks remain visible even when optional ambience is reduced.
	_draw_well(Vector2(280, 705), animation_time)
	_draw_orchard_fruit(Vector2(112, 748), animation_time)
	if bool(render_settings.get("reduce_animations", false)):
		_draw_farm_characters()
		return
	# Rotating sails on the windmill tower and a working waterwheel.
	_draw_rotor(Vector2(823, 266), 104, animation_time * 0.42, 10.0, 8.0, Color("#e8d1a0"), Color("#785538"))
	_draw_waterwheel(Vector2(1465, 522), 76, animation_time * 0.34)
	_draw_fire_glow(Vector2(1240, 390), animation_time)
	_draw_fire_glow(Vector2(1218, 423), animation_time + 0.7)
	_draw_floating_pollen(animation_time)
	for i in range(9):
		var phase := animation_time * 0.7 + float(i) * 0.77
		var water_point := Vector2(1440.0 + sin(phase) * 28.0, 420.0 + float(i) * 38.0)
		draw_arc(water_point, 7.0 + sin(phase * 1.5) * 2.0, 0.1, 2.8, 16, Color(0.82, 1.0, 0.95, 0.34), 2.0)
	for light in [Vector2(1210, 400), Vector2(500, 365), Vector2(325, 290)]:
		var flicker := 0.11 + (sin(animation_time * 5.1 + light.x) + 1.0) * 0.055
		draw_circle(light, 32.0, Color(1.0, 0.63, 0.25, flicker))
	for puff_index in range(4):
		var phase := fposmod(animation_time * 0.27 + float(puff_index) * 0.25, 1.0)
		var smoke := Vector2(1262 + sin(animation_time + puff_index) * 5.0, 205 - phase * 68.0)
		draw_circle(smoke, 5.0 + phase * 7.0, Color(0.95, 0.94, 0.85, 0.18 * (1.0 - phase)))
	_draw_farm_characters()

func _draw_well(center: Vector2, time: float) -> void:
	# A stone-lined well with a timber canopy, rope, crank and animated water.
	_draw_ellipse(center + Vector2(0, 18), Vector2(76, 20), Color(0.08, 0.14, 0.10, 0.28))
	draw_colored_polygon(_diamond(center + Vector2(0, 2), 118, 58), Color("#76654f"))
	draw_colored_polygon(_diamond(center + Vector2(0, -8), 104, 48), Color("#a89b7f"))
	draw_colored_polygon(_diamond(center + Vector2(0, -16), 88, 39), Color("#4c4034"))
	draw_colored_polygon(_diamond(center + Vector2(0, -19), 74, 32), Color("#245a58"))
	var ripple := fposmod(time * 0.42, 1.0)
	draw_arc(center + Vector2(0, -19), 9.0 + ripple * 11.0, 0.0, TAU, 28, Color(0.55, 0.91, 0.84, 0.45 * (1.0 - ripple)), 2.0, true)
	for stone_index in range(12):
		var angle := float(stone_index) * TAU / 12.0
		var p := center + Vector2(cos(angle) * 43.0, sin(angle) * 19.0 - 19.0)
		var shade := Color("#b7a58a") if stone_index % 2 == 0 else Color("#887b67")
		draw_colored_polygon(_diamond(p, 22, 14), shade)
		draw_polyline(_closed_diamond(p, 22, 14), Color("#594c3e"), 1.5, true)
	draw_line(center + Vector2(-42, -22), center + Vector2(-42, -106), Color("#68472f"), 9.0, true)
	draw_line(center + Vector2(42, -22), center + Vector2(42, -106), Color("#68472f"), 9.0, true)
	draw_line(center + Vector2(-48, -104), center + Vector2(48, -104), Color("#d0a36b"), 8.0, true)
	draw_line(center + Vector2(-42, -111), center + Vector2(0, -137), Color("#765036"), 7.0, true)
	draw_line(center + Vector2(42, -111), center + Vector2(0, -137), Color("#765036"), 7.0, true)
	draw_colored_polygon(PackedVector2Array([center + Vector2(-55, -135), center + Vector2(0, -169), center + Vector2(55, -135), center + Vector2(0, -119)]), Color("#985d3b"))
	draw_polyline(_closed_diamond(center + Vector2(0, -136), 110, 31), Color("#e0b476"), 5.0, true)
	draw_line(center + Vector2(0, -137), center + Vector2(0, -31), Color("#49392c"), 2.5, true)
	var bucket_y := -43.0 + sin(time * 1.1) * 1.5
	draw_colored_polygon(PackedVector2Array([center + Vector2(-12, bucket_y), center + Vector2(12, bucket_y), center + Vector2(9, bucket_y + 20), center + Vector2(-9, bucket_y + 20)]), Color("#9b663c"))
	draw_polyline(PackedVector2Array([center + Vector2(-12, bucket_y), center + Vector2(-9, bucket_y + 20), center + Vector2(9, bucket_y + 20), center + Vector2(12, bucket_y)]), Color("#e0b77c"), 2.0, true)
	draw_line(center + Vector2(-13, bucket_y), center + Vector2(13, bucket_y), Color("#e8c58a"), 3.0, true)
	var crank_angle := time * 0.4
	var crank_end := center + Vector2(cos(crank_angle) * 28.0, -111.0 + sin(crank_angle) * 6.0)
	draw_line(center + Vector2(0, -111), crank_end, Color("#d8b47a"), 5.0, true)
	draw_circle(crank_end, 5.0, Color("#68452e"))

func _draw_orchard_fruit(center: Vector2, time: float) -> void:
	# Fruit is drawn over the orchard tree already painted into the world texture.
	for fruit in [Vector2(-29, -55), Vector2(5, -76), Vector2(31, -50), Vector2(-3, -34), Vector2(19, -91)]:
		var bob := sin(time * 1.3 + fruit.x * 0.1) * 1.2
		draw_circle(center + fruit + Vector2(0, bob), 7.0, Color("#b72f32"))
		draw_circle(center + fruit + Vector2(-2, -2 + bob), 2.0, Color("#f5a45f"))
		draw_line(center + fruit + Vector2(0, -7 + bob), center + fruit + Vector2(2, -12 + bob), Color("#4e7a3e"), 2.0, true)

func _draw_fire_glow(center: Vector2, time: float) -> void:
	var pulse := 0.08 + (sin(time * 4.2) + 1.0) * 0.045
	draw_circle(center, 38.0 + sin(time * 3.0) * 3.0, Color(1.0, 0.56, 0.18, pulse))
	draw_circle(center, 18.0, Color(1.0, 0.77, 0.34, pulse * 0.75))

func _draw_floating_pollen(time: float) -> void:
	for i in range(18):
		var phase := fposmod(time * 0.12 + float(i) * 0.071, 1.0)
		var x := 250.0 + float((i * 137) % 1050) + sin(time * 0.55 + float(i)) * 12.0
		var y := 185.0 + float((i * 83) % 560) - phase * 22.0
		var alpha := 0.18 + 0.18 * (0.5 + 0.5 * sin(time * 1.7 + float(i)))
		draw_circle(Vector2(x, y), 1.5 + float(i % 3) * 0.4, Color(1.0, 0.89, 0.59, alpha))

func _draw_rotor(hub: Vector2, radius: float, rotation: float, blade_width: float, hub_radius: float, blade_color: Color, outline_color: Color) -> void:
	for blade_index in range(4):
		var angle := rotation + float(blade_index) * TAU / 4.0
		var direction := Vector2(cos(angle), sin(angle))
		var side := Vector2(-direction.y, direction.x)
		var root := hub + direction * hub_radius
		var tip := hub + direction * radius
		var blade := PackedVector2Array([
			root - side * blade_width * 0.6,
			hub + direction * (radius * 0.42) - side * blade_width,
			tip - side * blade_width * 1.25,
			tip + side * blade_width * 1.25,
			hub + direction * (radius * 0.42) + side * blade_width,
			root + side * blade_width * 0.6
		])
		draw_colored_polygon(blade, blade_color)
		var outline := blade.duplicate()
		outline.append(outline[0])
		draw_polyline(outline, outline_color, 3.0, true)
		draw_line(root, tip, outline_color, 4.0, true)
	draw_circle(hub, hub_radius + 3.0, outline_color)
	draw_circle(hub, hub_radius * 0.58, Color("#e4c18a"))

func _draw_waterwheel(hub: Vector2, radius: float, rotation: float) -> void:
	draw_circle(hub + Vector2(0, 9), radius + 13.0, Color(0.18, 0.25, 0.20, 0.22))
	draw_circle(hub, radius, Color("#65432e"))
	draw_arc(hub, radius, 0.0, TAU, 64, Color("#d2a36c"), 8.0, true)
	for i in range(12):
		var angle := rotation + float(i) * TAU / 12.0
		var direction := Vector2(cos(angle), sin(angle))
		var tangent := Vector2(-direction.y, direction.x)
		var inner := hub + direction * 9.0
		var outer := hub + direction * (radius - 7.0)
		var blade := PackedVector2Array([inner - tangent * 8.0, outer - tangent * 12.0, outer + tangent * 12.0, inner + tangent * 8.0])
		draw_colored_polygon(blade, Color("#a87748"))
		var edge := blade.duplicate()
		edge.append(edge[0])
		draw_polyline(edge, Color("#5b3b29"), 3.0, true)
	draw_circle(hub, 16, Color("#dfbb7a"))
	draw_circle(hub, 7, Color("#62432e"))

func _draw_farm_characters() -> void:
	# Farmer: layered clothes, leather satchel, beard, cap, cuffs and stitch details.
	var farmer := Vector2(950, 655) + Vector2(0, sin(animation_time * 1.8) * 1.5)
	_draw_ellipse(farmer + Vector2(0, 17), Vector2(25, 9), Color(0.07, 0.12, 0.08, 0.30))
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(-15,3),farmer + Vector2(-4,4),farmer + Vector2(-8,27),farmer + Vector2(-23,30),farmer + Vector2(-27,25)]),Color("#47352b"))
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(4,4),farmer + Vector2(15,2),farmer + Vector2(24,25),farmer + Vector2(20,30),farmer + Vector2(7,27)]),Color("#49372c"))
	draw_line(farmer + Vector2(-22,25),farmer + Vector2(-8,26),Color("#b68a58"),3.0,true)
	draw_line(farmer + Vector2(10,26),farmer + Vector2(23,24),Color("#b68a58"),3.0,true)
	var coat := PackedVector2Array([farmer + Vector2(-18,-28),farmer + Vector2(17,-29),farmer + Vector2(24,2),farmer + Vector2(10,11),farmer + Vector2(0,3),farmer + Vector2(-10,11),farmer + Vector2(-23,1)])
	draw_colored_polygon(coat,Color("#72513a"))
	var coat_edge := coat.duplicate()
	coat_edge.append(coat_edge[0])
	draw_polyline(coat_edge,Color("#3e3028"),2.6,true)
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(-7,-27),farmer + Vector2(7,-27),farmer + Vector2(12,1),farmer + Vector2(0,8),farmer + Vector2(-12,1)]),Color("#9b6e45"))
	draw_line(farmer + Vector2(0,-26),farmer + Vector2(0,5),Color("#dfb87a"),2.0,true)
	for button_y in [-16.0,-7.0]:
		draw_circle(farmer + Vector2(2,button_y),1.8,Color("#ebd09a"))
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(-10,-28),farmer + Vector2(0,-18),farmer + Vector2(9,-28),farmer + Vector2(0,-9)]),Color("#e6d0a5"))
	draw_line(farmer + Vector2(-18,2),farmer + Vector2(18,2),Color("#473228"),5.0,true)
	draw_rect(Rect2(farmer + Vector2(-3,-1),Vector2(8,6)),Color("#d4a762"))
	draw_rect(Rect2(farmer + Vector2(-1,0),Vector2(4,4)),Color("#5b402c"))
	draw_line(farmer + Vector2(-16,-20),farmer + Vector2(-30,1),Color("#7c5539"),8.0,true)
	draw_line(farmer + Vector2(16,-20),farmer + Vector2(30,0),Color("#7c5539"),8.0,true)
	draw_line(farmer + Vector2(-25,-7),farmer + Vector2(-31,1),Color("#e1c18d"),5.0,true)
	draw_line(farmer + Vector2(26,-8),farmer + Vector2(31,0),Color("#e1c18d"),5.0,true)
	draw_circle(farmer + Vector2(-31,3),4.5,Color("#d2a073"))
	draw_circle(farmer + Vector2(31,2),4.5,Color("#d2a073"))
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(13,-24),farmer + Vector2(27,-20),farmer + Vector2(31,0),farmer + Vector2(18,8),farmer + Vector2(12,-2)]),Color("#69442e"))
	draw_polyline(PackedVector2Array([farmer + Vector2(-12,-22),farmer + Vector2(-3,-8),farmer + Vector2(10,0)]),Color("#c2935c"),4.0,true)
	draw_rect(Rect2(farmer + Vector2(16,-16),Vector2(12,18)),Color("#8a5b39"))
	draw_line(farmer + Vector2(18,-12),farmer + Vector2(26,-12),Color("#dfb77d"),2.0,true)
	draw_rect(Rect2(farmer + Vector2(-5,-42),Vector2(10,14)),Color("#bd885b"))
	_draw_ellipse(farmer + Vector2(0,-48),Vector2(14,17),Color("#d5a276"))
	_draw_ellipse(farmer + Vector2(-10,-50),Vector2(5,11),Color("#765039"))
	_draw_ellipse(farmer + Vector2(10,-50),Vector2(5,11),Color("#765039"))
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(-10,-44),farmer + Vector2(-5,-37),farmer + Vector2(3,-35),farmer + Vector2(11,-42),farmer + Vector2(8,-31),farmer + Vector2(1,-27),farmer + Vector2(-9,-32)]),Color("#6b4330"))
	draw_line(farmer + Vector2(-7,-52),farmer + Vector2(-3,-51),Color("#493127"),2.2,true)
	draw_line(farmer + Vector2(4,-51),farmer + Vector2(8,-52),Color("#493127"),2.2,true)
	draw_line(farmer + Vector2(0,-49),farmer + Vector2(2,-43),Color("#9b6446"),1.8,true)
	draw_line(farmer + Vector2(-2,-39),farmer + Vector2(5,-38),Color("#503326"),1.6,true)
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(-18,-56),farmer + Vector2(-12,-70),farmer + Vector2(1,-75),farmer + Vector2(14,-67),farmer + Vector2(18,-54)]),Color("#4b5150"))
	draw_colored_polygon(PackedVector2Array([farmer + Vector2(-21,-55),farmer + Vector2(-6,-61),farmer + Vector2(15,-57),farmer + Vector2(21,-50),farmer + Vector2(2,-48)]),Color("#343b3b"))
	draw_line(farmer + Vector2(-10,-65),farmer + Vector2(10,-65),Color("#b28a5c"),2.0,true)
	draw_circle(farmer + Vector2(0,-68),2.0,Color("#dbb97f"))

	# Terrier: separate coat patches, muzzle, ears, paws, collar and animated tail.
	var dog := Vector2(1032,681) + Vector2(sin(animation_time*1.1)*4.0,sin(animation_time*2.4)*1.2)
	_draw_ellipse(dog + Vector2(0,12),Vector2(31,9),Color(0.08,0.14,0.09,0.28))
	_draw_ellipse(dog + Vector2(-1,-5),Vector2(29,17),Color("#e6d5b8"))
	_draw_ellipse(dog + Vector2(-9,-8),Vector2(15,12),Color("#b88957"))
	_draw_ellipse(dog + Vector2(19,-17),Vector2(15,14),Color("#eadcc2"))
	_draw_ellipse(dog + Vector2(17,-29),Vector2(11,15),Color("#ba8858"))
	_draw_ellipse(dog + Vector2(28,-18),Vector2(9,7),Color("#f3e7d0"))
	_draw_ellipse(dog + Vector2(32,-17),Vector2(4,3),Color("#352a23"))
	draw_circle(dog + Vector2(27,-27),2.0,Color("#2d241f"))
	draw_circle(dog + Vector2(29,-28),0.8,Color("#fff4d7"))
	draw_line(dog + Vector2(20,-12),dog + Vector2(27,-9),Color("#815b40"),1.7,true)
	draw_colored_polygon(PackedVector2Array([dog + Vector2(10,-30),dog + Vector2(8,-47),dog + Vector2(20,-39),dog + Vector2(20,-27)]),Color("#785039"))
	draw_line(dog + Vector2(10,-5),dog + Vector2(24,-7),Color("#9b443a"),4.0,true)
	draw_circle(dog + Vector2(18,-5),2.4,Color("#edcc84"))
	draw_line(dog + Vector2(-23,-7),dog + Vector2(-37,-20+sin(animation_time*5.0)*6.0),Color("#e9ddc5"),6.0,true)
	for leg in [-20.0,-4.0,14.0,27.0]:
		draw_line(dog + Vector2(leg,4),dog + Vector2(leg-2,17),Color("#b68a5c"),4.5,true)
		draw_line(dog + Vector2(leg-4,18),dog + Vector2(leg+3,18),Color("#584333"),2.5,true)

	_draw_cow(Vector2(1200,778),animation_time)
	_draw_chicken(Vector2(425,704),animation_time)
	_draw_chicken(Vector2(485,692),animation_time+1.7)

func _draw_cow(center: Vector2, time: float) -> void:
	var nod := sin(time*1.5)*2.0
	_draw_ellipse(center + Vector2(0,15),Vector2(63,15),Color(0.07,0.13,0.08,0.28))
	_draw_ellipse(center + Vector2(0,-5),Vector2(53,30),Color("#e8e0ce"))
	_draw_ellipse(center + Vector2(-20,-14),Vector2(19,19),Color("#71513c"))
	_draw_ellipse(center + Vector2(19,4),Vector2(16,19),Color("#88664a"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(-35,-28),center+Vector2(-8,-34),center+Vector2(4,-17),center+Vector2(-20,-1),center+Vector2(-42,-7)]),Color("#f1e7d4"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(5,-27),center+Vector2(30,-30),center+Vector2(36,-9),center+Vector2(18,5),center+Vector2(1,-5)]),Color("#73513a"))
	_draw_ellipse(center + Vector2(42,-18+nod),Vector2(21,19),Color("#e9dfcc"))
	_draw_ellipse(center + Vector2(57,-9+nod),Vector2(15,11),Color("#d9b5a1"))
	_draw_ellipse(center + Vector2(66,-12+nod),Vector2(4,3),Color("#44332a"))
	draw_circle(center + Vector2(62,-17+nod),2.2,Color("#3d3028"))
	draw_circle(center + Vector2(62,-18+nod),0.8,Color("#fff2dc"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(43,-30+nod),center+Vector2(34,-43+nod),center+Vector2(53,-39+nod),center+Vector2(55,-29+nod)]),Color("#e2d5c0"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(63,-29+nod),center+Vector2(73,-42+nod),center+Vector2(80,-28+nod)]),Color("#d7c8ae"))
	draw_line(center+Vector2(43,-34+nod),center+Vector2(39,-46+nod),Color("#b79e78"),4.0,true)
	draw_line(center+Vector2(68,-33+nod),center+Vector2(77,-44+nod),Color("#b79e78"),4.0,true)
	for leg in [[Vector2(-34,8),Vector2(-36,43)],[Vector2(-8,12),Vector2(-9,44)],[Vector2(24,9),Vector2(25,43)],[Vector2(43,-1),Vector2(47,36)]]:
		draw_line(center+leg[0],center+leg[1],Color("#e4d9c7"),8.0,true)
		draw_line(center+leg[1]+Vector2(-4,0),center+leg[1]+Vector2(4,0),Color("#514034"),5.0,true)
	_draw_ellipse(center + Vector2(4,22),Vector2(14,8),Color("#d5aa9a"))
	draw_line(center+Vector2(-47,-17),center+Vector2(-61,-34+sin(time*3.0)*6.0),Color("#6a4b35"),4.5,true)
	draw_circle(center+Vector2(-62,-35+sin(time*3.0)*6.0),3.0,Color("#d8c6aa"))

func _draw_chicken(center: Vector2, time: float) -> void:
	var peck := maxf(0.0,sin(time*3.5))*5.0
	_draw_ellipse(center + Vector2(0,10),Vector2(20,6),Color(0.08,0.14,0.09,0.25))
	_draw_ellipse(center + Vector2(0,-2),Vector2(17,13),Color("#f0e6d1"))
	_draw_ellipse(center + Vector2(-4,0),Vector2(9,8),Color("#e0c89f"))
	_draw_ellipse(center + Vector2(1,-4),Vector2(10,8),Color("#fff5e2"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(-12,-6),center+Vector2(-24,-18),center+Vector2(-21,1),center+Vector2(-10,7)]),Color("#d7bd91"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(-9,-6),center+Vector2(-16,-21),center+Vector2(-4,-15)]),Color("#c9a879"))
	_draw_ellipse(center + Vector2(11,-14+peck),Vector2(9,9),Color("#f2e6d1"))
	_draw_ellipse(center + Vector2(9,-24+peck),Vector2(3.5,6),Color("#c84e3b"))
	draw_circle(center + Vector2(14,-17+peck),1.8,Color("#322922"))
	draw_circle(center + Vector2(14.5,-17.6+peck),0.7,Color("#fff2da"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(18,-13+peck),center+Vector2(29,-10+peck),center+Vector2(18,-7+peck)]),Color("#e2a04c"))
	_draw_ellipse(center + Vector2(14,-4+peck),Vector2(3.5,5),Color("#c9513c"))
	for foot_x in [-7.0,5.0]:
		draw_line(center+Vector2(foot_x,8),center+Vector2(foot_x-1,17),Color("#c28742"),2.7,true)
		draw_line(center+Vector2(foot_x-1,17),center+Vector2(foot_x-7,19),Color("#c28742"),2.2,true)
		draw_line(center+Vector2(foot_x-1,17),center+Vector2(foot_x+5,19),Color("#c28742"),2.2,true)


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

func _scenery_blockers() -> Array[Rect2]:
	return [
		Rect2(70, 135, 560, 430), Rect2(0, 340, 255, 290),
		Rect2(650, 175, 335, 380), Rect2(980, 165, 355, 405),
		Rect2(1345, 300, 245, 330), Rect2(1350, 130, 250, 750),
		Rect2(675, 350, 250, 180), Rect2(480, 450, 250, 180),
		Rect2(870, 450, 250, 180), Rect2(290, 560, 250, 180),
		Rect2(675, 590, 250, 180), Rect2(1060, 585, 250, 180)
	]

func _cell_is_free(cell: Vector2i) -> bool:
	var area_id := _area_for_cell(cell)
	if area_id == "" or not bool(unlocked_areas.get(area_id, false)):
		return false
	var point := _grid_to_world(cell)
	for blocker in _scenery_blockers():
		if blocker.has_point(point):
			return false
	for plot in plots:
		if int(plot.get("cell_x", -99)) < 0 or int(plot.get("cell_y", -99)) < 0:
			continue
		var dx: int = abs(int(plot.get("cell_x", -99)) - cell.x)
		var dy: int = abs(int(plot.get("cell_y", -99)) - cell.y)
		if dx <= 1 and dy <= 1:
			return false
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("backdrop", false)) or int(building.get("cell_x", -99)) < 0 or int(building.get("cell_y", -99)) < 0:
			continue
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
	# Garden beds have priority over nearby building hitboxes.
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		var center := _plot_world_position(plot, i)
		if Rect2(center + Vector2(-122, -150), Vector2(244, 155)).has_point(world_point):
			plot_pressed.emit(i)
			return
	# The waterwheel sits in front of the right-hand workshop. Its smaller
	# dedicated hit target must win over the workshop's larger silhouette.
	if Rect2(1408, 466, 116, 116).has_point(world_point):
		entity_pressed.emit("Waterwheel")
		return
	for building_id in STATIC_BUILDING_HOTSPOTS.keys():
		var bounds: Rect2 = STATIC_BUILDING_HOTSPOTS[building_id]
		if bounds.has_point(world_point):
			building_pressed.emit(str(building_id))
			return
	for entity_id in STATIC_ENTITY_HOTSPOTS.keys():
		var bounds: Rect2 = STATIC_ENTITY_HOTSPOTS[entity_id]
		if bounds.has_point(world_point):
			entity_pressed.emit(str(entity_id))
			return
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("backdrop", false)):
			continue
		var cell := Vector2i(int(building.get("cell_x", -99)), int(building.get("cell_y", -99)))
		var center := _grid_to_world(cell)
		if Rect2(center + Vector2(-112, -180), Vector2(224, 220)).has_point(world_point):
			building_pressed.emit(str(building_id))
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
