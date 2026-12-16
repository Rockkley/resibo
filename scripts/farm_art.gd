extends Control

signal plot_pressed(index: int)

const BASE_SIZE := Vector2(760, 500)
const CROP_COLORS := {
	"Turnip": "#dfd0b0", "Carrot": "#e88d40", "Potato": "#c49a62",
	"Wheat": "#e3c15f", "Tomato": "#d85848", "Corn": "#efc64f",
	"Pumpkin": "#d87938", "Strawberry": "#c94955", "Sunflower": "#e9c84e",
	"Grape": "#8060a8", "Moonberry": "#8a72d0", "Crystalroot": "#5eb9bd"
}

var plots: Array = []
var selected_index := -1
var built_buildings: Array[String] = []

func set_farm_state(next_plots: Array, selected: int, buildings: Array) -> void:
	plots = next_plots.duplicate(true)
	selected_index = selected
	built_buildings = buildings.duplicate()
	queue_redraw()

func _draw() -> void:
	var sx := size.x / BASE_SIZE.x
	var sy := size.y / BASE_SIZE.y
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(sx, sy))

	# A warm, flat hand-painted farm map.
	draw_rect(Rect2(Vector2.ZERO, BASE_SIZE), Color("#8eb36c"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(760, 0), Vector2(760, 82), Vector2(0, 112)]), Color("#9fc17b"))
	draw_rect(Rect2(0, 83, 760, 22), Color("#b69a6b"))
	for i in range(18):
		var px := float((i * 43 + 17) % 748)
		var py := float((i * 67 + 23) % 485)
		draw_circle(Vector2(px, py), 2.0, Color("#739c58"))

	# Fence and entrance.
	for x in range(12, 752, 28):
		draw_rect(Rect2(x, 8, 5, 22), Color("#79553b"))
		draw_rect(Rect2(x, 9, 5, 3), Color("#c89d67"))
	draw_rect(Rect2(8, 8, 744, 4), Color("#9a7049"))
	draw_rect(Rect2(8, 31, 744, 4), Color("#9a7049"))

	# Cottage and small barn in the upper strip.
	draw_rect(Rect2(28, 39, 88, 43), Color("#c8a06a"))
	draw_colored_polygon(PackedVector2Array([Vector2(20, 43), Vector2(72, 12), Vector2(125, 43)]), Color("#884e43"))
	draw_rect(Rect2(62, 56, 20, 26), Color("#684635"))
	draw_rect(Rect2(37, 51, 15, 13), Color("#9bc4c0"))
	draw_rect(Rect2(145, 48, 64, 34), Color("#9b6a45"))
	draw_colored_polygon(PackedVector2Array([Vector2(139, 49), Vector2(177, 27), Vector2(215, 49)]), Color("#67483d"))
	draw_rect(Rect2(169, 62, 16, 20), Color("#49372e"))

	# Path winding between the buildings and the field.
	for i in range(9):
		var x := 228.0 + i * 42.0
		draw_rect(Rect2(x, 58 + (i % 2) * 5, 29, 13), Color("#c2ad83"))
		draw_rect(Rect2(x + 3, 61 + (i % 2) * 5, 8, 3), Color("#d8c69f"))

	# Built workshops are simple, distinct 2D silhouettes.
	var bx := 260.0
	for building_name in built_buildings:
		draw_rect(Rect2(bx, 28, 47, 48), Color("#a87c50"))
		draw_colored_polygon(PackedVector2Array([Vector2(bx - 5, 31), Vector2(bx + 23, 10), Vector2(bx + 52, 31)]), Color("#78483b"))
		draw_rect(Rect2(bx + 18, 49, 13, 27), Color("#594231"))
		draw_circle(Vector2(bx + 39, 43), 5, Color("#e7c36a"))
		bx += 68.0
		if bx > 680.0:
			break

	# Plot grid: six columns, enough room for a growing farm.
	for i in range(plots.size()):
		var col := i % 6
		var row := int(i / 6)
		var p := Vector2(17 + col * 122, 122 + row * 75)
		var plot: Dictionary = plots[i]
		draw_rect(Rect2(p - Vector2(3, 3), Vector2(111, 65)), Color("#5d7f49"), true)
		draw_rect(Rect2(p, Vector2(105, 59)), Color("#d0ae78"), true)
		draw_rect(Rect2(p + Vector2(4, 4), Vector2(97, 51)), Color("#76543b"), true)
		draw_rect(Rect2(p + Vector2(7, 7), Vector2(91, 45)), Color("#563d2e"), true)
		# Furrows.
		for line in range(3):
			draw_line(p + Vector2(10, 16 + line * 13), p + Vector2(95, 16 + line * 13), Color("#98704a"), 2.0)
		var crop_name := str(plot.get("crop", ""))
		var ready_at := int(plot.get("ready_at", 0))
		var harvested := bool(plot.get("harvested", false))
		if crop_name != "" and not harvested:
			var crop_color := Color(CROP_COLORS.get(crop_name, "#79a85a"))
			for plant in range(4):
				var cx := p.x + 20 + plant * 21
				var cy := p.y + 31 + (plant % 2) * 4
				draw_line(Vector2(cx, cy), Vector2(cx - 2, cy - 13), Color("#3d783f"), 3.0)
				draw_circle(Vector2(cx - 3, cy - 13), 4, Color("#5f9a50"))
				draw_circle(Vector2(cx + 3, cy - 15), 4, Color("#71a956"))
				draw_circle(Vector2(cx, cy - 8), 4.5, crop_color)
			if ready_at <= int(Time.get_unix_time_from_system()):
				draw_circle(p + Vector2(91, 10), 6, Color("#f4d76d"))
		else:
			draw_string(ThemeDB.fallback_font, p + Vector2(27, 34), "EMPTY", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#d9c7a4"))
		draw_string(ThemeDB.fallback_font, p + Vector2(6, 13), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f5e6c8"))
		if i == selected_index:
			draw_rect(Rect2(p - Vector2(4, 4), Vector2(113, 67)), Color("#f3d47b"), false, 3.0)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _gui_input(event: InputEvent) -> void:
	var point := Vector2.ZERO
	var pressed := false
	if event is InputEventScreenTouch and event.pressed:
		point = event.position
		pressed = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		point = event.position
		pressed = true
	if not pressed or size.x <= 0.0 or size.y <= 0.0:
		return
	var local := Vector2(point.x * BASE_SIZE.x / size.x, point.y * BASE_SIZE.y / size.y)
	var col := int(floor((local.x - 17.0) / 122.0))
	var row := int(floor((local.y - 122.0) / 75.0))
	if col < 0 or col >= 6 or row < 0:
		return
	var index := row * 6 + col
	if index < plots.size():
		var p := Vector2(17 + col * 122, 122 + row * 75)
		if Rect2(p, Vector2(105, 59)).has_point(local):
			plot_pressed.emit(index)
