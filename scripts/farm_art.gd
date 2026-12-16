extends Control

signal plot_pressed(index: int)

const WORLD_TEXTURE: Texture2D = preload("res://assets/farm_world.svg")
const CROP_ATLAS: Texture2D = preload("res://assets/crops_growth.svg")
const WORLD_SIZE := Vector2(1600.0, 900.0)
const MIN_ZOOM := 0.55
const MAX_ZOOM := 1.42
const INITIAL_ZOOM := 0.70
const ANIMATION_FRAME_INTERVAL := 1.0 / 30.0

const AREA_BEDS := {
	"Home": [
		Vector2(800, 442), Vector2(605, 520), Vector2(995, 520),
		Vector2(415, 625), Vector2(800, 655), Vector2(1180, 650)
	],
	"Meadow": [
		Vector2(155, 705), Vector2(350, 745), Vector2(550, 785),
		Vector2(755, 800), Vector2(955, 780), Vector2(1160, 745)
	],
	"Orchard": [
		Vector2(90, 150), Vector2(275, 195), Vector2(455, 225),
		Vector2(115, 340), Vector2(300, 385), Vector2(485, 420)
	],
	"Riverside": [
		Vector2(1335, 245), Vector2(1430, 355), Vector2(1515, 465),
		Vector2(1320, 575), Vector2(1460, 665), Vector2(1560, 555)
	],
	"Highlands": [
		Vector2(1045, 65), Vector2(1220, 95), Vector2(1400, 130),
		Vector2(955, 165), Vector2(1130, 195), Vector2(1300, 225)
	]
}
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
const CROP_TINTS := {
	"Turnip": Color("#fff5e3"), "Carrot": Color("#ffc078"), "Potato": Color("#d5b486"),
	"Wheat": Color("#fff1b2"), "Tomato": Color("#ffc3ad"), "Corn": Color("#ffe28a"),
	"Pumpkin": Color("#ffd08b"), "Strawberry": Color("#ffc2d6"), "Sunflower": Color("#fff0a0"),
	"Grape": Color("#ddc2ff"), "Moonberry": Color("#d7c7ff"), "Crystalroot": Color("#baf9f0")
}

var plots: Array = []
var selected_index := -1
var built_buildings: Array[String] = []
var plot_positions: Array[Vector2] = []
var plot_areas: Array[String] = []
var zoom := INITIAL_ZOOM
var camera_offset := Vector2.ZERO
var animation_time := 0.0
var frame_elapsed := 0.0
var current_time := 0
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
	frame_elapsed += delta
	if frame_elapsed >= ANIMATION_FRAME_INTERVAL:
		frame_elapsed = fposmod(frame_elapsed, ANIMATION_FRAME_INTERVAL)
		current_time = int(Time.get_unix_time_from_system())
		queue_redraw()

func set_farm_state(next_plots: Array, selected: int, buildings: Array) -> void:
	var changed := next_plots != plots or selected != selected_index or buildings != built_buildings
	if not changed:
		return
	plots = next_plots.duplicate(true)
	selected_index = selected
	built_buildings.clear()
	for building_id in buildings:
		built_buildings.append(str(building_id))
	_rebuild_plot_positions()
	queue_redraw()

func set_clock_now(timestamp: int) -> void:
	current_time = timestamp
	queue_redraw()

func _rebuild_plot_positions() -> void:
	plot_positions.clear()
	plot_areas.clear()
	var area_counts: Dictionary = {}
	for plot in plots:
		var area_id := str(plot.get("area", "Home"))
		var count := int(area_counts.get(area_id, 0))
		area_counts[area_id] = count + 1
		var positions: Array = AREA_BEDS.get(area_id, AREA_BEDS["Home"])
		var position: Vector2 = positions[mini(count, positions.size() - 1)]
		plot_positions.append(position)
		plot_areas.append(area_id)

func center_camera() -> void:
	zoom = INITIAL_ZOOM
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
	draw_rect(Rect2(Vector2.ZERO, size), Color("#274238"))
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
	draw_texture_rect(WORLD_TEXTURE, Rect2(Vector2.ZERO, WORLD_SIZE), false)
	_draw_crop_layers()
	_draw_windmill_animation()
	_draw_world_ambience()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_crop_layers() -> void:
	for i in range(plots.size()):
		if i >= plot_positions.size():
			continue
		var plot: Dictionary = plots[i]
		var crop_id := str(plot.get("crop", ""))
		var position: Vector2 = plot_positions[i]
		if crop_id == "":
			if str(plot.get("area", "Home")) != "Home" or _home_index(i) >= 6:
				_draw_constructed_bed(position)
		else:
			_draw_crop_sprite(position, plot, crop_id, i)
		if i == selected_index:
			var highlight := _diamond(position + Vector2(0, 6), 250.0, 126.0)
			highlight.append(highlight[0])
			draw_colored_polygon(_diamond(position + Vector2(0, 6), 246.0, 122.0), Color(1.0, 0.84, 0.36, 0.12))
			draw_polyline(highlight, Color("#ffe9a0"), 5.0, true)

func _home_index(plot_index: int) -> int:
	var count := 0
	for i in range(mini(plot_index, plots.size())):
		if str(plots[i].get("area", "Home")) == "Home":
			count += 1
	return count

