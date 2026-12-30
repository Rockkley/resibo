extends Control

signal plot_pressed(index: int)
signal building_pressed(building_id: String)
signal cell_pressed(cell: Vector2i, area_id: String)
signal entity_pressed(entity_id: String)

const WORLD_TEXTURE: Texture2D = preload("res://assets/farm_world.svg")
const STONE_BRIDGE_TEXTURE: Texture2D = preload("res://assets/stone_bridge.svg")
const GARDEN_PLANTERS_TEXTURE: Texture2D = preload("res://assets/garden_planters.svg")
const OAK_TREE_TEXTURE: Texture2D = preload("res://assets/tree_oak.svg")
const WOOD_FENCE_TEXTURE: Texture2D = preload("res://assets/fence_wood.svg")
const FLOWER_TEXTURE: Texture2D = preload("res://assets/flower_white.svg")
const GRASS_TUFT_TEXTURE: Texture2D = preload("res://assets/grass_tuft.svg")
const LANTERN_TEXTURE: Texture2D = preload("res://assets/lantern_wood.svg")
const MOSS_TEXTURE: Texture2D = preload("res://assets/moss_clump.svg")
const WILDFLOWER_PINK_TEXTURE: Texture2D = preload("res://assets/wildflower_pink.svg")
const WILDFLOWER_GOLD_TEXTURE: Texture2D = preload("res://assets/wildflower_gold.svg")
const WILDFLOWER_LAVENDER_TEXTURE: Texture2D = preload("res://assets/wildflower_lavender.svg")
const WILDFLOWER_TEXTURES := {
	"pink": WILDFLOWER_PINK_TEXTURE,
	"gold": WILDFLOWER_GOLD_TEXTURE,
	"lavender": WILDFLOWER_LAVENDER_TEXTURE
}
const MOSS_INSTANCES := [
	{"position": Vector2(81, 90), "scale": 0.48, "phase": 2.943},
	{"position": Vector2(254, 179), "scale": 1.18, "phase": 0.961},
	{"position": Vector2(427, 268), "scale": 0.98, "phase": 5.079},
	{"position": Vector2(600, 357), "scale": 0.78, "phase": 3.097},
	{"position": Vector2(773, 446), "scale": 0.58, "phase": 1.115},
	{"position": Vector2(946, 535), "scale": 1.28, "phase": 5.233},
	{"position": Vector2(1119, 624), "scale": 1.08, "phase": 3.251},
	{"position": Vector2(1292, 713), "scale": 0.88, "phase": 1.269},
	{"position": Vector2(1465, 802), "scale": 0.6799999999999999, "phase": 5.387},
	{"position": Vector2(98, 156), "scale": 0.48, "phase": 4.55},
	{"position": Vector2(271, 245), "scale": 1.18, "phase": 2.568},
	{"position": Vector2(444, 334), "scale": 0.98, "phase": 0.586},
	{"position": Vector2(617, 423), "scale": 0.78, "phase": 4.704},
	{"position": Vector2(790, 512), "scale": 0.58, "phase": 2.722},
	{"position": Vector2(963, 601), "scale": 1.28, "phase": 0.74},
	{"position": Vector2(1136, 690), "scale": 1.08, "phase": 4.858},
	{"position": Vector2(1309, 779), "scale": 0.88, "phase": 2.876},
	{"position": Vector2(1482, 133), "scale": 0.6799999999999999, "phase": 3.759},
	{"position": Vector2(115, 222), "scale": 0.48, "phase": 0.057},
	{"position": Vector2(288, 311), "scale": 1.18, "phase": 4.175},
	{"position": Vector2(461, 400), "scale": 0.98, "phase": 2.193},
	{"position": Vector2(634, 489), "scale": 0.78, "phase": 0.211},
	{"position": Vector2(807, 578), "scale": 0.58, "phase": 4.329},
	{"position": Vector2(980, 667), "scale": 1.28, "phase": 2.347},
	{"position": Vector2(1153, 756), "scale": 1.08, "phase": 0.365},
	{"position": Vector2(1326, 110), "scale": 0.88, "phase": 1.248},
	{"position": Vector2(1499, 199), "scale": 0.6799999999999999, "phase": 5.366},
	{"position": Vector2(132, 288), "scale": 0.48, "phase": 1.664},
	{"position": Vector2(305, 377), "scale": 1.18, "phase": 5.782},
	{"position": Vector2(478, 466), "scale": 0.98, "phase": 3.8},
	{"position": Vector2(651, 555), "scale": 0.78, "phase": 1.818},
	{"position": Vector2(824, 644), "scale": 0.58, "phase": 5.936},
	{"position": Vector2(997, 733), "scale": 1.28, "phase": 3.954},
	{"position": Vector2(1170, 822), "scale": 1.08, "phase": 1.972},
	{"position": Vector2(1343, 176), "scale": 0.88, "phase": 2.855},
	{"position": Vector2(1516, 265), "scale": 0.6799999999999999, "phase": 0.873},
	{"position": Vector2(149, 354), "scale": 0.48, "phase": 3.271},
	{"position": Vector2(322, 443), "scale": 1.18, "phase": 1.289},
	{"position": Vector2(495, 532), "scale": 0.98, "phase": 5.407},
	{"position": Vector2(668, 621), "scale": 0.78, "phase": 3.425},
	{"position": Vector2(841, 710), "scale": 0.58, "phase": 1.443},
	{"position": Vector2(1014, 799), "scale": 1.28, "phase": 5.561}
]
const WILDFLOWER_INSTANCES := [
	{"position": Vector2(150, 180), "variant": "pink", "phase": 4.53},
	{"position": Vector2(361, 247), "variant": "gold", "phase": 2.754},
	{"position": Vector2(572, 314), "variant": "lavender", "phase": 0.978},
	{"position": Vector2(783, 381), "variant": "pink", "phase": 5.302},
	{"position": Vector2(994, 448), "variant": "gold", "phase": 3.526},
	{"position": Vector2(1205, 515), "variant": "lavender", "phase": 1.75},
	{"position": Vector2(1416, 582), "variant": "pink", "phase": 6.074},
	{"position": Vector2(117, 649), "variant": "gold", "phase": 3.028},
	{"position": Vector2(328, 716), "variant": "lavender", "phase": 1.252},
	{"position": Vector2(539, 783), "variant": "pink", "phase": 5.576},
	{"position": Vector2(750, 200), "variant": "gold", "phase": 2.75},
	{"position": Vector2(961, 267), "variant": "lavender", "phase": 0.974},
	{"position": Vector2(1172, 334), "variant": "pink", "phase": 5.298},
	{"position": Vector2(1383, 401), "variant": "gold", "phase": 3.522},
	{"position": Vector2(84, 468), "variant": "lavender", "phase": 0.476},
	{"position": Vector2(295, 535), "variant": "pink", "phase": 4.8},
	{"position": Vector2(506, 602), "variant": "gold", "phase": 3.024},
	{"position": Vector2(717, 669), "variant": "lavender", "phase": 1.248},
	{"position": Vector2(928, 736), "variant": "pink", "phase": 5.572},
	{"position": Vector2(1139, 803), "variant": "gold", "phase": 3.796},
	{"position": Vector2(1350, 220), "variant": "lavender", "phase": 0.97},
	{"position": Vector2(51, 287), "variant": "pink", "phase": 4.024},
	{"position": Vector2(262, 354), "variant": "gold", "phase": 2.248},
	{"position": Vector2(473, 421), "variant": "lavender", "phase": 0.472},
	{"position": Vector2(684, 488), "variant": "pink", "phase": 4.796},
	{"position": Vector2(895, 555), "variant": "gold", "phase": 3.02}
]
const FLOWER_INSTANCES := [
	{"position": Vector2(84, 412), "scale": 1.1, "phase": 0.2},
	{"position": Vector2(116, 425), "scale": 0.8, "phase": 1.0},
	{"position": Vector2(150, 399), "scale": 0.9, "phase": 1.7},
	{"position": Vector2(570, 280), "scale": 0.8, "phase": 2.4},
	{"position": Vector2(610, 288), "scale": 1.1, "phase": 3.1},
	{"position": Vector2(660, 294), "scale": 0.8, "phase": 3.8},
	{"position": Vector2(1330, 332), "scale": 0.8, "phase": 4.5},
	{"position": Vector2(1370, 336), "scale": 1.1, "phase": 5.2},
	{"position": Vector2(1400, 337), "scale": 0.8, "phase": 5.9},
	{"position": Vector2(1260, 700), "scale": 0.8, "phase": 0.7},
	{"position": Vector2(1305, 714), "scale": 1.1, "phase": 1.4},
	{"position": Vector2(1350, 691), "scale": 0.7, "phase": 2.1}
]
const GRASS_TUFT_INSTANCES := [
	{"position": Vector2(225, 700), "scale": 1.1, "phase": 0.4},
	{"position": Vector2(280, 720), "scale": 0.8, "phase": 1.6},
	{"position": Vector2(365, 740), "scale": 1.0, "phase": 2.8},
	{"position": Vector2(1230, 820), "scale": 1.0, "phase": 4.0},
	{"position": Vector2(1450, 700), "scale": 0.8, "phase": 5.2}
]
const LANTERN_INSTANCES := [
	{"position": Vector2(345, 464), "phase": 0.2},
	{"position": Vector2(705, 402), "phase": 1.7},
	{"position": Vector2(1115, 512), "phase": 3.2},
	{"position": Vector2(1320, 651), "phase": 4.7}
]
const WOOD_FENCE_INSTANCES := [
	{"position": Vector2(350, 710), "rotation": 0.488692190558},
	{"position": Vector2(440, 755), "rotation": 0.488692190558},
	{"position": Vector2(530, 800), "rotation": 0.488692190558},
	{"position": Vector2(1010, 748), "rotation": -0.488692190558},
	{"position": Vector2(1100, 700), "rotation": -0.488692190558},
	{"position": Vector2(1190, 650), "rotation": -0.488692190558},
	{"position": Vector2(1390, 570), "rotation": 0.488692190558},
	{"position": Vector2(1470, 615), "rotation": 0.488692190558}
]
const OAK_TREE_INSTANCES := [
	{"position": Vector2(90, 265), "scale": 1.16, "phase": 0.1},
	{"position": Vector2(610, 155), "scale": 0.84, "phase": 1.2},
	{"position": Vector2(930, 105), "scale": 0.82, "phase": 2.0},
	{"position": Vector2(1320, 100), "scale": 0.9, "phase": 2.8},
	{"position": Vector2(1550, 760), "scale": 1.02, "phase": 3.6},
	{"position": Vector2(300, 680), "scale": 0.84, "phase": 4.2},
	{"position": Vector2(310, 820), "scale": 0.78, "phase": 5.0},
	{"position": Vector2(1250, 815), "scale": 0.82, "phase": 5.8}
]
const CROP_ATLAS: Texture2D = preload("res://assets/crops_growth.svg")
const EXTRA_CROP_ATLAS: Texture2D = preload("res://assets/crops_extra.svg")
const OBJECTS_ATLAS: Texture2D = preload("res://assets/farm_buildings.svg")
const CHARACTERS_ATLAS: Texture2D = preload("res://assets/characters_atlas.svg")

const WORLD_SIZE := Vector2(1600.0, 900.0)
const STATIC_BED_GROUND_POINTS := [Vector2(800, 610), Vector2(360, 635), Vector2(570, 700), Vector2(800, 775), Vector2(1030, 700), Vector2(1190, 690)]
const STATIC_BUILDING_HOTSPOTS := {
	"Mill": Rect2(650, 175, 335, 370),
	"Bakery": Rect2(980, 165, 355, 395),
	"ArcaneStill": Rect2(1345, 300, 245, 330)
}
const STATIC_ENTITY_HOTSPOTS := {
	"Farmhouse": Rect2(85, 135, 520, 420),
	"Barn": Rect2(5, 540, 250, 290),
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
	"Sunflower": 3000, "Grape": 4200, "Moonberry": 5400, "Crystalroot": 7200,
	"Cabbage": 3600, "Beet": 4200
}
const CROP_ARCHETYPE := {
	"Turnip": 0, "Carrot": 1, "Potato": 2, "Wheat": 3,
	"Tomato": 4, "Corn": 5, "Pumpkin": 6, "Strawberry": 7,
	"Sunflower": 8, "Grape": 9, "Moonberry": 10, "Crystalroot": 11,
	"Cabbage": 12, "Beet": 13
}
const CROP_TINTS := {
	"Turnip": Color("#fff4e2"), "Carrot": Color("#ffd0a0"), "Potato": Color("#ddc39d"),
	"Tomato": Color("#ffc1af"), "Strawberry": Color("#ffd0e0"), "Moonberry": Color("#d1caff"),
	"Wheat": Color("#fff0ba"), "Corn": Color("#ffdf83"), "Sunflower": Color("#ffe7a0"),
	"Grape": Color("#d4bbf2"), "Crystalroot": Color("#b7f4e7"), "Pumpkin": Color("#ffca7d"),
	"Cabbage": Color("#e1f0c7"), "Beet": Color("#f1c3d1")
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
var current_time_precise := 0.0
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

func _notification(what: int) -> void:
	# Пересчитываем масштаб и центр после изменения доступной области экрана.
	if what == NOTIFICATION_RESIZED and is_node_ready():
		call_deferred("center_camera")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var ambience := ShaderMaterial.new()
	ambience.shader = preload("res://assets/farm_ambient.gdshader")
	ambience.set_shader_parameter("foliage_amount", 0.00145)
	ambience.set_shader_parameter("water_amount", 0.0011)
	material = ambience
	current_time = int(Time.get_unix_time_from_system())
	current_time_precise = Time.get_unix_time_from_system()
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
		current_time_precise = Time.get_unix_time_from_system()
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
	current_time_precise = float(timestamp)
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
	# Вписываем всю ферму в доступную область, не обрезая здания и грядки.
	zoom = clampf(minf(size.x / WORLD_SIZE.x, size.y / WORLD_SIZE.y), MIN_ZOOM, MAX_ZOOM)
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

func _is_world_rect_visible(world_rect: Rect2, margin: float = 64.0) -> bool:
	# Переводим экранную область камеры обратно в координаты мира.
	# Дополнительный запас сохраняет объекты у края кадра и учитывает покачивание.
	if zoom <= 0.0 or size.x <= 0.0 or size.y <= 0.0:
		return true
	var visible_world_rect := Rect2(-camera_offset / zoom, size / zoom).grow(margin)
	return visible_world_rect.intersects(world_rect)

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
	_draw_daylight_overlay()
	_draw_decomposed_bridge()
	_draw_decomposed_planters()
	_draw_decomposed_trees()
	_draw_decomposed_fences()
	_draw_decomposed_flora()
	_draw_decomposed_groundcover()
	_draw_decomposed_lanterns()
	# Construction cells only appear during an active placement action.
	if placement_mode != "" and bool(render_settings.get("show_build_grid", true)):
		_draw_placement_grid()
	_draw_world_objects()
	_draw_world_ambience()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_decomposed_bridge() -> void:
	# Каменный мост вынесен из фоновой карты и рисуется отдельным объектом мира.
	var bridge_rect := Rect2(1120.0, 690.0, 260.0, 160.0)
	if not _is_world_rect_visible(bridge_rect):
		return
	draw_texture_rect(STONE_BRIDGE_TEXTURE, bridge_rect, false)
func _draw_decomposed_planters() -> void:
	# Две клумбы вынесены из фоновой иллюстрации без изменения исходной геометрии.
	var planters_rect := Rect2(570.0, 690.0, 200.0, 140.0)
	if not _is_world_rect_visible(planters_rect):
		return
	draw_texture_rect(GARDEN_PLANTERS_TEXTURE, planters_rect, false)
func _draw_decomposed_trees() -> void:
	# Деревья извлечены из фоновой иллюстрации и теперь являются отдельными объектами.
	# Консервативная рамка учитывает размер кроны и её поворот.
	for tree in OAK_TREE_INSTANCES:
		var position: Vector2 = tree["position"]
		var tree_scale := float(tree["scale"])
		var tree_bounds := Rect2(position - Vector2(150.0, 170.0) * tree_scale, Vector2(300.0, 190.0) * tree_scale)
		if not _is_world_rect_visible(tree_bounds, 48.0):
			continue
		var phase := float(tree["phase"])
		var sway := sin(animation_time * 1.15 + phase) * 0.018
		draw_set_transform(camera_offset + position * zoom, sway, Vector2.ONE * zoom * tree_scale)
		draw_texture_rect(OAK_TREE_TEXTURE, Rect2(-60.0, -130.0, 120.0, 130.0), false)
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
func _draw_decomposed_fences() -> void:
	# Сегменты забора — самостоятельные спрайты с сохранёнными координатами и поворотом.
	for fence in WOOD_FENCE_INSTANCES:
		var position: Vector2 = fence["position"]
		if not _is_world_rect_visible(Rect2(position - Vector2(125.0, 125.0), Vector2(250.0, 250.0)), 32.0):
			continue
		var rotation := float(fence["rotation"])
		draw_set_transform(camera_offset + position * zoom, rotation, Vector2.ONE * zoom)
		draw_texture_rect(WOOD_FENCE_TEXTURE, Rect2(-86.0, -50.0, 172.0, 100.0), false)
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
func _draw_decomposed_flora() -> void:
	# Цветы и травяные куртины вынесены из карты и теперь имеют отдельные фазы ветра.
	var reduce_motion := bool(render_settings.get("reduce_animations", false))
	for flower in FLOWER_INSTANCES:
		var flower_position: Vector2 = flower["position"]
		var flower_scale := float(flower["scale"])
		if not _is_world_rect_visible(Rect2(flower_position - Vector2(42.0, 48.0) * flower_scale, Vector2(84.0, 88.0) * flower_scale), 28.0):
			continue
		var flower_phase := float(flower["phase"])
		var flower_sway := 0.0 if reduce_motion else sin(animation_time * 1.0 + flower_phase) * 0.028
		draw_set_transform(camera_offset + flower_position * zoom, flower_sway, Vector2.ONE * zoom * flower_scale)
		draw_texture_rect(FLOWER_TEXTURE, Rect2(-24.0, -34.0, 48.0, 48.0), false)
	for tuft in GRASS_TUFT_INSTANCES:
		var tuft_position: Vector2 = tuft["position"]
		var tuft_scale := float(tuft["scale"])
		if not _is_world_rect_visible(Rect2(tuft_position - Vector2(34.0, 43.0) * tuft_scale, Vector2(68.0, 70.0) * tuft_scale), 28.0):
			continue
		var tuft_phase := float(tuft["phase"])
		var tuft_sway := 0.0 if reduce_motion else sin(animation_time * 0.72 + tuft_phase) * 0.035
		draw_set_transform(camera_offset + tuft_position * zoom, tuft_sway, Vector2.ONE * zoom * tuft_scale)
		draw_texture_rect(GRASS_TUFT_TEXTURE, Rect2(-18.0, -33.0, 36.0, 36.0), false)
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
func _draw_decomposed_groundcover() -> void:
	# Мох и мелкие полевые цветы — самостоятельные объекты, снятые с исходной SVG-карты.
	var reduce_motion := bool(render_settings.get("reduce_animations", false))
	for moss in MOSS_INSTANCES:
		var moss_position: Vector2 = moss["position"]
		var moss_scale := float(moss["scale"])
		if not _is_world_rect_visible(Rect2(moss_position - Vector2(40.0, 50.0) * moss_scale, Vector2(80.0, 80.0) * moss_scale), 28.0):
			continue
		var moss_phase := float(moss["phase"])
		var moss_sway := 0.0 if reduce_motion else sin(animation_time * 0.55 + moss_phase) * 0.012
		draw_set_transform(camera_offset + moss_position * zoom, moss_sway, Vector2.ONE * zoom * moss_scale)
		draw_texture_rect(MOSS_TEXTURE, Rect2(-16.0, -26.0, 48.0, 48.0), false)
	for flower in WILDFLOWER_INSTANCES:
		var flower_position: Vector2 = flower["position"]
		if not _is_world_rect_visible(Rect2(flower_position - Vector2(18.0, 27.0), Vector2(36.0, 40.0)), 24.0):
			continue
		var flower_phase := float(flower["phase"])
		var flower_sway := 0.0 if reduce_motion else sin(animation_time * 0.9 + flower_phase) * 0.022
		var flower_texture: Texture2D = WILDFLOWER_TEXTURES[str(flower["variant"])]
		draw_set_transform(camera_offset + flower_position * zoom, flower_sway, Vector2.ONE * zoom)
		draw_texture_rect(flower_texture, Rect2(-9.0, -20.0, 24.0, 32.0), false)
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
func _draw_decomposed_lanterns() -> void:
	# Светильники рисуются после сумеречного слоя, поэтому их огоньки остаются видимыми ночью.
	for lantern in LANTERN_INSTANCES:
		var position: Vector2 = lantern["position"]
		if not _is_world_rect_visible(Rect2(position - Vector2(55.0, 130.0), Vector2(110.0, 145.0)), 32.0):
			continue
		var phase := float(lantern["phase"])
		var flicker := 0.075 + sin(animation_time * 4.2 + phase) * 0.012
		var glow_center := position + Vector2(0.0, -48.0)
		draw_circle(glow_center, 43.0, Color(1.0, 0.62, 0.24, flicker * 0.34))
		draw_circle(glow_center, 21.0, Color(1.0, 0.74, 0.34, flicker * 0.52))
		draw_set_transform(camera_offset + position * zoom, 0.0, Vector2.ONE * zoom)
		draw_texture_rect(LANTERN_TEXTURE, Rect2(-22.5, -76.0, 45.0, 80.0), false)
	draw_set_transform(camera_offset, 0.0, Vector2(zoom, zoom))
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
		var plot_bounds := Rect2(pos + Vector2(-145.0, -255.0), Vector2(290.0, 310.0))
		if not _is_world_rect_visible(plot_bounds, 32.0):
			continue
		draw_items.append({"kind": "plot", "index": i, "position": pos, "sort_y": pos.y})
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("backdrop", false)):
			continue
		if not building.has("cell_x") or not building.has("cell_y"):
			continue
		var pos := _grid_to_world(Vector2i(int(building["cell_x"]), int(building["cell_y"])))
		var building_bounds := Rect2(pos + Vector2(-170.0, -265.0), Vector2(340.0, 330.0))
		if not _is_world_rect_visible(building_bounds, 32.0):
			continue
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
		draw_colored_polygon(_diamond(center + Vector2(0, -14), 200, 108), Color(1.0, 0.83, 0.37, 0.10))
		draw_polyline(_closed_diamond(center + Vector2(0, -14), 204, 112), Color("#ffe6a0"), 4.0, true)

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
	var atlas: Texture2D = CROP_ATLAS if archetype < 12 else EXTRA_CROP_ATLAS
	var atlas_column := archetype if archetype < 12 else archetype - 12
	var slot := int(plot.get("slot", index))
	var sprite_size := 220.0 if slot >= 0 and slot < STATIC_BED_GROUND_POINTS.size() else 116.0
	var progress := _growth_progress(plot, crop_id)
	var wind := sin(animation_time * 2.15 + float(index) * 0.73)
	var bob := wind * (1.1 + progress * 1.3)
	var destination := Rect2(center + Vector2(-sprite_size * 0.5, -sprite_size + 3.0 + bob), Vector2(sprite_size, sprite_size))
	var tint: Color = CROP_TINTS.get(crop_id, Color.WHITE)

	# Плавно смешиваем соседние стадии роста, чтобы переход не выглядел резким.
	var from_stage := -1
	var to_stage := -1
	var blend := 0.0
	if progress >= 0.28 and progress < 0.40:
		from_stage = 0
		to_stage = 1
		blend = crop_stage_transition(progress, 0)
	elif progress >= 0.66 and progress < 0.78:
		from_stage = 1
		to_stage = 2
		blend = crop_stage_transition(progress, 1)

	if from_stage >= 0:
		var old_source := Rect2(float(atlas_column) * 96.0, float(from_stage) * 96.0, 96.0, 96.0)
		var new_source := Rect2(float(atlas_column) * 96.0, float(to_stage) * 96.0, 96.0, 96.0)
		draw_texture_rect_region(atlas, destination, old_source, tint * Color(1.0, 1.0, 1.0, 1.0 - blend), false, true)
		draw_texture_rect_region(atlas, destination, new_source, tint * Color(1.0, 1.0, 1.0, blend), false, true)
	else:
		var source := Rect2(float(atlas_column) * 96.0, float(stage) * 96.0, 96.0, 96.0)
		draw_texture_rect_region(atlas, destination, source, tint, false, true)

	# Лёгкая роса и колыхание над листьями поддерживают жизнь даже на короткой стадии.
	if progress > 0.05:
		var leaf_anchor := center + Vector2(0.0, -sprite_size * 0.67 + bob)
		var sway := wind * (4.0 + progress * 3.0) * (sprite_size / 220.0)
		draw_line(leaf_anchor + Vector2(-9.0, 0.0), leaf_anchor + Vector2(-15.0 + sway, -5.0), Color(0.73, 0.88, 0.52, 0.36), 1.5 * (sprite_size / 220.0), true)
		draw_line(leaf_anchor + Vector2(9.0, 0.0), leaf_anchor + Vector2(15.0 + sway, -5.0), Color(0.73, 0.88, 0.52, 0.36), 1.5 * (sprite_size / 220.0), true)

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