func _draw_crop_sprite(position: Vector2, plot: Dictionary, crop_id: String, index: int) -> void:
	var archetype := int(CROP_ARCHETYPE.get(crop_id, 0))
	var stage := _growth_stage(plot, crop_id)
	var source := Rect2(archetype * 96.0, stage * 96.0, 96.0, 96.0)
	var bob := sin(animation_time * 2.4 + float(index) * 0.9) * 2.0
	var destination := Rect2(position + Vector2(-114, -182 + bob), Vector2(228, 228))
	draw_texture_rect_region(CROP_ATLAS, destination, source, CROP_TINTS.get(crop_id, Color.WHITE), false, true)

	var remaining := maxi(0, int(plot.get("ready_at", 0)) - current_time)
	if remaining > 0:
		var ratio := _growth_progress(plot, crop_id)
		var bar_rect := Rect2(position + Vector2(-32, 48), Vector2(64, 6))
		draw_rect(bar_rect, Color("#443628"))
		draw_rect(Rect2(bar_rect.position, Vector2(64.0 * ratio, 6)), Color("#9bd46a"))
	else:
		var pulse := 0.5 + sin(animation_time * 3.5 + float(index)) * 0.15
		draw_circle(position + Vector2(79, -62), 13, Color(1.0, 0.85, 0.37, pulse))
		draw_circle(position + Vector2(79, -62), 7, Color("#fff0ad"))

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

func _draw_constructed_bed(position: Vector2) -> void:
	draw_colored_polygon(_diamond(position + Vector2(0, 10), 220, 112), Color("#66442f"))
	draw_colored_polygon(PackedVector2Array([
		position + Vector2(-110, 4), position + Vector2(0, 63),
		position + Vector2(0, 76), position + Vector2(-110, 17)
	]), Color("#80502e"))
	draw_colored_polygon(PackedVector2Array([
		position + Vector2(0, 63), position + Vector2(110, 4),
		position + Vector2(110, 17), position + Vector2(0, 76)
	]), Color("#a36a3e"))
	draw_colored_polygon(_diamond(position, 208, 100), Color("#68462e"))
	for line in range(3):
		draw_line(position + Vector2(-76, -20 + line * 18), position + Vector2(76, -20 + line * 18), Color("#976b44"), 2.0)
	var outline := PackedVector2Array([
		position + Vector2(-110, 0), position + Vector2(0, -58),
		position + Vector2(110, 0), position + Vector2(0, 60),
		position + Vector2(-110, 0)
	])
	draw_polyline(outline, Color("#d5a064"), 10.0, true)
	draw_circle(position + Vector2(0, -57), 4, Color("#f3d18a"))
	draw_circle(position + Vector2(-107, 1), 4, Color("#f3d18a"))
	draw_circle(position + Vector2(107, 1), 4, Color("#f3d18a"))

func _diamond(center: Vector2, width: float, height: float) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -height * 0.5),
		center + Vector2(width * 0.5, 0),
		center + Vector2(0, height * 0.5),
		center + Vector2(-width * 0.5, 0)
	])

func _draw_windmill_animation() -> void:
	var hub := Vector2(823, 210)
	for i in range(4):
		var angle := animation_time * 0.68 + float(i) * PI * 0.5
		var direction := Vector2(cos(angle), sin(angle))
		var tip := hub + direction * 132.0
		var side := Vector2(-direction.y, direction.x)
		var blade := PackedVector2Array([
			hub + direction * 10.0 - side * 9.0,
			hub + direction * 33.0 - side * 15.0,
			tip - side * 17.0,
			tip + side * 17.0,
			hub + direction * 33.0 + side * 15.0,
			hub + direction * 10.0 + side * 9.0
		])
		draw_colored_polygon(blade, Color("#f1dfad"))
		draw_polyline(PackedVector2Array([hub, tip]), Color("#8e6038"), 5.0, true)
		draw_line(hub + direction * 45.0 - side * 8.0, tip - side * 16.0, Color("#fff2d1", 0.8), 2.0)
	draw_circle(hub, 15, Color("#a77743"))
	draw_circle(hub, 7, Color("#f0cb7e"))
	draw_circle(hub, 3, Color("#68482f"))

func _draw_world_ambience() -> void:
	# A few low-cost steam puffs and water glints; the illustrated world itself
	# is a single cached texture and is never rebuilt as a tile-by-tile scene.
	for chimney in [Vector2(365, 120), Vector2(1250, 215), Vector2(1510, 255)]:
		for i in range(3):
			var phase := fposmod(animation_time * 0.34 + float(i) * 0.34, 1.0)
			var puff_pos: Vector2 = chimney + Vector2(sin(animation_time * 1.7 + i) * 6.0, -phase * 48.0)
			draw_circle(puff_pos, 5.0 + phase * 7.0, Color(0.95, 0.96, 0.9, 0.16 * (1.0 - phase)))
	for i in range(5):
		var ripple := Vector2(1450 + sin(animation_time * 0.8 + i) * 38.0, 665 + i * 24.0)
		draw_arc(ripple, 7.0 + sin(animation_time + i) * 2.0, 0.2, 2.9, 12, Color(0.78, 1.0, 0.94, 0.45), 2.0)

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
	var best_index := -1
	var best_distance := INF
	for i in range(plot_positions.size()):
		var center: Vector2 = plot_positions[i]
		var dx := absf(world_point.x - center.x)
		var dy := absf(world_point.y - center.y)
		if dx <= 128.0 and dy <= 76.0:
			var distance := dx + dy * 1.35
			if distance < best_distance:
				best_distance = distance
				best_index = i
	if best_index >= 0:
		plot_pressed.emit(best_index)