func crop_stage_transition(progress: float, from_stage: int) -> float:
	# S-кривая сглаживает смену спрайта в середине переходного окна.
	var start := 0.28 if from_stage == 0 else 0.66
	var t := clampf((progress - start) / 0.12, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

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
	var now := current_time_precise if current_time_precise > 0.0 else float(current_time)
	return clampf((now - float(planted_at)) / float(duration), 0.0, 1.0)

func _draw_building(building_id: String, center: Vector2) -> void:
	var sprite_col := int(BUILDING_SPRITE.get(building_id, 0))
	var source := Rect2(float(sprite_col % 3) * 256.0, float(floori(float(sprite_col) / 3.0)) * 256.0, 256.0, 256.0)
	var draw_size := Vector2(196, 210)
	var bob := sin(animation_time * 1.15 + float(sprite_col) * 0.8) * 1.1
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

func _draw_daylight_overlay() -> void:
	# Local daylight changes the farm's atmosphere without affecting crop clocks.
	var clock := Time.get_datetime_dict_from_system()
	var minutes := int(clock.get("hour", 12)) * 60 + int(clock.get("minute", 0))
	var night := 0.0
	if minutes < 300:
		night = 1.0
	elif minutes < 420:
		night = 1.0 - float(minutes - 300) / 120.0
	elif minutes >= 1260:
		night = minf(1.0, float(minutes - 1260) / 180.0)
	elif minutes >= 1140:
		night = float(minutes - 1140) / 120.0
	if night > 0.01:
		draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color(0.035, 0.075, 0.17, night * 0.36))
	var golden := 0.0
	if minutes >= 360 and minutes < 480:
		golden = 1.0 - absf(float(minutes - 420)) / 60.0
	elif minutes >= 1020 and minutes < 1200:
		golden = 1.0 - absf(float(minutes - 1110)) / 90.0
	if golden > 0.01:
		draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color(1.0, 0.54, 0.23, golden * 0.085))

func _draw_birds(time_value: float) -> void:
	for bird_index in range(4):
		var x := 300.0 + fposmod(time_value * 27.0 + float(bird_index) * 255.0, 960.0)
		var y := 112.0 + float(bird_index % 2) * 44.0 + sin(time_value * 0.8 + float(bird_index)) * 12.0
		if not _is_world_rect_visible(Rect2(Vector2(x - 10.0, y - 4.0), Vector2(20.0, 12.0)), 12.0):
			continue
		var wing := 4.0 + sin(time_value * 7.0 + float(bird_index) * 1.7) * 2.0
		draw_line(Vector2(x - 8.0, y), Vector2(x, y + wing), Color("#314b40"), 2.1, true)
		draw_line(Vector2(x, y + wing), Vector2(x + 8.0, y), Color("#314b40"), 2.1, true)
func _draw_fire_embers(time_value: float) -> void:
	for ember_index in range(9):
		var phase := fposmod(time_value * 0.32 + float(ember_index) * 0.113, 1.0)
		var x := 1228.0 + sin(time_value * 1.3 + float(ember_index) * 1.8) * (9.0 + phase * 7.0)
		var y := 391.0 - phase * 94.0
		var radius := 1.3 + phase * 1.8
		if not _is_world_rect_visible(Rect2(Vector2(x - 5.0, y - 5.0), Vector2(10.0, 10.0)), 8.0):
			continue
		draw_circle(Vector2(x, y), radius + 2.8, Color(1.0, 0.54, 0.17, 0.10 * (1.0 - phase)))
		draw_circle(Vector2(x, y), radius, Color(1.0, 0.78, 0.36, 0.52 * (1.0 - phase)))
func _draw_world_ambience() -> void:
	# Интерактивные ориентиры остаются видимыми даже при снижении качества анимации.
	var well_center := Vector2(280, 705)
	if _is_world_rect_visible(Rect2(well_center + Vector2(-90.0, -185.0), Vector2(180.0, 230.0)), 24.0):
		_draw_well(well_center, animation_time)
	var orchard_center := Vector2(112, 748)
	if _is_world_rect_visible(Rect2(orchard_center + Vector2(-52.0, -112.0), Vector2(104.0, 104.0)), 20.0):
		_draw_orchard_fruit(orchard_center, animation_time)
	if bool(render_settings.get("reduce_animations", false)):
		_draw_farm_characters()
		return
	# Вращающиеся ориентиры и частицы не создают команды отрисовки вне камеры.
	if _is_world_rect_visible(Rect2(Vector2(700.0, 145.0), Vector2(246.0, 246.0)), 20.0):
		_draw_rotor(Vector2(823, 266), 104, animation_time * 0.42, 10.0, 8.0, Color("#e8d1a0"), Color("#785538"))
	if _is_world_rect_visible(Rect2(Vector2(1375.0, 432.0), Vector2(180.0, 180.0)), 20.0):
		_draw_waterwheel(Vector2(1465, 522), 76, animation_time * 0.34)
	if _is_world_rect_visible(Rect2(Vector2(1170.0, 340.0), Vector2(110.0, 120.0)), 20.0):
		_draw_fire_glow(Vector2(1240, 390), animation_time)
		_draw_fire_glow(Vector2(1218, 423), animation_time + 0.7)
	_draw_floating_pollen(animation_time)
	_draw_birds(animation_time)
	_draw_fire_embers(animation_time)
	_draw_river_current(animation_time)
	_draw_fluttering_petals(animation_time)
	for i in range(9):
		var phase := animation_time * 0.7 + float(i) * 0.77
		var water_point := Vector2(1440.0 + sin(phase) * 28.0, 420.0 + float(i) * 38.0)
		if _is_world_rect_visible(Rect2(water_point - Vector2(10.0, 10.0), Vector2(20.0, 20.0)), 8.0):
			draw_arc(water_point, 7.0 + sin(phase * 1.5) * 2.0, 0.1, 2.8, 16, Color(0.82, 1.0, 0.95, 0.34), 2.0)
	for light in [Vector2(1210, 400), Vector2(500, 365), Vector2(325, 290)]:
		if not _is_world_rect_visible(Rect2(light - Vector2(36.0, 36.0), Vector2(72.0, 72.0)), 8.0):
			continue
		var flicker := 0.11 + (sin(animation_time * 5.1 + light.x) + 1.0) * 0.055
		draw_circle(light, 32.0, Color(1.0, 0.63, 0.25, flicker))
	for puff_index in range(4):
		var phase := fposmod(animation_time * 0.27 + float(puff_index) * 0.25, 1.0)
		var smoke := Vector2(1262 + sin(animation_time + puff_index) * 5.0, 205 - phase * 68.0)
		if not _is_world_rect_visible(Rect2(smoke - Vector2(16.0, 16.0), Vector2(32.0, 32.0)), 12.0):
			continue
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
		if not _is_world_rect_visible(Rect2(Vector2(x - 3.0, y - 3.0), Vector2(6.0, 6.0)), 8.0):
			continue
		var alpha := 0.18 + 0.18 * (0.5 + 0.5 * sin(time * 1.7 + float(i)))
		draw_circle(Vector2(x, y), 1.5 + float(i % 3) * 0.4, Color(1.0, 0.89, 0.59, alpha))
func _draw_river_current(time_value: float) -> void:
	# Тонкие световые дорожки движутся вниз по водопаду и реке.
	for i in range(15):
		var phase := fposmod(time_value * 0.34 + float(i) * 0.071, 1.0)
		var x := 1410.0 + sin(time_value * 0.62 + float(i) * 1.4) * (13.0 + float(i % 4) * 4.0)
		var y := 205.0 + phase * 385.0
		var length := 12.0 + float(i % 4) * 5.0
		if not _is_world_rect_visible(Rect2(Vector2(x - 12.0, y - 4.0), Vector2(28.0, length + 10.0)), 10.0):
			continue
		var alpha := 0.12 + 0.13 * (0.5 + 0.5 * sin(time_value * 2.1 + float(i)))
		draw_line(Vector2(x, y), Vector2(x + sin(time_value + float(i)) * 3.0, y + length), Color(0.82, 0.96, 1.0, alpha), 1.2 + float(i % 2) * 0.6, true)
		if i % 3 == 0:
			draw_arc(Vector2(x + 7.0, y + length), 4.0 + phase * 2.0, 0.0, TAU, 12, Color(0.91, 1.0, 1.0, alpha * 0.75), 1.0, true)
func _draw_fluttering_petals(time_value: float) -> void:
	# Лепестки проходят над садом по ветру, не перекрывая игровые объекты.
	for i in range(9):
		var phase := fposmod(time_value * 0.075 + float(i) * 0.113, 1.0)
		var x := 255.0 + float((i * 149) % 1030) + sin(time_value * 0.8 + float(i) * 2.0) * 17.0
		var y := 240.0 + float((i * 97) % 510) - phase * 28.0
		if not _is_world_rect_visible(Rect2(Vector2(x - 22.0, y - 22.0), Vector2(44.0, 44.0)), 12.0):
			continue
		var rotation := sin(time_value * 1.8 + float(i)) * 0.7
		var tint := Color("#f6d6c8") if i % 2 == 0 else Color("#e8c8ee")
		tint.a = 0.25 + 0.16 * (0.5 + 0.5 * sin(time_value * 2.0 + float(i)))
		var side := Vector2(cos(rotation), sin(rotation)) * 3.2
		draw_line(Vector2(x, y) - side, Vector2(x, y) + side, tint, 1.6, true)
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

func character_frame_at(time_value: float, frame_rate: float) -> int:
	return posmod(int(floor(time_value * frame_rate)), 4)

func _draw_character_sprite(row: int, frame: int, ground: Vector2, cell_size: Vector2) -> void:
	var source := Rect2(float(frame) * 256.0, float(row) * 192.0, 256.0, 192.0)
	var destination := Rect2(
		Vector2(ground.x - cell_size.x * 0.5, ground.y - cell_size.y),
		cell_size
	)
	draw_texture_rect_region(CHARACTERS_ATLAS, destination, source, Color.WHITE, false, true)

func _draw_farm_characters() -> void:
	# Все актёры находятся в ограниченной области фермы; не строим их спрайты вне кадра.
	if not _is_world_rect_visible(Rect2(390.0, 500.0, 900.0, 360.0), 24.0):
		return
	# Each animated actor is a separate, selectable sprite with a stable ground anchor.
	var farmer_ground := Vector2(950 + sin(animation_time * 0.31) * 7.0, 660 + sin(animation_time * 1.8) * 1.4)
	var dog_ground := Vector2(1032 + sin(animation_time * 0.52 + 0.8) * 11.0, 684 + absf(sin(animation_time * 2.2)) * 1.2)
	var cow_ground := Vector2(1200, 790 + sin(animation_time * 1.35) * 1.2)
	var hen_one_ground := Vector2(425, 704)
	var hen_two_ground := Vector2(485, 692)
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
	# Интерактивные объекты переднего плана должны получать нажатие раньше грядок.
	# Яблоня имеет собственную компактную область, не перекрывающую соседние грядки.
	if Rect2(42, 650, 145, 185).has_point(world_point):
		entity_pressed.emit("Tree")
		return
	if Rect2(190, 620, 180, 165).has_point(world_point):
		entity_pressed.emit("Well")
		return
	# Garden beds have priority over nearby building hitboxes.
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		var center := _plot_world_position(plot, i)
		var crop_id := str(plot.get("crop", ""))
		var plot_hitbox := Rect2(center + Vector2(-108, -210 if crop_id != "" else -78), Vector2(216, 255 if crop_id != "" else 118))
		if plot_hitbox.has_point(world_point):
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
