extends Control

const FarmArt = preload("res://scripts/farm_art.gd")
const SAVE_PATH := "user://savegame.json"
const BACKDROP_BUILDINGS := ["Mill", "Bakery", "ArcaneStill"]
const CROP_DISPLAY_NAMES := {
	"Turnip": "Репа", "Carrot": "Морковь", "Potato": "Картофель", "Wheat": "Пшеница",
	"Tomato": "Помидор", "Corn": "Кукуруза", "Pumpkin": "Тыква", "Strawberry": "Клубника",
	"Sunflower": "Подсолнечник", "Grape": "Виноград", "Moonberry": "Лунная ягода", "Crystalroot": "Кристаллокорень",
	"Cabbage": "Капуста", "Beet": "Свёкла"
}
const BUILDING_DISPLAY_NAMES := {
	"Mill": "Мельница", "Bakery": "Пекарня", "JamKitchen": "Варочная мастерская",
	"OilPress": "Маслобойня", "Preserves": "Консервная мастерская", "ArcaneStill": "Алхимическая башня"
}
const CROP_XP := {
	"Turnip": 3, "Carrot": 6, "Potato": 8, "Wheat": 10,
	"Tomato": 12, "Corn": 14, "Pumpkin": 18, "Strawberry": 20,
	"Sunflower": 22, "Grape": 25, "Moonberry": 35, "Crystalroot": 45,
	"Cabbage": 24, "Beet": 28
}
const TASKS := [
	{"id": "plant_three", "title": "Первые борозды", "description": "Посади три культуры на ферме.", "key": "planted", "target": 3, "coins": 80, "wood": 12, "xp": 45},
	{"id": "harvest_five", "title": "Первый урожай", "description": "Собери пять культур с грядок.", "key": "harvested", "target": 5, "coins": 140, "wood": 20, "xp": 90},
	{"id": "restore_mill", "title": "Запусти мельницу", "description": "Восстанови старую мельницу.", "key": "restored", "target": 1, "coins": 170, "wood": 25, "xp": 110},
	{"id": "make_two", "title": "Ремесленные товары", "description": "Забери два готовых товара из мастерской.", "key": "produced", "target": 2, "coins": 230, "wood": 30, "xp": 150},
	{"id": "sell_goods", "title": "Удачный торговый день", "description": "Продай пять культур или готовых товаров.", "key": "sold", "target": 5, "coins": 300, "wood": 35, "xp": 180}
]
const PROFILE_INDEX_PATH := "user://profiles.json"
const CROP_PREVIEW_ATLAS: Texture2D = preload("res://assets/crops_growth.svg")
const EXTRA_CROP_PREVIEW_ATLAS: Texture2D = preload("res://assets/crops_extra.svg")
const REFERENCE_UI_ATLAS: Texture2D = preload("res://assets/reference_ui_atlas.svg")
const REFERENCE_SEED_ATLAS: Texture2D = preload("res://assets/reference_seed_icons.svg")
const REFERENCE_UI_ICON_INDEX := {
	"coin": 0, "wood": 1, "gem": 2, "mail": 3, "friends": 4, "settings": 5,
	"tasks": 6, "map": 7, "trophy": 8, "build": 9, "inventory": 10, "recipes": 11,
	"market": 12, "profile": 13, "camera_plus": 14, "camera_minus": 15, "camera_pan": 16
}
const REFERENCE_SEED_ICON_INDEX := {"Carrot": 0, "Tomato": 1, "Cabbage": 2, "Corn": 3, "Pumpkin": 4, "Beet": 5}
const FARMER_AVATAR: Texture2D = preload("res://assets/farmer_portrait.svg")
const CROP_SPRITE_INDEX := {
	"Turnip": 0, "Carrot": 1, "Potato": 2, "Wheat": 3,
	"Tomato": 4, "Corn": 5, "Pumpkin": 6, "Strawberry": 7,
	"Sunflower": 8, "Grape": 9, "Moonberry": 10, "Crystalroot": 11,
	"Cabbage": 12, "Beet": 13
}
const SEED_PICKER_ORDER := [
	"Carrot", "Tomato", "Cabbage", "Corn", "Pumpkin", "Beet",
	"Turnip", "Potato", "Wheat", "Strawberry", "Sunflower", "Grape", "Moonberry", "Crystalroot"
]
const AREA_GRID_BOUNDS := {
	"Orchard": Rect2i(7, 9, 3, 3),
	"Home": Rect2i(10, 8, 3, 3),
	"Meadow": Rect2i(13, 5, 3, 3),
	"Riverside": Rect2i(13, 2, 3, 3),
	"Highlands": Rect2i(10, 1, 3, 3)
}
const GRID_ORIGIN := Vector2(600.0, 250.0)
const GRID_STEP_X := 65.0
const GRID_STEP_Y := 32.0
const HOME_START_CELLS := [Vector2i(10, 8), Vector2i(12, 8), Vector2i(10, 9), Vector2i(12, 9), Vector2i(10, 10), Vector2i(12, 10)]

const CROPS := {
	"Turnip": {"name": "Turnip", "level": 1, "seed": 4, "sell": 18, "seconds": 120},
	"Carrot": {"name": "Carrot", "level": 1, "seed": 7, "sell": 34, "seconds": 240},
	"Potato": {"name": "Potato", "level": 3, "seed": 10, "sell": 58, "seconds": 420},
	"Wheat": {"name": "Wheat", "level": 4, "seed": 14, "sell": 84, "seconds": 600},
	"Tomato": {"name": "Tomato", "level": 5, "seed": 20, "sell": 120, "seconds": 900},
	"Corn": {"name": "Corn", "level": 6, "seed": 27, "sell": 165, "seconds": 1200},
	"Pumpkin": {"name": "Pumpkin", "level": 7, "seed": 35, "sell": 230, "seconds": 1800},
	"Strawberry": {"name": "Strawberry", "level": 8, "seed": 45, "sell": 310, "seconds": 2400},
	"Sunflower": {"name": "Sunflower", "level": 9, "seed": 55, "sell": 390, "seconds": 3000},
	"Grape": {"name": "Grape", "level": 10, "seed": 70, "sell": 520, "seconds": 4200},
	"Moonberry": {"name": "Moonberry", "level": 12, "seed": 90, "sell": 700, "seconds": 5400},
	"Crystalroot": {"name": "Crystalroot", "level": 15, "seed": 120, "sell": 980, "seconds": 7200},
	"Cabbage": {"name": "Cabbage", "level": 8, "seed": 60, "sell": 440, "seconds": 3600},
	"Beet": {"name": "Beet", "level": 10, "seed": 75, "sell": 560, "seconds": 4200}
}

const AREAS := [
	{"id": "Home", "name": "Усадьба", "level": 1, "points": 0, "capacity": 6, "description": "Первый участок. Здесь можно размещать грядки и производственные здания."},
	{"id": "Orchard", "name": "Старый сад", "level": 3, "points": 2, "capacity": 4, "description": "Тихий участок среди старых деревьев. Открывается за очки земли."},
	{"id": "Meadow", "name": "Луг", "level": 3, "points": 2, "capacity": 4, "description": "Солнечный участок для новых грядок и мастерских."},
	{"id": "Riverside", "name": "У реки", "level": 6, "points": 4, "capacity": 4, "description": "Плодородная земля у воды для более сложного производства."},
	{"id": "Highlands", "name": "Высокогорье", "level": 9, "points": 6, "capacity": 4, "description": "Высокая терраса для редких культур и продвинутых мастерских."}
]

const RECIPES := {
	"Mill": {"name": "Windmill", "level": 3, "cost": 700, "upgrade": 500, "inputs": {"Wheat": 2}, "product": "Flour", "product_name": "Flour", "value": 230, "seconds": 600, "description": "Turns two bundles of wheat into a sack of flour."},
	"Bakery": {"name": "Bakery", "level": 5, "cost": 1700, "upgrade": 1100, "inputs": {"Flour": 2}, "product": "Bread", "product_name": "Bread", "value": 620, "seconds": 900, "description": "Bakes flour into valuable fresh bread."},
	"JamKitchen": {"name": "Jam Kitchen", "level": 7, "cost": 3200, "upgrade": 2100, "inputs": {"Strawberry": 2}, "product": "Jam", "product_name": "Berry Jam", "value": 850, "seconds": 1200, "description": "Preserves berries in jars of sweet jam."},
	"OilPress": {"name": "Oil Press", "level": 9, "cost": 6000, "upgrade": 3900, "inputs": {"Sunflower": 3}, "product": "Oil", "product_name": "Sunflower Oil", "value": 1450, "seconds": 1800, "description": "Presses sunflower seeds into a valuable bottle of oil."},
	"Preserves": {"name": "Preserving House", "level": 12, "cost": 10500, "upgrade": 6800, "inputs": {"Tomato": 2, "Corn": 2}, "product": "Preserves", "product_name": "Vegetable Preserves", "value": 2450, "seconds": 2400, "description": "Combines vegetables into jars of preserved food."},
	"ArcaneStill": {"name": "Arcane Still", "level": 15, "cost": 19000, "upgrade": 12500, "inputs": {"Moonberry": 2}, "product": "Essence", "product_name": "Moon Essence", "value": 5100, "seconds": 3600, "description": "Extracts a rare essence from moonberries."}
}

const PRODUCT_NAMES := {
	"Flour": "Пшеничная мука", "Cornmeal": "Кукурузная мука", "Starch": "Картофельный крахмал",
	"Bread": "Свежий хлеб", "BerryPie": "Ягодный пирог", "PumpkinLoaf": "Тыквенный хлеб",
	"Jam": "Клубничное варенье", "GrapeJam": "Виноградное варенье", "MoonJam": "Лунное варенье",
	"Oil": "Подсолнечное масло", "PumpkinOil": "Тыквенное масло",
	"Preserves": "Овощные консервы", "RootPickles": "Маринованные корнеплоды", "FruitPreserves": "Фруктовые консервы", "CabbagePickles": "Маринованная капуста", "BeetPickles": "Маринованная свёкла",
	"Essence": "Лунная эссенция", "CrystalEssence": "Кристальная эссенция", "Serum": "Звёздная сыворотка",
	"Milk": "Молоко", "Egg": "Яйца", "Apple": "Яблоки"
}

const BUILDING_RECIPES := {
	"Mill": [
		{"id": "Flour", "name": "Wheat Flour", "inputs": {"Wheat": 2}, "product": "Flour", "product_name": "Wheat Flour", "value": 230, "seconds": 600},
		{"id": "Cornmeal", "name": "Cornmeal", "inputs": {"Corn": 2}, "product": "Cornmeal", "product_name": "Cornmeal", "value": 360, "seconds": 780},
		{"id": "Starch", "name": "Potato Starch", "inputs": {"Potato": 3}, "product": "Starch", "product_name": "Potato Starch", "value": 580, "seconds": 1100}
	],
	"Bakery": [
		{"id": "Bread", "name": "Fresh Bread", "inputs": {"Flour": 2}, "product": "Bread", "product_name": "Fresh Bread", "value": 620, "seconds": 900},
		{"id": "BerryPie", "name": "Berry Pie", "inputs": {"Flour": 1, "Jam": 1}, "product": "BerryPie", "product_name": "Berry Pie", "value": 1500, "seconds": 1200},
		{"id": "PumpkinLoaf", "name": "Pumpkin Loaf", "inputs": {"Flour": 1, "Pumpkin": 1}, "product": "PumpkinLoaf", "product_name": "Pumpkin Loaf", "value": 1400, "seconds": 1150}
	],
	"JamKitchen": [
		{"id": "Jam", "name": "Strawberry Jam", "inputs": {"Strawberry": 2}, "product": "Jam", "product_name": "Strawberry Jam", "value": 850, "seconds": 1200},
		{"id": "GrapeJam", "name": "Grape Jam", "inputs": {"Grape": 2}, "product": "GrapeJam", "product_name": "Grape Jam", "value": 1500, "seconds": 1800},
		{"id": "MoonJam", "name": "Moonberry Preserve", "inputs": {"Moonberry": 1}, "product": "MoonJam", "product_name": "Moonberry Preserve", "value": 1900, "seconds": 2100}
	],
	"OilPress": [
		{"id": "Oil", "name": "Sunflower Oil", "inputs": {"Sunflower": 3}, "product": "Oil", "product_name": "Sunflower Oil", "value": 1450, "seconds": 1800},
		{"id": "PumpkinOil", "name": "Pumpkin Seed Oil", "inputs": {"Pumpkin": 2}, "product": "PumpkinOil", "product_name": "Pumpkin Seed Oil", "value": 1700, "seconds": 2100}
	],
	"Preserves": [
		{"id": "Preserves", "name": "Vegetable Preserves", "inputs": {"Tomato": 2, "Corn": 2}, "product": "Preserves", "product_name": "Vegetable Preserves", "value": 2450, "seconds": 2400},
		{"id": "RootPickles", "name": "Root Pickles", "inputs": {"Carrot": 2, "Potato": 2}, "product": "RootPickles", "product_name": "Root Pickles", "value": 1650, "seconds": 1600},
		{"id": "FruitPreserves", "name": "Fruit Preserves", "inputs": {"Strawberry": 2, "Grape": 1}, "product": "FruitPreserves", "product_name": "Fruit Preserves", "value": 2500, "seconds": 2700},
		{"id": "CabbagePickles", "name": "Cabbage Pickles", "inputs": {"Cabbage": 2, "Carrot": 1}, "product": "CabbagePickles", "product_name": "Cabbage Pickles", "value": 1850, "seconds": 1950},
		{"id": "BeetPickles", "name": "Beet Pickles", "inputs": {"Beet": 2, "Carrot": 1}, "product": "BeetPickles", "product_name": "Beet Pickles", "value": 2100, "seconds": 2250}
	],
	"ArcaneStill": [
		{"id": "Essence", "name": "Moon Essence", "inputs": {"Moonberry": 2}, "product": "Essence", "product_name": "Moon Essence", "value": 5100, "seconds": 3600},
		{"id": "CrystalEssence", "name": "Crystal Essence", "inputs": {"Crystalroot": 2}, "product": "CrystalEssence", "product_name": "Crystal Essence", "value": 9200, "seconds": 5400},
		{"id": "Serum", "name": "Starlight Serum", "inputs": {"Moonberry": 1, "Crystalroot": 1}, "product": "Serum", "product_name": "Starlight Serum", "value": 12000, "seconds": 7200}
	]
}

const CHAPTERS := [
	{"level": 1, "title": "Новое начало", "text": "Старая ферма теперь твоя. Начни с усадьбы, вырасти первые культуры и восстанови старые постройки."},
	{"level": 3, "title": "За старым забором", "text": "Луг открыт. Теперь на ферме достаточно места для расширения и новых культур."},
	{"level": 5, "title": "Возвращение деревни", "text": "Первые мастерские заработали. Жители снова приходят за мукой и свежим хлебом."},
	{"level": 9, "title": "Большое хозяйство", "text": "Ты освоил берег реки. Ферма превращается в небольшое производственное хозяйство."},
	{"level": 13, "title": "Старое высокогорье", "text": "Теперь тебе принадлежат высокие террасы. Здесь растут странные корни и пробуждаются древние механизмы."}
]

var profile_name := ""
var reference_ui_atlas: Texture2D
var reference_seed_atlas: Texture2D
var coins := 120
var wood := 142
var gems := 12
var xp := 0
var estate_points := 1
var level := 1
var selected_crop := "Carrot"
var selected_plot := 0
var plots: Array = []
var inventory: Dictionary = {}
var buildings: Dictionary = {}
var unlocked_areas: Dictionary = {"Home": true}
var status_text := "Добро пожаловать на ферму. Выбери грядку и посади первую культуру."
var ui: Dictionary = {}
var tick_elapsed := 0.0
var profiles: Array = []
var active_profile_id := ""
var app_started := false
var placement_mode := ""
var placement_area := ""
var pending_building_id := ""
var selected_building_id := ""
var selected_seed_preview := "Turnip"
var selected_animal_id := ""
var animal_state: Dictionary = {}
var quest_progress: Dictionary = {}
var claimed_tasks: Array = []
var settings: Dictionary = {"reduce_animations": false, "show_build_grid": true}
var mail_claimed := false
var last_neighbor_gift_at := 0
var last_daily_reward_at := 0
var last_tree_harvest_at := 0

func _ready() -> void:
	Engine.max_fps = 60
	reference_ui_atlas = REFERENCE_UI_ATLAS
	reference_seed_atlas = REFERENCE_SEED_ATLAS
	_load_profile_catalog()
	if active_profile_id != "":
		_start_profile(active_profile_id)
	else:
		_show_profile_lobby()

func _process(delta: float) -> void:
	if not app_started:
		return
	tick_elapsed += delta
	if tick_elapsed < 1.0:
		return
	tick_elapsed = 0.0
	_refresh_clock()

func _show_new_profile_form(parent: Node) -> void:
	_clear_children(parent)
	_label(parent, "Создайте отдельную ферму для другого игрока.", 12)
	var editor := LineEdit.new()
	editor.placeholder_text = "Имя фермера"
	editor.custom_minimum_size.y = 42
	parent.add_child(editor)
	ui["new_profile_edit"] = editor
	_button(parent, "Создать профиль", _create_profile_from_popup)
	_button(parent, "Назад", _open_popup.bind("Profile"))

func _create_profile_from_popup() -> void:
	if not ui.has("new_profile_edit"):
		return
	_create_profile(str(ui["new_profile_edit"].text))

func _create_profile_from_lobby() -> void:
	if not ui.has("new_profile_edit"):
		return
	_create_profile(str(ui["new_profile_edit"].text))

func _show_profile_lobby() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	ui.clear()
	var background := ColorRect.new()
	background.color = Color("#20362e")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 0)
	_skin_panel(panel, Color("#344a38"), Color("#d2a45c"))
	center.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	panel.add_child(body)
	var title := _label(body, "RUST & ROOTS", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#f0c978"))
	var subtitle := _label(body, "ВЫБЕРИТЕ ФЕРМЕРА", 13)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if profiles.is_empty():
		_label(body, "Создайте профиль, чтобы начать свою ферму.", 12)
	else:
		_label(body, "Select an existing farm or create a new independent profile.", 12)
	for entry in profiles:
		var profile_id := str(entry.get("id", ""))
		var profile_name_label := str(entry.get("name", "Farmer"))
		var profile_level := int(entry.get("level", 1))
		var open_button := _button(body, profile_name_label + "  ·  LEVEL " + str(profile_level) + "  ·  OPEN FARM", _start_profile.bind(profile_id))
		open_button.custom_minimum_size.y = 48
	var separator := HSeparator.new()
	body.add_child(separator)
	_label(body, "NEW PLAYER", 13)
	var editor := LineEdit.new()
	editor.placeholder_text = "Имя фермера"
	editor.custom_minimum_size.y = 42
	body.add_child(editor)
	ui["new_profile_edit"] = editor
	var create_button := _button(body, "Create new profile", _create_profile_from_lobby)
	create_button.custom_minimum_size.y = 46

func _create_profile(raw_name: String) -> void:
	var entered := raw_name.strip_edges()
	if entered.length() < 2:
		status_text = "Farmer name must contain at least two characters."
		if app_started:
			_refresh()
		return
	_save_game()
	var new_id := str(Time.get_unix_time_from_system()) + "_" + str(Time.get_ticks_msec())
	var new_name := entered.substr(0, 18)
	var profile_data := _default_profile_data(new_name)
	profiles.append({"id": new_id, "name": new_name, "level": 1, "last_played": int(Time.get_unix_time_from_system())})
	_write_json_file(_profile_save_path(new_id), profile_data)
	active_profile_id = new_id
	_save_profile_catalog()
	_start_profile(new_id)

func _default_profile_data(new_name: String) -> Dictionary:
	var new_plots: Array = []
	for cell_index in range(HOME_START_CELLS.size()):
		var cell: Vector2i = HOME_START_CELLS[cell_index]
		new_plots.append(_new_plot("Home", cell.x, cell.y, cell_index))
	return {
		"profile_name": new_name,
		"coins": 120,
		"xp": 0,
		"estate_points": 1,
		"level": 1,
		"selected_crop": "Carrot",
		"selected_plot": 0,
		"plots": new_plots,
		"inventory": {},
		"buildings": {},
		"unlocked_areas": {"Home": true},
		"wood": 142,
		"gems": 12,
		"animal_state": {"dog_happiness": 70, "cow_ready_at": 0, "hen_ready_at": 0, "waterwheel_last_used": 0, "well_water": 3},
		"quest_progress": {"planted": 0, "harvested": 0, "restored": 0, "produced": 0, "sold": 0},
		"claimed_tasks": [],
		"settings": {"reduce_animations": false, "show_build_grid": true},
		"mail_claimed": false,
		"last_neighbor_gift_at": 0,
		"last_daily_reward_at": 0,
		"last_tree_harvest_at": 0
	}

func _start_profile(profile_id: String) -> void:
	if app_started and active_profile_id != profile_id:
		_save_game()
	if not _profile_exists(profile_id):
		active_profile_id = ""
		_save_profile_catalog()
		_show_profile_lobby()
		return
	active_profile_id = profile_id
	_save_profile_catalog()
	_load_game()
	_reconcile_offline_timers()
	for child in get_children():
		remove_child(child)
		child.queue_free()
	ui.clear()
	_build_ui()
	app_started = true
	_refresh()

func _logout_to_profiles() -> void:
	_save_game()
	active_profile_id = ""
	app_started = false
	_save_profile_catalog()
	_show_profile_lobby()

func _profile_exists(profile_id: String) -> bool:
	for entry in profiles:
		if str(entry.get("id", "")) == profile_id:
			return true
	return false

func _profile_save_path(profile_id: String) -> String:
	return "user://profile_" + profile_id + ".json"

func _load_profile_catalog() -> void:
	profiles.clear()
	active_profile_id = ""
	if FileAccess.file_exists(PROFILE_INDEX_PATH):
		var catalog_file := FileAccess.open(PROFILE_INDEX_PATH, FileAccess.READ)
		if catalog_file != null:
			var parsed: Variant = JSON.parse_string(catalog_file.get_as_text())
			catalog_file.close()
			if parsed is Dictionary:
				var loaded_profiles: Variant = parsed.get("profiles", [])
				if loaded_profiles is Array:
					profiles = loaded_profiles
				active_profile_id = str(parsed.get("active_profile_id", ""))
				if not _profile_exists(active_profile_id):
					active_profile_id = ""
	if profiles.is_empty() and FileAccess.file_exists(SAVE_PATH):
		var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if legacy_file != null:
			var legacy_data: Variant = JSON.parse_string(legacy_file.get_as_text())
			legacy_file.close()
			if legacy_data is Dictionary:
				var migrated_id := "migrated_" + str(Time.get_unix_time_from_system())
				var legacy_name := str(legacy_data.get("profile_name", "Farmer"))
				profiles.append({"id": migrated_id, "name": legacy_name, "level": int(legacy_data.get("level", 1)), "last_played": int(Time.get_unix_time_from_system())})
				_write_json_file(_profile_save_path(migrated_id), legacy_data)
				active_profile_id = migrated_id
				_save_profile_catalog()

func _save_profile_catalog() -> void:
	_write_json_file(PROFILE_INDEX_PATH, {"active_profile_id": active_profile_id, "profiles": profiles})

func _write_json_file(path: String, data: Dictionary) -> void:
	var temp_path := path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file: " + path)
		return
	file.store_string(JSON.stringify(data))
	file.flush()
	file.close()
	var target_absolute := ProjectSettings.globalize_path(path)
	var temp_absolute := ProjectSettings.globalize_path(temp_path)
	var backup_absolute := ProjectSettings.globalize_path(path + ".bak")
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(backup_absolute)
		DirAccess.copy_absolute(target_absolute, backup_absolute)
		DirAccess.remove_absolute(target_absolute)
	var error := DirAccess.rename_absolute(temp_absolute, target_absolute)
	if error != OK:
		push_error("Could not finalize save file: " + path)
		if FileAccess.file_exists(path + ".bak") and not FileAccess.file_exists(path):
			DirAccess.copy_absolute(backup_absolute, target_absolute)

func _reconcile_offline_timers() -> void:
	var now := int(Time.get_unix_time_from_system())
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		var crop_id := str(plot.get("crop", ""))
		if crop_id != "" and int(plot.get("planted_at", 0)) <= 0:
			var duration := int(CROPS.get(crop_id, {"seconds": 120})["seconds"])
			plot["planted_at"] = maxi(0, int(plot.get("ready_at", now)) - duration)
		plots[i] = plot
	# Crop and production deadlines are absolute UNIX timestamps. They mature
	# while the app is closed; no per-second disk writes are required.
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("running", false)) and int(building.get("ready_at", 0)) <= now:
			building["ready_to_collect"] = true
			buildings[building_id] = building
	_save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready() and ui.has("header_panel"):
		call_deferred("_apply_responsive_hud")
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()
	elif what == NOTIFICATION_APPLICATION_RESUMED and app_started:
		_reconcile_offline_timers()
		_refresh_clock()

func _area_cells(area_id: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not AREA_GRID_BOUNDS.has(area_id):
		return result
	var bounds: Rect2i = AREA_GRID_BOUNDS[area_id]
	for row in range(bounds.position.y, bounds.position.y + bounds.size.y):
		for col in range(bounds.position.x, bounds.position.x + bounds.size.x):
			result.append(Vector2i(col, row))
	return result

func _cell_blocked_by_scenery(cell: Vector2i) -> bool:
	var point := Vector2(GRID_ORIGIN.x + float(cell.x - cell.y) * GRID_STEP_X, GRID_ORIGIN.y + float(cell.x + cell.y) * GRID_STEP_Y)
	var blockers := [
		Rect2(70, 145, 560, 420), Rect2(0, 340, 255, 290),
		Rect2(650, 160, 330, 410), Rect2(980, 165, 355, 405),
		Rect2(1345, 300, 245, 330), Rect2(1350, 130, 250, 750),
		Rect2(675, 350, 250, 180), Rect2(480, 450, 250, 180),
		Rect2(870, 450, 250, 180), Rect2(290, 560, 250, 180),
		Rect2(675, 590, 250, 180), Rect2(1060, 585, 250, 180)
	]
	for rect in blockers:
		if rect.has_point(point):
			return true
	return false

func _cell_conflicts(cell: Vector2i, ignore_plot_index: int = -1) -> bool:
	for i in range(plots.size()):
		if i == ignore_plot_index:
			continue
		var plot: Dictionary = plots[i]
		if int(plot.get("cell_x", -99)) < 0 or int(plot.get("cell_y", -99)) < 0:
			continue
		var dx: int = abs(int(plot.get("cell_x", -99)) - cell.x)
		var dy: int = abs(int(plot.get("cell_y", -99)) - cell.y)
		if dx <= 1 and dy <= 1:
			return true
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("backdrop", false)) or int(building.get("cell_x", -99)) < 0 or int(building.get("cell_y", -99)) < 0:
			continue
		var dx: int = abs(int(building.get("cell_x", -99)) - cell.x)
		var dy: int = abs(int(building.get("cell_y", -99)) - cell.y)
		if dx <= 1 and dy <= 1:
			return true
	return false

func _find_free_cell_in_area(area_id: String, ignore_plot_index: int = -1) -> Vector2i:
	var candidates := _area_cells(area_id)
	# Start with the four corners, then fill the remaining cells in a stable
	# checker pattern to keep buildings and garden beds visually separated.
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var bounds: Rect2i = AREA_GRID_BOUNDS[area_id]
		var a_edge := int(a.x == bounds.position.x or a.x == bounds.position.x + bounds.size.x - 1) + int(a.y == bounds.position.y or a.y == bounds.position.y + bounds.size.y - 1)
		var b_edge := int(b.x == bounds.position.x or b.x == bounds.position.x + bounds.size.x - 1) + int(b.y == bounds.position.y or b.y == bounds.position.y + bounds.size.y - 1)
		if a_edge != b_edge:
			return a_edge > b_edge
		return ((a.x + a.y) % 2) < ((b.x + b.y) % 2)
	)
	for cell in candidates:
		if not _cell_conflicts(cell, ignore_plot_index) and not _cell_blocked_by_scenery(cell):
			return cell
	return Vector2i(-1, -1)

func _has_free_construction_cell() -> bool:
	for area in AREAS:
		var area_id := str(area["id"])
		if bool(unlocked_areas.get(area_id, false)) and _find_free_cell_in_area(area_id) != Vector2i(-1, -1):
			return true
	return false

func _begin_bed_placement(area_id: String) -> void:
	var area := _get_area(area_id)
	if area.is_empty() or not bool(unlocked_areas.get(area_id, false)):
		return
	if _beds_in_area(area_id) >= int(area["capacity"]):
		status_text = "This parcel already has all its garden beds."
		_refresh()
		return
	if _find_free_cell_in_area(area_id) == Vector2i(-1, -1):
		status_text = "На этом участке нет свободного места для строительства."
		_refresh()
		return
	placement_mode = "bed"
	placement_area = area_id
	pending_building_id = ""
	_close_popup()
	status_text = "Choose a highlighted empty tile to place the new garden bed."
	_refresh()

func _begin_building_placement(building_id: String) -> void:
	if not RECIPES.has(building_id) or buildings.has(building_id):
		return
	var recipe: Dictionary = RECIPES[building_id]
	var wood_cost := maxi(10, int(ceil(float(recipe["cost"]) / 150.0)))
	if level < int(recipe["level"]) or coins < int(recipe["cost"]) or wood < wood_cost:
		status_text = "Здание пока недоступно: нужен более высокий уровень, монеты и дерево."
		_refresh()
		return
	var candidate_area := ""
	for area in AREAS:
		var area_id := str(area["id"])
		if bool(unlocked_areas.get(area_id, false)) and _find_free_cell_in_area(area_id) != Vector2i(-1, -1):
			candidate_area = area_id
			break
	if candidate_area == "":
		status_text = "Unlock another parcel to place this building."
		_refresh()
		return
	placement_mode = "building"
	placement_area = ""
	pending_building_id = building_id
	_close_popup()
	status_text = "Выбери свободную клетку на открытом участке для постройки: " + _building_title(building_id) + "."
	_refresh()

func _cancel_placement() -> void:
	placement_mode = ""
	placement_area = ""
	pending_building_id = ""
	status_text = "Placement cancelled."
	_refresh()

func _on_cell_pressed(cell: Vector2i, area_id: String) -> void:
	if placement_mode == "" or (placement_mode == "bed" and area_id != placement_area):
		return
	if not bool(unlocked_areas.get(area_id, false)) or _cell_conflicts(cell) or _cell_blocked_by_scenery(cell):
		status_text = "That tile is occupied or contains part of the farm scenery."
		_refresh()
		return
	if placement_mode == "bed":
		_place_bed_at(cell, area_id)
	elif placement_mode == "building":
		_place_building_at(cell, area_id)

func _place_bed_at(cell: Vector2i, area_id: String) -> void:
	var area := _get_area(area_id)
	if area.is_empty() or _beds_in_area(area_id) >= int(area["capacity"]):
		_cancel_placement()
		return
	var price := _bed_cost(area_id)
	if coins < price or wood < 8:
		status_text = "Недостаточно монет или дерева для строительства грядки."
		_cancel_placement()
		return
	coins -= price
	wood -= 8
	plots.append(_new_plot(area_id, cell.x, cell.y, -1))
	selected_plot = plots.size() - 1
	placement_mode = ""
	placement_area = ""
	status_text = "Garden bed placed on your chosen tile."
	_save_game()
	_refresh()

func _place_building_at(cell: Vector2i, area_id: String) -> void:
	if pending_building_id == "" or buildings.has(pending_building_id):
		_cancel_placement()
		return
	var recipe: Dictionary = RECIPES[pending_building_id]
	var wood_cost := maxi(10, int(ceil(float(recipe["cost"]) / 150.0)))
	if coins < int(recipe["cost"]) or wood < wood_cost:
		status_text = "Недостаточно монет или дерева для строительства мастерской."
		_cancel_placement()
		return
	coins -= int(recipe["cost"])
	wood -= wood_cost
	var recipe_list: Array = BUILDING_RECIPES[pending_building_id]
	var first_recipe: Dictionary = recipe_list[0]
	buildings[pending_building_id] = {
		"level": 1, "running": false, "ready_at": 0,
		"cell_x": cell.x, "cell_y": cell.y, "area": area_id,
		"active_recipe_id": str(first_recipe["id"])
	}
	var placed_id := pending_building_id
	placement_mode = ""
	placement_area = ""
	pending_building_id = ""
	selected_building_id = placed_id
	status_text = str(recipe["name"]) + " placed. Tap it to choose what it produces."
	_save_game()
	_open_building_popup(placed_id)
	_refresh()


func _apply_responsive_hud(viewport_width: float = -1.0) -> void:
	if not ui.has("header_identity") or not ui.has("header_stats"):
		return
	var width := viewport_width if viewport_width > 0.0 else get_viewport_rect().size.x
	var micro := width < 760.0
	var compact := width < 1024.0
	var identity_width := 190.0 if not compact else (126.0 if micro else 154.0)
	var avatar_size := 44.0 if not micro else 36.0
	var profile_width := identity_width - avatar_size - 12.0
	var identity: HBoxContainer = ui["header_identity"]
	var avatar: PanelContainer = ui["header_avatar_frame"]
	var avatar_texture: TextureRect = ui["header_avatar_texture"]
	var profile_stack: VBoxContainer = ui["profile_stack"]
	var title: Label = ui["profile_title"]
	identity.custom_minimum_size.x = identity_width
	avatar.custom_minimum_size = Vector2(avatar_size, avatar_size)
	avatar_texture.custom_minimum_size = Vector2(avatar_size - 4.0, avatar_size - 4.0)
	profile_stack.custom_minimum_size.x = profile_width
	ui["xp_bar"].custom_minimum_size.x = profile_width
	title.custom_minimum_size.x = profile_width
	var profile: Button = ui["profile_button"]
	profile.custom_minimum_size.x = profile_width
	var chip_widths: Dictionary
	var label_widths: Dictionary
	if micro:
		chip_widths = {"level": 50.0, "xp": 60.0, "coins": 62.0, "wood": 62.0, "gems": 62.0, "land": 58.0}
		label_widths = {"level": 27.0, "xp": 32.0, "coins": 18.0, "wood": 18.0, "gems": 18.0, "land": 32.0}
	elif compact:
		chip_widths = {"level": 56.0, "xp": 74.0, "coins": 68.0, "wood": 68.0, "gems": 68.0, "land": 66.0}
		label_widths = {"level": 32.0, "xp": 38.0, "coins": 22.0, "wood": 22.0, "gems": 22.0, "land": 38.0}
	else:
		chip_widths = {"level": 64.0, "xp": 88.0, "coins": 88.0, "wood": 88.0, "gems": 88.0, "land": 72.0}
		label_widths = {"level": 38.0, "xp": 42.0, "coins": 24.0, "wood": 24.0, "gems": 24.0, "land": 34.0}
	var chips: Dictionary = ui["stat_chips"]
	var labels: Dictionary = ui["stat_labels"]
	var resource_icons: Dictionary = ui["resource_icons"]
	var add_buttons: Dictionary = ui["resource_add_buttons"]
	for key in chips.keys():
		chips[key].custom_minimum_size.x = float(chip_widths[key])
		labels[key].custom_minimum_size.x = float(label_widths[key])
		labels[key].add_theme_font_size_override("font_size", 8 if micro else 9)
		if resource_icons.has(key):
			var icon_size := 14.0 if micro else (16.0 if compact else 18.0)
			resource_icons[key].custom_minimum_size = Vector2(icon_size, icon_size)
		if add_buttons.has(key):
			add_buttons[key].custom_minimum_size = Vector2(15.0 if micro else 18.0, 20.0 if micro else 22.0)
	var action_size := 26.0 if micro else (32.0 if compact else 36.0)
	for action_button in ui["top_action_buttons"].values():
		action_button.custom_minimum_size = Vector2(action_size, action_size)
	var stats: HBoxContainer = ui["header_stats"]
	stats.add_theme_constant_override("separation", 3 if micro else (4 if compact else 5))
	var actions: HBoxContainer = ui["header_actions"]
	actions.add_theme_constant_override("separation", 2 if micro else 4)
	ui["header_panel"].queue_sort()

func _build_ui() -> void:
	var world := FarmArt.new()
	world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.offset_top = 74
	world.offset_bottom = -76
	world.plot_pressed.connect(_on_plot_pressed)
	world.building_pressed.connect(_on_building_pressed)
	world.cell_pressed.connect(_on_cell_pressed)
	world.entity_pressed.connect(_on_farm_entity_pressed)
	add_child(world)
	ui["farm_art"] = world

	# Top HUD: player identity, level, XP and the four resource counters.
	var header := PanelContainer.new()
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_left = 8
	header.offset_right = -8
	header.offset_top = 6
	header.offset_bottom = 70
	header.custom_minimum_size.y = 58
	header.z_index = 10
	_skin_panel(header, Color("#4b3527"), Color("#d5b777"))
	add_child(header)
	ui["header_panel"] = header
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	header.add_child(header_row)

	var identity := HBoxContainer.new()
	identity.add_theme_constant_override("separation", 7)
	identity.custom_minimum_size.x = 190
	identity.size_flags_horizontal = Control.SIZE_FILL
	ui["header_identity"] = identity
	header_row.add_child(identity)
	var avatar_frame := PanelContainer.new()
	ui["header_avatar_frame"] = avatar_frame
	avatar_frame.custom_minimum_size = Vector2(44, 44)
	avatar_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var avatar_style := StyleBoxFlat.new()
	avatar_style.bg_color = Color("#4b3427")
	avatar_style.border_color = Color("#e5bf78")
	avatar_style.set_border_width_all(2)
	avatar_style.set_corner_radius_all(24)
	avatar_style.content_margin_left = 2
	avatar_style.content_margin_right = 2
	avatar_style.content_margin_top = 2
	avatar_style.content_margin_bottom = 2
	avatar_frame.add_theme_stylebox_override("panel", avatar_style)
	identity.add_child(avatar_frame)
	var avatar := TextureRect.new()
	ui["header_avatar_texture"] = avatar
	avatar.texture = FARMER_AVATAR
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	avatar.custom_minimum_size = Vector2(40, 40)
	avatar_frame.add_child(avatar)
	var profile_stack := VBoxContainer.new()
	profile_stack.custom_minimum_size.x = 134
	profile_stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui["profile_stack"] = profile_stack
	ui["profile_title"] = null
	profile_stack.add_theme_constant_override("separation", 0)
	identity.add_child(profile_stack)
	var title := _label(profile_stack, "RUST & ROOTS", 12)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.clip_text = true
	title.custom_minimum_size = Vector2(134, 16)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title.add_theme_color_override("font_color", Color("#f0cf91"))
	ui["profile_title"] = title
	var profile := _button(profile_stack, profile_name + "  ✎", func(): _open_popup("Profile"))
	profile.custom_minimum_size = Vector2(132, 22)
	profile.add_theme_font_size_override("font_size", 9)
	for profile_state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var profile_style := profile.get_theme_stylebox(profile_state).duplicate() as StyleBoxFlat
		if profile_style != null:
			profile_style.content_margin_top = 1
			profile_style.content_margin_bottom = 1
			profile_style.shadow_size = 0
			profile_style.shadow_offset = Vector2.ZERO
			profile.add_theme_stylebox_override(profile_state, profile_style)
	profile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui["profile_button"] = profile
	var xp_bar := ProgressBar.new()
	xp_bar.min_value = 0
	xp_bar.max_value = _xp_to_next()
	xp_bar.value = xp
	xp_bar.show_percentage = false
	xp_bar.custom_minimum_size = Vector2(132, 6)
	xp_bar.add_theme_stylebox_override("background", _bar_style(Color("#4a382a")))
	xp_bar.add_theme_stylebox_override("fill", _bar_style(Color("#4ba6bd")))
	profile_stack.add_child(xp_bar)
	ui["xp_bar"] = xp_bar

	var stats := HBoxContainer.new()
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_theme_constant_override("separation", 5)
	header_row.add_child(stats)
	ui["header_stats"] = stats
	ui["stat_labels"] = {}
	var stat_chip_widths := {"level": 64.0, "xp": 88.0, "coins": 88.0, "wood": 88.0, "gems": 88.0, "land": 72.0}
	ui["stat_chips"] = {}
	ui["resource_icons"] = {}
	ui["resource_add_buttons"] = {}
	var stat_label_widths := {"level": 38.0, "xp": 42.0, "coins": 24.0, "wood": 24.0, "gems": 24.0, "land": 34.0}
	for stat in [
		{"key": "level", "caption": "УР. " + str(level)},
		{"key": "xp", "caption": "XP " + str(xp) + "/" + str(_xp_to_next())},
		{"key": "coins", "caption": str(coins), "icon": "coin"},
		{"key": "wood", "caption": str(wood), "icon": "wood"},
		{"key": "gems", "caption": str(gems), "icon": "gem"},
		{"key": "land", "caption": "✦ " + str(estate_points)}
	]:
		var stat_key := str(stat["key"])
		var chip := PanelContainer.new()
		chip.custom_minimum_size = Vector2(float(stat_chip_widths[stat_key]), 42)
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var chip_style := StyleBoxFlat.new()
		chip_style.bg_color = Color("#496347")
		chip_style.border_color = Color("#bc925a")
		chip_style.set_border_width_all(1)
		chip_style.set_corner_radius_all(8)
		chip_style.content_margin_left = 5
		chip_style.content_margin_right = 5
		chip_style.content_margin_top = 2
		chip_style.content_margin_bottom = 2
		chip.add_theme_stylebox_override("panel", chip_style)
		stats.add_child(chip)
		ui["stat_chips"][stat_key] = chip
		var chip_row := HBoxContainer.new()
		chip_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip_row.add_theme_constant_override("separation", 3)
		chip.add_child(chip_row)
		if stat.has("icon"):
			var resource_icon := TextureRect.new()
			resource_icon.texture = _reference_ui_icon(str(stat["icon"]))
			resource_icon.custom_minimum_size = Vector2(18, 18)
			resource_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			resource_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			resource_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chip_row.add_child(resource_icon)
			ui["resource_icons"][stat_key] = resource_icon
		var chip_label := _label(chip_row, str(stat["caption"]), 9)
		chip_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		chip_label.clip_text = true
		chip_label.custom_minimum_size.x = float(stat_label_widths[stat_key])
		chip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chip_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chip_label.add_theme_color_override("font_color", Color("#f7e7ca"))
		ui["stat_labels"][stat_key] = chip_label
		if stat_key in ["coins", "wood", "gems"]:
			var add_button := _button(chip_row, "+", _open_popup.bind("ResourceShop"))
			add_button.custom_minimum_size = Vector2(18, 22)
			add_button.add_theme_font_size_override("font_size", 9)
			ui["resource_add_buttons"][stat_key] = add_button

	var top_actions := HBoxContainer.new()
	top_actions.add_theme_constant_override("separation", 4)
	header_row.add_child(top_actions)
	ui["header_actions"] = top_actions
	ui["top_action_buttons"] = {}
	for action in [
		{"icon": "mail", "popup": "Mail"},
		{"icon": "friends", "popup": "Neighbors"},
		{"icon": "settings", "popup": "Settings"}
	]:
		var action_button := _button(top_actions, "", _open_popup.bind(str(action["popup"])))
		_set_button_icon(action_button, str(action["icon"]))
		action_button.custom_minimum_size = Vector2(36, 36)
		action_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ui["top_action_buttons"][str(action["popup"])] = action_button
	_apply_responsive_hud()

	# Left rail from the reference: tasks, map and achievements.
	var left_rail := PanelContainer.new()
	left_rail.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	left_rail.offset_left = 8
	left_rail.offset_right = 86
	left_rail.offset_top = -132
	left_rail.offset_bottom = 132
	left_rail.z_index = 11
	_skin_panel(left_rail, Color("#4a3427"), Color("#d2b273"))
	add_child(left_rail)
	var left_stack := VBoxContainer.new()
	ui["left_rail_buttons"] = {}
	left_stack.add_theme_constant_override("separation", 7)
	left_rail.add_child(left_stack)
	for action in [
		{"icon": "tasks", "caption": "ЗАДАНИЯ", "popup": "Quests"},
		{"icon": "map", "caption": "КАРТА", "popup": "Map"},
		{"icon": "trophy", "caption": "ДОСТИЖЕНИЯ", "popup": "Achievements"}
	]:
		var action_button := _button(left_stack, str(action["caption"]), _open_popup.bind(str(action["popup"])))
		_set_button_icon(action_button, str(action["icon"]))
		action_button.custom_minimum_size = Vector2(62, 74)
		action_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		action_button.add_theme_font_size_override("font_size", 9)
		ui["left_rail_buttons"][str(action["popup"])] = action_button

	# Bottom wood-and-leather action bar.
	var toolbar := PanelContainer.new()
	toolbar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	toolbar.offset_left = 8
	toolbar.offset_right = -8
	toolbar.offset_top = -68
	toolbar.offset_bottom = -6
	toolbar.z_index = 10
	_skin_panel(toolbar, Color("#4a3427"), Color("#d5b777"))
	add_child(toolbar)
	var toolbar_row := HBoxContainer.new()
	toolbar_row.add_theme_constant_override("separation", 7)
	toolbar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	toolbar.add_child(toolbar_row)
	ui["toolbar_buttons"] = {}
	for item in [
		{"id": "Build", "caption": "СТРОИТЬ", "icon": "build", "popup": "Build"},
		{"id": "Inventory", "caption": "ИНВЕНТАРЬ", "icon": "inventory", "popup": "Склад"},
		{"id": "Recipes", "caption": "РЕЦЕПТЫ", "icon": "recipes", "popup": "Recipes"},
		{"id": "Market", "caption": "РЫНОК", "icon": "market", "popup": "Рынок"},
		{"id": "Profile", "caption": "ПРОФИЛЬ", "icon": "profile", "popup": "Profile"}
	]:
		var nav_button := _button(toolbar_row, str(item["caption"]), _open_popup.bind(str(item["popup"])))
		_set_button_icon(nav_button, str(item["icon"]))
		nav_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_button.custom_minimum_size.y = 57
		nav_button.add_theme_font_size_override("font_size", 9)
		ui["toolbar_buttons"][str(item["id"])] = nav_button

	var camera_controls := VBoxContainer.new()
	camera_controls.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	camera_controls.offset_left = -55
	camera_controls.offset_right = -8
	camera_controls.offset_top = -78
	camera_controls.offset_bottom = 34
	camera_controls.z_index = 12
	camera_controls.add_theme_constant_override("separation", 5)
	add_child(camera_controls)
	ui["camera_buttons"] = {}
	for item in [
		{"icon": "camera_plus", "action": func(): ui["farm_art"].zoom_by(1.12)},
		{"icon": "camera_minus", "action": func(): ui["farm_art"].zoom_by(0.89)},
		{"icon": "camera_pan", "action": func(): ui["farm_art"].center_camera()}
	]:
		var camera_button := _button(camera_controls, "", item["action"])
		_set_button_icon(camera_button, str(item["icon"]))
		camera_button.custom_minimum_size = Vector2(42, 38)
		ui["camera_buttons"][str(item["icon"])] = camera_button

	ui["cancel_placement"] = _button(self, "ОТМЕНИТЬ РАЗМЕЩЕНИЕ", _cancel_placement)
	ui["cancel_placement"].set_anchors_preset(Control.PRESET_TOP_LEFT)
	ui["cancel_placement"].offset_left = 98
	ui["cancel_placement"].offset_top = 74
	ui["cancel_placement"].offset_right = 258
	ui["cancel_placement"].offset_bottom = 112
	ui["cancel_placement"].z_index = 16
	ui["cancel_placement"].visible = false

	ui["status"] = _label(self, "", 11)
	ui["status"].set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ui["status"].offset_left = 92
	ui["status"].offset_right = -92
	ui["status"].offset_top = -91
	ui["status"].offset_bottom = -72
	ui["status"].z_index = 12
	ui["status"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui["status"].add_theme_color_override("font_color", Color("#fff0bf"))

	var popup := PanelContainer.new()
	popup.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	popup.offset_left = -452
	popup.offset_right = -88
	popup.offset_top = -250
	popup.offset_bottom = 250
	popup.custom_minimum_size = Vector2(364, 500)
	popup.z_index = 30
	_skin_panel(popup, Color("#57402d"), Color("#e2c47e"))
	popup.visible = false
	add_child(popup)
	ui["popup_panel"] = popup
	var popup_body := VBoxContainer.new()
	popup_body.add_theme_constant_override("separation", 7)
	popup.add_child(popup_body)
	ui["popup_body"] = popup_body
	ui["popup_kind"] = ""
	ui["building_status_labels"] = {}
	ui["building_recipe_selection"] = ""
	_refresh_farm()
	if not plots.is_empty():
		_open_seed_picker()

func _open_popup(kind: String) -> void:
	if not ui.has("popup_panel"):
		return
	ui["popup_kind"] = kind
	ui["popup_panel"].visible = true
	if ui.has("farm_art"):
		ui["farm_art"].offset_right = -380
		ui["farm_art"].call_deferred("center_camera")
	var body: VBoxContainer = ui["popup_body"]
	_clear_children(body)
	var heading := HBoxContainer.new()
	body.add_child(heading)
	var title_text: String = str({
		"Plot": "Грядка",
		"Seeds": "Выбор семян",
		"Land": "Карта участков",
		"Map": "Карта участков",
		"Build": "Строительство",
		"Workshops": "Мастерские",
		"Building": _building_title(selected_building_id),
		"RestoreBuilding": "Восстановить: " + _building_title(selected_building_id),
		"Склад": "Инвентарь фермы",
		"Рынок": "Рынок",
		"Profile": "Профиль игрока",
		"Recipes": "Книга рецептов",
		"Quests": "Задания",
		"Achievements": "Достижения",
		"Mail": "Почта",
		"Neighbors": "Соседи",
		"Settings": "Настройки",
		"Animal": selected_animal_id,
		"Waterwheel": "Водяное колесо", "Well": "Колодец",
		"Orchard": "Сад",
		"ResourceShop": "Обмен ресурсов"
	}.get(kind, kind))
	var title := _label(heading, title_text, 16)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#f4d49d"))
	_button(heading, "×", _close_popup)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 276
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	scroll.add_child(content)

	match kind:
		"Seeds":
			_build_seed_list(content)
		"Plot":
			_build_plot_details(content)
		"Land", "Map":
			ui["land_list"] = content
			_refresh_land()
		"Build":
			ui["build_list"] = content
			_refresh_build_menu()
		"Workshops":
			ui["workshop_list"] = content
			_refresh_workshops()
		"Building":
			_build_building_menu(content, selected_building_id)
		"RestoreBuilding":
			_build_restore_building_panel(content, selected_building_id)
		"Склад":
			ui["storage_list"] = content
			_refresh_storage()
		"Рынок":
			ui["market_list"] = content
			_refresh_market()
		"Profile":
			_build_profile_panel(content)
		"Recipes":
			_build_recipes_panel(content)
		"Quests":
			_build_quests_panel(content)
		"Achievements":
			_build_achievements_panel(content)
		"Mail":
			_build_mail_panel(content)
		"Neighbors":
			_build_neighbors_panel(content)
		"Settings":
			_build_settings_panel(content)
		"Animal":
			_build_animal_panel(content)
		"Waterwheel":
			_build_waterwheel_panel(content)
		"Well":
			_build_well_panel(content)
		"Orchard":
			_build_orchard_panel(content)
		"ResourceShop":
			_build_resource_shop_panel(content)

	var panel: PanelContainer = ui["popup_panel"]
	if kind == "Seeds":
		_skin_panel(panel, Color("#846044"), Color("#edc77d"))
	else:
		_skin_panel(panel, Color("#57402d"), Color("#e2c47e"))
	panel.scale = Vector2(0.96, 0.96)
	panel.modulate.a = 0.0
	panel.pivot_offset = panel.size * 0.5
	var popup_tween := create_tween()
	popup_tween.set_parallel(true)
	popup_tween.tween_property(panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	popup_tween.tween_property(panel, "modulate:a", 1.0, 0.16)

func _build_profile_panel(content: VBoxContainer) -> void:
	_label(content, "Фермер: " + profile_name + " · уровень " + str(level), 12)
	var editor := LineEdit.new()
	editor.placeholder_text = "Имя фермера"
	editor.text = profile_name
	content.add_child(editor)
	ui["profile_edit"] = editor
	_button(content, "СОХРАНИТЬ ИМЯ", _set_profile_name)
	_button(content, "ЕЖЕДНЕВНЫЙ ПОДАРОК", _claim_daily_reward)
	_button(content, "СОЗДАТЬ ЕЩЁ ПРОФИЛЬ", _show_new_profile_form.bind(content))
	_button(content, "ВЫЙТИ К ВЫБОРУ ПРОФИЛЯ", _logout_to_profiles)
	_label(content, "ДРУГИЕ ПРОФИЛИ", 12)
	for entry in profiles:
		var profile_id := str(entry.get("id", ""))
		if profile_id == active_profile_id:
			continue
		var profile_button := _button(content, str(entry.get("name", "Farmer")) + " · уровень " + str(entry.get("level", 1)), _start_profile.bind(profile_id))
		profile_button.custom_minimum_size.y = 38

func _build_restore_building_panel(content: VBoxContainer, building_id: String) -> void:
	if buildings.has(building_id):
		_build_building_menu(content, building_id)
		return
	var recipe: Dictionary = RECIPES[building_id]
	var wood_cost := maxi(8, int(ceil(float(recipe["cost"]) / 100.0)))
	_label(content, "Эта старая мастерская — часть фермы, но её оборудование требует ремонта. Восстанови здание, чтобы открыть рецепты производства.", 11)
	_label(content, "Требуемый уровень: " + str(recipe["level"]), 12)
	_label(content, "Восстановление стоит " + str(recipe["cost"]) + " монет и " + str(wood_cost) + " дерева.", 12)
	var restore := _button(content, "ВОССТАНОВИТЬ " + _building_title(building_id).to_upper(), _restore_static_building.bind(building_id))
	restore.custom_minimum_size.y = 44
	restore.disabled = level < int(recipe["level"]) or coins < int(recipe["cost"]) or wood < wood_cost

func _build_resource_shop_panel(content: VBoxContainer) -> void:
	_label(content, "Exchange farm resources. These are in-game trades, not real-money purchases.", 10)
	var coins_to_wood := _button(content, "100 МОНЕТ  →  10 ДЕРЕВА", _exchange_coins_for_wood)
	coins_to_wood.disabled = coins < 100
	var coins_to_gems := _button(content, "500 МОНЕТ  →  2 КРИСТАЛЛА", _exchange_coins_for_gems)
	coins_to_gems.disabled = coins < 500
	var wood_to_coins := _button(content, "20 ДЕРЕВА  →  60 МОНЕТ", _exchange_wood_for_coins)
	wood_to_coins.disabled = wood < 20
	var speed_up := _button(content, "2 GEMS  →  SPEED UP SELECTED CROP OR WORKSHOP", _gem_speed_up)
	speed_up.disabled = gems < 2 or not _has_selected_timer_to_speed_up()
	_label(content, "Баланс: " + str(coins) + " монет · " + str(wood) + " дерева · " + str(gems) + " кристаллов", 10)

func _exchange_coins_for_wood() -> void:
	if coins < 100:
		return
	coins -= 100
	wood += 10
	status_text = "Обменяно: 100 монет на 10 дерева."
	_save_game()
	_refresh()

func _exchange_coins_for_gems() -> void:
	if coins < 500:
		return
	coins -= 500
	gems += 2
	status_text = "Обменяно: 500 монет на 2 кристалла."
	_save_game()
	_refresh()

func _has_selected_timer_to_speed_up() -> bool:
	if selected_plot >= 0 and selected_plot < plots.size():
		var plot: Dictionary = plots[selected_plot]
		if str(plot.get("crop", "")) != "" and int(plot.get("ready_at", 0)) > int(Time.get_unix_time_from_system()):
			return true
	if selected_building_id != "" and buildings.has(selected_building_id):
		var building: Dictionary = buildings[selected_building_id]
		if bool(building.get("running", false)) and int(building.get("ready_at", 0)) > int(Time.get_unix_time_from_system()):
			return true
	return false

func _gem_speed_up() -> void:
	if gems < 2 or not _has_selected_timer_to_speed_up():
		return
	var now := int(Time.get_unix_time_from_system())
	if selected_plot >= 0 and selected_plot < plots.size():
		var plot: Dictionary = plots[selected_plot]
		if str(plot.get("crop", "")) != "" and int(plot.get("ready_at", 0)) > now:
			plot["ready_at"] = maxi(now + 1, int(plot["ready_at"]) - 300)
			plots[selected_plot] = plot
			gems -= 2
			status_text = "Spent 2 gems to speed up the selected crop by five minutes."
			_save_game()
			_refresh()
			return
	if selected_building_id != "" and buildings.has(selected_building_id):
		var building: Dictionary = buildings[selected_building_id]
		if bool(building.get("running", false)) and int(building.get("ready_at", 0)) > now:
			building["ready_at"] = maxi(now + 1, int(building["ready_at"]) - 300)
			buildings[selected_building_id] = building
			gems -= 2
			status_text = "Spent 2 gems to speed up production by five minutes."
			_save_game()
			_refresh()

func _exchange_wood_for_coins() -> void:
	if wood < 20:
		return
	wood -= 20
	coins += 60
	status_text = "Обменяно: 20 дерева на 60 монет."
	_save_game()
	_refresh()

func _build_quests_panel(content: VBoxContainer) -> void:
	_label(content, "Выполняй фермерские задания, чтобы получать монеты, материалы и опыт.", 11)
	for task in TASKS:
		var task_id := str(task["id"])
		var key := str(task["key"])
		var progress := mini(int(task["target"]), int(quest_progress.get(key, 0)))
		var card := PanelContainer.new()
		_skin_panel(card, Color("#795538"), Color("#c49a60"))
		content.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 4)
		card.add_child(body)
		var heading := _label(body, str(task["title"]), 13)
		heading.add_theme_color_override("font_color", Color("#f6d59a"))
		_label(body, str(task["description"]), 10)
		_label(body, str(progress) + " / " + str(task["target"]) + "  ·  Награда: " + str(task["coins"]) + " монет, " + str(task["wood"]) + " дерева, " + str(task["xp"]) + " XP", 10)
		var progress_bar := ProgressBar.new()
		progress_bar.min_value = 0
		progress_bar.max_value = int(task["target"])
		progress_bar.value = progress
		progress_bar.show_percentage = false
		progress_bar.custom_minimum_size.y = 9
		body.add_child(progress_bar)
		var claim := _button(body, "ЗАБРАТЬ НАГРАДУ" if not claimed_tasks.has(task_id) else "НАГРАДА ПОЛУЧЕНА", _claim_task.bind(task_id))
		claim.disabled = claimed_tasks.has(task_id) or progress < int(task["target"])

func _build_achievements_panel(content: VBoxContainer) -> void:
	_label(content, "Достижения открываются по мере развития фермы. Прогресс обновляется автоматически.", 11)
	var milestones := [
		{"title": "Первый урожай", "key": "harvested", "target": 1, "reward": "Собран первый урожай."},
		{"title": "Опытный садовод", "key": "harvested", "target": 10, "reward": "Собрано десять культур."},
		{"title": "Мастер огорода", "key": "harvested", "target": 50, "reward": "Собрано пятьдесят культур."},
		{"title": "Реставратор", "key": "restored", "target": 1, "reward": "Восстановлено производственное здание."},
		{"title": "Ремесленник", "key": "produced", "target": 10, "reward": "Забрано десять готовых товаров."},
		{"title": "Постоянный покупатель рынка", "key": "sold", "target": 25, "reward": "Продано двадцать пять товаров."}
	]
	for item in milestones:
		var progress := mini(int(item["target"]), int(quest_progress.get(str(item["key"]), 0)))
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		content.add_child(line)
		var info := _label(line, str(item["title"]) + "  ·  " + str(progress) + "/" + str(item["target"]), 12)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var status := _label(line, "★" if progress >= int(item["target"]) else "…", 16)
		status.add_theme_color_override("font_color", Color("#eac77f") if progress >= int(item["target"]) else Color("#a9987a"))
		_label(content, str(item["reward"]), 9)

func _build_mail_panel(content: VBoxContainer) -> void:
	_label(content, "Здесь появляются письма жителей и новости фермы.", 11)
	var card := PanelContainer.new()
	_skin_panel(card, Color("#795538"), Color("#c49a60"))
	content.add_child(card)
	var body := VBoxContainer.new()
	card.add_child(body)
	_label(body, "Привет от старых соседей", 13)
	_label(body, "Мы рады новому хозяину фермы. Начни с грядок — и старые мастерские постепенно оживут.", 10)
	var claim := _button(body, "ПОЛУЧИТЬ 35 МОНЕТ + 10 ДЕРЕВА" if not mail_claimed else "НАГРАДА ЗА ПИСЬМО ПОЛУЧЕНА", _claim_mail_reward)
	claim.disabled = mail_claimed

func _build_neighbors_panel(content: VBoxContainer) -> void:
	_label(content, "Соседи — жители окрестной деревни. Они приносят небольшие подарки. Игра работает офлайн и не имитирует сетевой мультиплеер.", 10)
	for person in [
		{"name": "Mara", "role": "Хранитель сада", "gift": "Совет по выращиванию фруктов"},
		{"name": "Tomas", "role": "Мельник", "gift": "Несколько запасных досок"},
		{"name": "Lina", "role": "Пекарь", "gift": "Совет о деревенском рынке"}
	]:
		var row := PanelContainer.new()
		_skin_panel(row, Color("#795538"), Color("#c49a60"))
		content.add_child(row)
		var stack := VBoxContainer.new()
		row.add_child(stack)
		_label(stack, str(person["name"]) + " · " + str(person["role"]), 12)
		_label(stack, str(person["gift"]), 10)
	_button(content, "ПРИНЯТЬ ПОДАРОК · 25 МОНЕТ + 5 ДЕРЕВА", _claim_neighbor_gift).disabled = int(Time.get_unix_time_from_system()) - last_neighbor_gift_at < 86400

func _build_settings_panel(content: VBoxContainer) -> void:
	_label(content, "Настройки отображения и удобства игры.", 11)
	var reduced := CheckButton.new()
	reduced.text = "Уменьшить количество фоновых анимаций"
	reduced.button_pressed = bool(settings.get("reduce_animations", false))
	reduced.toggled.connect(func(value: bool): _set_setting("reduce_animations", value))
	content.add_child(reduced)
	var grid := CheckButton.new()
	grid.text = "Показывать сетку при строительстве"
	grid.button_pressed = bool(settings.get("show_build_grid", true))
	grid.toggled.connect(func(value: bool): _set_setting("show_build_grid", value))
	content.add_child(grid)
	_button(content, "СОХРАНИТЬ ФЕРМУ", _save_and_confirm)

func _build_animal_panel(content: VBoxContainer) -> void:
	var remaining: int = 0
	match selected_animal_id:
		"Dog":
			var happiness := int(animal_state.get("dog_happiness", 70))
			_label(content, "Рекс · пёс фермы", 14)
			_label(content, "Настроение: " + str(happiness) + " / 100. Погладьте Рекса или угостите морковью.", 11)
			_button(content, "ПОГЛАДИТЬ РЕКСА", _care_for_animal.bind("pet"))
			var feed := _button(content, "ДАТЬ 1 МОРКОВЬ", _care_for_animal.bind("feed"))
			feed.disabled = int(inventory.get("Carrot", 0)) <= 0
		"Cow":
			_label(content, "Корова · даёт молоко для продажи.", 12)
			remaining = maxi(0, int(animal_state.get("cow_ready_at", 0)) - int(Time.get_unix_time_from_system()))
			_button(content, "СОБРАТЬ МОЛОКО" if remaining == 0 else "МОЛОКО ЧЕРЕЗ " + _format_time(remaining), _care_for_animal.bind("collect")).disabled = remaining > 0
		"Chicken":
			_label(content, "Куры несут по два яйца за цикл.", 12)
			remaining = maxi(0, int(animal_state.get("hen_ready_at", 0)) - int(Time.get_unix_time_from_system()))
			_button(content, "СОБРАТЬ 2 ЯЙЦА" if remaining == 0 else "ЯЙЦА ЧЕРЕЗ " + _format_time(remaining), _care_for_animal.bind("collect")).disabled = remaining > 0

func _build_waterwheel_panel(content: VBoxContainer) -> void:
	_label(content, "Река вращает старое колесо. Его каналы поливают грядки и ускоряют рост культур.", 11)
	var remaining := maxi(0, 600 - (int(Time.get_unix_time_from_system()) - int(animal_state.get("waterwheel_last_used", 0))))
	var button := _button(content, "ПОЛИТЬ ВСЕ РАСТУЩИЕ ГРЯДКИ" if remaining == 0 else "КОЛЕСО ЗАРЯДИТСЯ ЧЕРЕЗ " + _format_time(remaining), _use_waterwheel)
	button.disabled = remaining > 0

func _build_well_panel(content: VBoxContainer) -> void:
	_label(content, "Колодец хранит небольшой запас чистой воды. Полей выбранную грядку, чтобы ускорить её рост на одну минуту.", 11)
	var now := int(Time.get_unix_time_from_system())
	var charges := int(animal_state.get("well_water", 3))
	_label(content, "Запас воды: " + str(charges) + " / 3", 12)
	var ready := false
	if selected_plot >= 0 and selected_plot < plots.size():
		var plot: Dictionary = plots[selected_plot]
		ready = str(plot.get("crop", "")) != "" and int(plot.get("ready_at", 0)) > now
	var water_button := _button(content, "ПОЛИТЬ ВЫБРАННУЮ ГРЯДКУ", _use_well_water)
	water_button.disabled = charges <= 0 or not ready
	var refill_wait := maxi(0, int(animal_state.get("well_refill_ready_at", 0)) - now)
	var refill_label := "ПОПОЛНИТЬ ЗАПАС ВОДЫ" if refill_wait == 0 else "НОВАЯ ВОДА ЧЕРЕЗ " + _format_time(refill_wait)
	var refill := _button(content, refill_label, _refill_well)
	refill.disabled = charges >= 3 or refill_wait > 0

func _use_well_water() -> void:
	if selected_plot < 0 or selected_plot >= plots.size():
		return
	var plot: Dictionary = plots[selected_plot]
	if int(animal_state.get("well_water", 3)) <= 0 or str(plot.get("crop", "")) == "":
		status_text = "В колодце нет воды или грядка пуста."
		_refresh()
		return
	var now := int(Time.get_unix_time_from_system())
	var remaining := int(plot.get("ready_at", 0))
	if remaining <= now:
		status_text = "Урожай уже созрел — собери его."
		_refresh()
		return
	plot["ready_at"] = maxi(now + 1, remaining - 60)
	plots[selected_plot] = plot
	animal_state["well_water"] = int(animal_state.get("well_water", 3)) - 1
	status_text = "Грядка полита. До урожая осталось на одну минуту меньше."
	_save_game()
	_refresh()

func _refill_well() -> void:
	var now := int(Time.get_unix_time_from_system())
	var charges := int(animal_state.get("well_water", 3))
	var ready_at := int(animal_state.get("well_refill_ready_at", 0))
	if charges >= 3:
		status_text = "Ведро уже наполнено."
		_refresh()
		return
	if ready_at > now:
		status_text = "Новый запас воды будет готов через " + _format_time(ready_at - now) + "."
		_refresh()
		return
	animal_state["well_water"] = 3
	animal_state["well_refill_ready_at"] = now + 600
	status_text = "Колодец наполнен. Следующее пополнение через десять минут."
	_save_game()
	_refresh()

func _build_orchard_panel(content: VBoxContainer) -> void:
	_label(content, "Фруктовые деревья растут независимо от грядок. Возвращайтесь за яблоками после завершения цикла.", 11)
	var remaining := maxi(0, 900 - (int(Time.get_unix_time_from_system()) - last_tree_harvest_at))
	var button := _button(content, "СОБРАТЬ 3 ЯБЛОКА" if remaining == 0 else "ЯБЛОКИ ЧЕРЕЗ " + _format_time(remaining), _harvest_orchard_tree)
	button.disabled = remaining > 0

func _build_recipes_panel(content: VBoxContainer) -> void:
	_label(content, "Рецепты сгруппированы по мастерским. Восстанови или построй здание, затем нажми на него на ферме, чтобы запустить производство.", 10)
	for building_id in BUILDING_RECIPES.keys():
		var group := PanelContainer.new()
		_skin_panel(group, Color("#795538"), Color("#c49a60"))
		content.add_child(group)
		var stack := VBoxContainer.new()
		group.add_child(stack)
		_label(stack, _building_title(str(building_id)), 13)
		for recipe in BUILDING_RECIPES[building_id]:
			_label(stack, _product_name(str(recipe["product"])) + "  ·  " + _format_inputs(recipe["inputs"]) + "  →  " + _product_name(str(recipe["product"])) + "  ·  " + _format_time(int(recipe["seconds"])), 10)

func _set_setting(key: String, value: bool) -> void:
	settings[key] = value
	_save_game()
	_refresh_farm()

func _save_and_confirm() -> void:
	_save_game()
	status_text = "Farm progress saved."
	_refresh()


func _open_building_popup(building_id: String) -> void:
	selected_building_id = building_id
	_open_popup("Building")

func _building_title(building_id: String) -> String:
	return str(BUILDING_DISPLAY_NAMES.get(building_id, RECIPES.get(building_id, {}).get("name", "Мастерская")))

func _product_name(product_id: String) -> String:
	return str(PRODUCT_NAMES.get(product_id, product_id))

func _item_name(item_id: String) -> String:
	if CROPS.has(item_id):
		return _crop_name(item_id)
	return _product_name(item_id)

func _crop_name(crop_id: String) -> String:
	return str(CROP_DISPLAY_NAMES.get(crop_id, crop_id))

func _close_popup() -> void:
	if ui.has("popup_panel"):
		ui["popup_panel"].visible = false
		ui["popup_kind"] = ""
	if ui.has("farm_art"):
		ui["farm_art"].offset_right = -8
		ui["farm_art"].call_deferred("center_camera")


func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	return style

func _label(parent: Node, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f1e8d1"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _reference_ui_icon(icon_id: String) -> AtlasTexture:
	var index := int(REFERENCE_UI_ICON_INDEX.get(icon_id, -1))
	var texture := AtlasTexture.new()
	texture.atlas = REFERENCE_UI_ATLAS
	if index < 0:
		texture.region = Rect2(0, 0, 1, 1)
	else:
		texture.region = Rect2(float(index % 6) * 200.0, float(floori(float(index) / 6.0)) * 200.0, 200.0, 200.0)
	return texture

func _reference_seed_icon(crop_id: String) -> AtlasTexture:
	var index := int(REFERENCE_SEED_ICON_INDEX.get(crop_id, -1))
	var texture := AtlasTexture.new()
	texture.atlas = REFERENCE_SEED_ATLAS
	if index < 0:
		texture.region = Rect2(0, 0, 1, 1)
	else:
		texture.region = Rect2(float(index) * 120.0, 0.0, 120.0, 128.0)
	return texture

func _seed_icon_texture(crop_id: String) -> Texture2D:
	if REFERENCE_SEED_ICON_INDEX.has(crop_id):
		return _reference_seed_icon(crop_id)
	return _make_crop_preview(crop_id, 2)

func _set_button_icon(button: Button, icon_id: String) -> void:
	button.icon = _reference_ui_icon(icon_id)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_theme_constant_override("h_separation", 2)

func _button(parent: Node, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 38
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("#f7efd9"))
	button.add_theme_color_override("font_hover_color", Color("#fff7df"))
	button.add_theme_color_override("font_pressed_color", Color("#f4d59a"))
	button.add_theme_color_override("font_disabled_color", Color("#a4a28f"))
	button.add_theme_color_override("font_shadow_color", Color(0.05, 0.08, 0.06, 0.55))
	button.add_theme_constant_override("shadow_offset_x", 0)
	button.add_theme_constant_override("shadow_offset_y", 1)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#765035")
	normal.border_color = Color("#d8b877")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 5
	normal.content_margin_bottom = 5
	normal.shadow_color = Color(0.04, 0.07, 0.05, 0.35)
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(0, 2)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#936b43")
	hover.border_color = Color("#f4dfa0")
	hover.shadow_size = 6
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#513725")
	pressed.border_color = Color("#9b7849")
	pressed.shadow_size = 1
	pressed.shadow_offset = Vector2(0, 1)
	button.add_theme_stylebox_override("pressed", pressed)
	var focus := normal.duplicate()
	focus.border_color = Color("#f4d48c")
	focus.set_border_width_all(3)
	button.add_theme_stylebox_override("focus", focus)
	var disabled := normal.duplicate()
	disabled.bg_color = Color("#435445")
	disabled.border_color = Color("#6b725e")
	disabled.shadow_size = 0
	button.add_theme_stylebox_override("disabled", disabled)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _accent_action_button(button: Button) -> void:
	# Главные игровые действия выделены фермерским зелёным, как кнопка посадки на референсе.
	for state_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		var source := button.get_theme_stylebox(state_name)
		if source == null:
			continue
		var style := source.duplicate() as StyleBoxFlat
		if style == null:
			continue
		match state_name:
			"normal":
				style.bg_color = Color("#55763f")
				style.border_color = Color("#e2c37b")
			"hover":
				style.bg_color = Color("#6c904d")
				style.border_color = Color("#f4dfa0")
			"pressed":
				style.bg_color = Color("#3e5c34")
				style.border_color = Color("#c29a60")
			"disabled":
				style.bg_color = Color("#77725a")
		button.add_theme_stylebox_override(state_name, style)

func _skin_panel(panel: PanelContainer, fill: Color, edge: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(3)
	style.set_corner_radius_all(13)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	style.shadow_color = Color(0.05, 0.09, 0.06, 0.4)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 4)
	panel.add_theme_stylebox_override("panel", style)

func _select_crop(crop_id: String) -> void:
	_preview_seed(crop_id)

func _on_plot_pressed(index: int) -> void:
	if index < 0 or index >= plots.size():
		return
	selected_plot = index
	_save_game()
	var plot: Dictionary = plots[index]
	if str(plot.get("crop", "")) == "":
		status_text = "Выбрана пустая грядка. Можно посадить выбранные семена или открыть каталог."
	else:
		status_text = "Выбрана грядка: " + _crop_name(str(plot.get("crop", ""))) + "."
	_open_popup("Plot")
	_refresh()

func _open_seed_picker() -> void:
	if plots.is_empty():
		status_text = "Сначала постройте грядку."
		_refresh()
		return
	if selected_plot < 0 or selected_plot >= plots.size() or str(plots[selected_plot].get("crop", "")) != "":
		var empty_index := -1
		for i in range(plots.size()):
			if str(plots[i].get("crop", "")) == "":
				empty_index = i
				break
		if empty_index < 0:
			status_text = "Свободных грядок нет. Соберите созревший урожай."
			_refresh()
			return
		selected_plot = empty_index
		_save_game()
	_open_popup("Seeds")
	_refresh()

func _on_building_pressed(building_id: String) -> void:
	if not RECIPES.has(building_id):
		return
	selected_building_id = building_id
	if not buildings.has(building_id):
		status_text = "Эта старая мастерская ждёт восстановления."
		_open_popup("RestoreBuilding")
		return
	status_text = "Choose a recipe for the " + _building_title(building_id) + "."
	_open_building_popup(building_id)
	_refresh()

func _on_farm_entity_pressed(entity_id: String) -> void:
	match entity_id:
		"Farmhouse", "Farmer":
			_open_popup("Profile")
		"Barn":
			_open_popup("Склад")
		"Dog", "Cow", "Chicken":
			selected_animal_id = entity_id
			_open_popup("Animal")
		"Waterwheel":
			_open_popup("Waterwheel")
		"Well":
			_open_popup("Well")
		"Tree":
			_open_popup("Orchard")
	_refresh()

func _restore_static_building(building_id: String) -> void:
	if not RECIPES.has(building_id) or buildings.has(building_id):
		return
	var definition: Dictionary = RECIPES[building_id]
	var required_level := int(definition["level"])
	var price := int(definition["cost"])
	var wood_price := maxi(8, int(ceil(float(price) / 100.0)))
	if level < required_level:
		status_text = _building_title(building_id) + " откроется на уровне " + str(required_level) + "."
		_refresh()
		return
	if coins < price or wood < wood_price:
		status_text = "Для восстановления здания «" + _building_title(building_id) + "» нужно " + str(price) + " монет и " + str(wood_price) + " дерева."
		_refresh()
		return
	coins -= price
	wood -= wood_price
	var recipes: Array = BUILDING_RECIPES.get(building_id, [])
	if recipes.is_empty():
		return
	buildings[building_id] = {
		"level": 1,
		"running": false,
		"ready_at": 0,
		"cell_x": -1,
		"cell_y": -1,
		"area": "Home",
		"backdrop": true,
		"active_recipe_id": str(recipes[0]["id"])
	}
	quest_progress["restored"] = int(quest_progress.get("restored", 0)) + 1
	status_text = _building_title(building_id) + " восстановлена. Нажми на неё, чтобы выбрать рецепт."
	_save_game()
	_open_building_popup(building_id)
	_refresh()

func _care_for_animal(action: String) -> void:
	var now := int(Time.get_unix_time_from_system())
	var ready_at: int = 0
	match selected_animal_id:
		"Dog":
			if action == "feed":
				var carrots := int(inventory.get("Carrot", 0))
				if carrots <= 0:
					status_text = "Рекс будет рад моркови. Сначала соберите урожай."
					_refresh()
					return
				inventory["Carrot"] = carrots - 1
				animal_state["dog_happiness"] = mini(100, int(animal_state.get("dog_happiness", 70)) + 25)
				status_text = "Рекс съел морковь. Настроение улучшилось."
			else:
				animal_state["dog_happiness"] = mini(100, int(animal_state.get("dog_happiness", 70)) + 5)
				status_text = "Вы погладили Рекса. Настроение улучшилось."
		"Cow":
			ready_at = int(animal_state.get("cow_ready_at", 0))
			if ready_at > now:
				status_text = "Молоко появится через " + _format_time(ready_at - now) + "."
				_refresh()
				return
			inventory["Milk"] = int(inventory.get("Milk", 0)) + 1
			animal_state["cow_ready_at"] = now + 900
			status_text = "Вы собрали бутылку свежего молока. Она отправлена на склад."
		"Chicken":
			ready_at = int(animal_state.get("hen_ready_at", 0))
			if ready_at > now:
				status_text = "Куры снесут яйца через " + _format_time(ready_at - now) + "."
				_refresh()
				return
			inventory["Egg"] = int(inventory.get("Egg", 0)) + 2
			animal_state["hen_ready_at"] = now + 900
			status_text = "Вы собрали два свежих яйца. Они отправлены на склад."
	_save_game()
	_refresh()

func _use_waterwheel() -> void:
	var now := int(Time.get_unix_time_from_system())
	var last_used := int(animal_state.get("waterwheel_last_used", 0))
	if now - last_used < 600:
		status_text = "The waterwheel needs " + _format_time(600 - (now - last_used)) + " to build pressure again."
		_refresh()
		return
	var watered := 0
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		if str(plot.get("crop", "")) == "" or int(plot.get("ready_at", 0)) <= now:
			continue
		plot["ready_at"] = maxi(now + 1, int(plot["ready_at"]) - 90)
		plots[i] = plot
		watered += 1
	animal_state["waterwheel_last_used"] = now
	status_text = "Водяное колесо полило грядки: " + str(watered) + ". Урожай созреет на 90 секунд раньше." if watered > 0 else "Вода пошла по каналам, но пока ни одна культура не нуждается в поливе."
	_save_game()
	_refresh()

func _harvest_orchard_tree() -> void:
	var now := int(Time.get_unix_time_from_system())
	var last_harvest := int(last_tree_harvest_at)
	if now - last_harvest < 900:
		status_text = "До следующего сбора яблок осталось " + _format_time(900 - (now - last_harvest)) + "."
		_refresh()
		return
	inventory["Apple"] = int(inventory.get("Apple", 0)) + 3
	last_tree_harvest_at = now
	status_text = "Собрано три яблока в саду."
	_save_game()
	_refresh()

func _claim_daily_reward() -> void:
	var now := int(Time.get_unix_time_from_system())
	if now - last_daily_reward_at < 86400:
		status_text = "Your next daily gift is available in " + _format_time(86400 - (now - last_daily_reward_at)) + "."
		_refresh()
		return
	last_daily_reward_at = now
	coins += 100
	wood += 20
	gems += 2
	status_text = "Ежедневный подарок получен: 100 монет, 20 дерева и 2 кристалла."
	_save_game()
	_refresh()

func _claim_mail_reward() -> void:
	if mail_claimed:
		status_text = "You have read all available letters."
		_refresh()
		return
	mail_claimed = true
	coins += 35
	wood += 10
	status_text = "Награда из приветственного письма получена: 35 монет и 10 дерева."
	_save_game()
	_refresh()

func _claim_neighbor_gift() -> void:
	var now := int(Time.get_unix_time_from_system())
	if now - last_neighbor_gift_at < 86400:
		status_text = "Your neighbours will bring another gift in " + _format_time(86400 - (now - last_neighbor_gift_at)) + "."
		_refresh()
		return
	last_neighbor_gift_at = now
	coins += 25
	wood += 5
	status_text = "Соседи принесли 25 монет и 5 дерева."
	_save_game()
	_refresh()

func _progress_task(key: String, amount: int = 1) -> void:
	if not quest_progress.has(key):
		quest_progress[key] = 0
	quest_progress[key] = int(quest_progress[key]) + amount

func _claim_task(task_id: String) -> void:
	if claimed_tasks.has(task_id):
		return
	for task in TASKS:
		if str(task["id"]) != task_id:
			continue
		var progress := int(quest_progress.get(str(task["key"]), 0))
		if progress < int(task["target"]):
			status_text = "Сначала выполни задание, чтобы забрать награду."
			_refresh()
			return
		claimed_tasks.append(task_id)
		coins += int(task["coins"])
		wood += int(task["wood"])
		_add_xp(int(task["xp"]))
		status_text = "Задание выполнено: " + str(task["title"]) + ". Награда получена."
		_save_game()
		_refresh()
		return

func _add_xp(amount: int) -> void:
	xp += amount
	var gained := 0
	while xp >= _xp_to_next():
		xp -= _xp_to_next()
		level += 1
		estate_points += 1
		gained += 1
	if gained > 0:
		status_text += " Level up! +" + str(gained) + " land point(s)."



func _act_on_selected_plot() -> void:
	if selected_plot < 0 or selected_plot >= plots.size():
		status_text = "Select a built garden bed first."
		_refresh()
		return
	var plot: Dictionary = plots[selected_plot]
	var crop_id := str(plot.get("crop", ""))
	if crop_id == "":
		_plant(selected_plot)
	elif _plot_ready(plot):
		_harvest_plot(selected_plot)
	else:
		status_text = "This crop needs " + _format_time(maxi(0, int(plot.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))) + " more."
		_refresh()

func _plant(index: int) -> void:
	if index < 0 or index >= plots.size():
		return
	var crop: Dictionary = CROPS[selected_crop]
	if int(crop["level"]) > level:
		status_text = "Эта культура пока не открыта."
		_refresh()
		return
	var plot: Dictionary = plots[index]
	if str(plot.get("crop", "")) != "":
		status_text = "Грядка занята. Сначала собери урожай."
		_refresh()
		return
	var price := int(crop["seed"])
	if coins < price:
		status_text = "Недостаточно монет на семена. Нужно " + str(price) + "."
		_refresh()
		return
	coins -= price
	plot["crop"] = selected_crop
	plot["planted_at"] = int(Time.get_unix_time_from_system())
	plot["ready_at"] = int(Time.get_unix_time_from_system()) + int(crop["seconds"])
	plot["harvested"] = false
	plots[index] = plot
	_progress_task("planted")
	selected_plot = index
	status_text = _crop_name(selected_crop) + " посажена. Время роста: " + _format_time(int(crop["seconds"])) + "."
	_save_game()
	_refresh()

func _plot_ready(plot: Dictionary) -> bool:
	return str(plot.get("crop", "")) != "" and int(plot.get("ready_at", 0)) <= int(Time.get_unix_time_from_system())

func _harvest_plot(index: int) -> void:
	if index < 0 or index >= plots.size():
		return
	var plot: Dictionary = plots[index]
	var crop_id := str(plot.get("crop", ""))
	if crop_id == "" or not _plot_ready(plot):
		return
	inventory[crop_id] = int(inventory.get(crop_id, 0)) + 1
	_progress_task("harvested")
	_add_xp(int(CROP_XP.get(crop_id, 1)))
	plot["crop"] = ""
	plot["ready_at"] = 0
	plot["harvested"] = false
	plots[index] = plot
	status_text = "Урожай собран: " + _crop_name(crop_id) + ". Он отправлен на склад."
	_save_game()
	_refresh()

func _refresh_clock() -> void:
	if not app_started or ui.is_empty():
		return
	if ui.has("farm_art"):
		ui["farm_art"].set_clock_now(int(Time.get_unix_time_from_system()))
	_refresh_header()
	var popup_kind := str(ui.get("popup_kind", ""))
	if popup_kind == "Plot":
		_refresh_plot_panel()
	elif popup_kind == "Building" and selected_building_id != "":
		_refresh_building_panel()

func _refresh() -> void:
	if ui.is_empty():
		return
	_refresh_header()
	_refresh_farm()
	ui["status"].text = status_text
	if ui.has("cancel_placement"):
		ui["cancel_placement"].visible = placement_mode != ""
	var kind := str(ui.get("popup_kind", ""))
	match kind:
		"Land", "Map":
			_refresh_land()
		"Build":
			_refresh_build_menu()
		"Workshops":
			_refresh_workshops()
		"Building":
			_refresh_building_panel()
		"Склад":
			_refresh_storage()
		"Рынок":
			_refresh_market()
		"Plot":
			_refresh_plot_panel()
		"Quests", "Achievements", "Mail", "Neighbors", "Settings", "Animal", "Waterwheel", "Well", "Orchard", "RestoreBuilding", "Recipes", "ResourceShop":
			_open_popup(kind)

func _refresh_header() -> void:
	var threshold := _xp_to_next()
	if ui.has("stat_labels"):
		var labels: Dictionary = ui["stat_labels"]
		labels["level"].text = "УР. " + str(level)
		labels["xp"].text = "XP " + str(xp) + "/" + str(threshold)
		labels["coins"].text = str(coins)
		labels["wood"].text = str(wood)
		labels["gems"].text = str(gems)
		labels["land"].text = "ЗЕМЛЯ " + str(estate_points)
	if ui.has("profile_button"):
		ui["profile_button"].text = profile_name + "  ✎" if profile_name != "" else "Профиль фермера"
	if ui.has("xp_bar"):
		ui["xp_bar"].max_value = _xp_to_next()
		ui["xp_bar"].value = xp

func _refresh_farm() -> void:
	if ui.has("farm_art"):
		ui["farm_art"].set_farm_state(plots, buildings, unlocked_areas, selected_plot, selected_building_id, placement_mode, placement_area, animal_state, settings)
	if ui.has("cancel_placement"):
		ui["cancel_placement"].visible = placement_mode != ""

func _build_plot_details(content: VBoxContainer) -> void:
	if selected_plot < 0 or selected_plot >= plots.size():
		_label(content, "Сначала выберите грядку на карте.", 12)
		return
	var plot: Dictionary = plots[selected_plot]
	var crop_id := str(plot.get("crop", ""))
	var title_text := "ГРЯДКА " + str(selected_plot + 1) + (" · ПУСТАЯ" if crop_id == "" else " · " + _crop_name(crop_id).to_upper())
	var title := _label(content, title_text, 14)
	title.add_theme_color_override("font_color", Color("#e9c17b"))
	var crop_preview := TextureRect.new()
	crop_preview.custom_minimum_size = Vector2(116, 104)
	crop_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crop_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crop_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(crop_preview)
	ui["plot_crop_preview"] = crop_preview
	ui["plot_detail_info"] = _label(content, "", 12)
	var growth_bar := ProgressBar.new()
	growth_bar.min_value = 0
	growth_bar.max_value = 1000
	growth_bar.value = 0
	growth_bar.show_percentage = false
	growth_bar.custom_minimum_size = Vector2(0, 9)
	growth_bar.add_theme_stylebox_override("background", _bar_style(Color("#3b4431")))
	growth_bar.add_theme_stylebox_override("fill", _bar_style(Color("#9acb68")))
	content.add_child(growth_bar)
	ui["plot_growth_bar"] = growth_bar
	if crop_id == "":
		ui["plot_detail_action"] = _button(content, "", _plant_selected_seed)
		ui["plot_detail_seed_button"] = _button(content, "ВЫБРАТЬ ДРУГИЕ СЕМЕНА", _open_popup.bind("Seeds"))
	else:
		ui["plot_detail_action"] = _button(content, "", _act_on_selected_plot)
		ui["plot_detail_seed_button"] = null
	_accent_action_button(ui["plot_detail_action"])
	ui["plot_detail_action"].custom_minimum_size.y = 42
	if ui["plot_detail_seed_button"] != null:
		ui["plot_detail_seed_button"].custom_minimum_size.y = 38
	_refresh_plot_panel()

func _refresh_plot_panel() -> void:
	if not ui.has("plot_detail_info") or selected_plot < 0 or selected_plot >= plots.size():
		return
	var plot: Dictionary = plots[selected_plot]
	var crop_id := str(plot.get("crop", ""))
	if crop_id == "":
		var seed: Dictionary = CROPS.get(selected_crop, CROPS["Turnip"])
		var can_plant := int(seed["level"]) <= level and coins >= int(seed["seed"])
		ui["plot_crop_preview"].texture = _seed_icon_texture(selected_crop)
		ui["plot_growth_bar"].visible = false
		ui["plot_detail_info"].text = "Грядка готова к посадке.\n\nВыбрано: " + _crop_name(selected_crop) + "\nРост: " + _format_time(int(seed["seconds"])) + "\nОпыт за сбор: +" + str(CROP_XP.get(selected_crop, 1)) + " XP\nПродажа: " + str(seed["sell"]) + " монет\nСемена: " + str(seed["seed"]) + " монет."
		ui["plot_detail_action"].text = "ПОСАДИТЬ " + _crop_name(selected_crop).to_upper()
		ui["plot_detail_action"].disabled = not can_plant
		if ui.get("plot_detail_seed_button") != null:
			ui["plot_detail_seed_button"].visible = true
		return
	var duration := maxi(1, int(CROPS[crop_id]["seconds"]))
	var remaining := maxi(0, int(plot.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))
	var progress := clampf(1.0 - float(remaining) / float(duration), 0.0, 1.0)
	var stage_index := 0 if progress < 0.34 else (1 if progress < 0.72 else 2)
	ui["plot_crop_preview"].texture = _make_crop_preview(crop_id, stage_index)
	ui["plot_growth_bar"].visible = true
	ui["plot_growth_bar"].value = progress * 1000.0
	if remaining == 0:
		ui["plot_detail_info"].text = _crop_name(crop_id) + " созрела. Урожай можно собрать и отправить на склад."
		ui["plot_detail_action"].text = "СОБРАТЬ " + _crop_name(crop_id).to_upper()
		ui["plot_detail_action"].disabled = false
	else:
		var stage := "Всходы" if progress < 0.34 else ("Растёт" if progress < 0.72 else "Почти готово")
		ui["plot_detail_info"].text = stage + " · до урожая " + _format_time(remaining) + ". Рост продолжается, даже когда игра закрыта."
		ui["plot_detail_action"].text = "РОСТ · " + _format_time(remaining)
		ui["plot_detail_action"].disabled = true
	if ui.get("plot_detail_seed_button") != null:
		ui["plot_detail_seed_button"].visible = false

func _make_crop_preview(crop_id: String, stage: int) -> AtlasTexture:
	var texture := AtlasTexture.new()
	var sprite_index := _crop_sprite_index(crop_id)
	var atlas_column := sprite_index if sprite_index < 12 else sprite_index - 12
	texture.atlas = CROP_PREVIEW_ATLAS if sprite_index < 12 else EXTRA_CROP_PREVIEW_ATLAS
	texture.region = Rect2(float(atlas_column) * 96.0, float(clampi(stage, 0, 2)) * 96.0, 96.0, 96.0)
	return texture


func _crop_sprite_index(crop_id: String) -> int:
	return int(CROP_SPRITE_INDEX.get(crop_id, 0))

func _build_seed_list(content: VBoxContainer) -> void:
	if selected_plot < 0 or selected_plot >= plots.size():
		_label(content, "Choose a garden bed first.", 12)
		return
	var plot: Dictionary = plots[selected_plot]
	if str(plot.get("crop", "")) != "":
		_label(content, "На этой грядке уже растёт культура. Сначала собери урожай.", 11)
		return
	_label(content, "Выбери семена. На карточке указаны время роста, опыт и стоимость продажи.", 10)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(grid)

	ui["seed_card_buttons"] = {}
	ui["seed_card_panels"] = {}
	var crop_keys: Array = SEED_PICKER_ORDER
	var expanded := bool(ui.get("expand_seed_list", false))
	var visible_count := crop_keys.size() if expanded else mini(6, crop_keys.size())
	for crop_index in range(visible_count):
		var crop_id := str(crop_keys[crop_index])
		var crop: Dictionary = CROPS[crop_id]
		var unlocked := int(crop["level"]) <= level
		var affordable := coins >= int(crop["seed"])
		var archetype := _crop_sprite_index(crop_id)

		var card := PanelContainer.new()
		var card_style := StyleBoxFlat.new()
		var selected := crop_id == selected_crop
		card_style.bg_color = Color("#f0d6a8") if selected else Color("#d9bd94")
		card_style.border_color = Color("#efc66f") if selected else Color("#956d45")
		card_style.set_border_width_all(3 if selected else 1)
		card_style.set_corner_radius_all(10)
		card_style.content_margin_left = 5
		card_style.content_margin_right = 5
		card_style.content_margin_top = 4
		card_style.content_margin_bottom = 4
		card.add_theme_stylebox_override("panel", card_style)
		card.custom_minimum_size = Vector2(102, 104)
		grid.add_child(card)

		var card_body := VBoxContainer.new()
		card_body.add_theme_constant_override("separation", 2)
		card.add_child(card_body)
		var atlas_texture := _seed_icon_texture(crop_id)
		var image := TextureRect.new()
		image.texture = atlas_texture
		image.custom_minimum_size = Vector2(68, 58)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_body.add_child(image)

		var crop_name := _label(card_body, _crop_name(crop_id), 10)
		crop_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		crop_name.add_theme_color_override("font_color", Color("#3d2c20"))
		var details := _label(card_body, _format_time(int(crop["seconds"])) + " · XP " + str(CROP_XP.get(crop_id, 1)) + " · " + str(crop["seed"]) + " мон.", 8)
		details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		details.add_theme_color_override("font_color", Color("#59412f"))
		details.visible = false
		if not unlocked:
			details.text = "УРОВЕНЬ " + str(crop["level"])
			details.visible = true
		if not affordable and unlocked:
			details.text = "НУЖНО " + str(crop["seed"]) + " МОНЕТ"
			details.visible = true
		var choose := _button(card_body, "ВЫБРАНО" if selected else "ВЫБРАТЬ", _preview_seed.bind(crop_id))
		choose.custom_minimum_size.y = 22
		choose.add_theme_font_size_override("font_size", 8)
		choose.disabled = not unlocked or not affordable
		ui["seed_card_buttons"][crop_id] = choose
		ui["seed_card_panels"][crop_id] = card

	var preview := PanelContainer.new()
	_skin_panel(preview, Color("#e1c79f"), Color("#c99c5e"))
	content.add_child(preview)
	var preview_row := HBoxContainer.new()
	preview_row.add_theme_constant_override("separation", 8)
	preview.add_child(preview_row)
	var seed_preview_image := TextureRect.new()
	seed_preview_image.custom_minimum_size = Vector2(104, 96)
	seed_preview_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seed_preview_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seed_preview_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_row.add_child(seed_preview_image)
	ui["seed_preview_image"] = seed_preview_image
	var preview_body := VBoxContainer.new()
	preview_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_body.add_theme_constant_override("separation", 4)
	preview_row.add_child(preview_body)
	ui["seed_preview_info"] = _label(preview_body, "", 10)
	ui["seed_preview_info"].add_theme_color_override("font_color", Color("#493323"))
	ui["seed_plant_button"] = _button(preview_body, "ПОСАДИТЬ " + _crop_name(selected_crop).to_upper(), _plant_selected_seed)
	_accent_action_button(ui["seed_plant_button"])
	ui["seed_plant_button"].custom_minimum_size.y = 40

	if crop_keys.size() > 6:
		var more_caption := "СКРЫТЬ ДОПОЛНИТЕЛЬНЫЕ" if expanded else "ЕЩЁ СЕМЕНА · " + str(crop_keys.size() - 6)
		_button(content, more_caption, _toggle_seed_expansion)
	_button(content, "Отмена", _close_popup)
	_refresh_seed_selection()

func _toggle_seed_expansion() -> void:
	ui["expand_seed_list"] = not bool(ui.get("expand_seed_list", false))
	_open_popup("Seeds")



func _refresh_seed_selection() -> void:
	if not ui.has("seed_preview_info"):
		return
	var crop: Dictionary = CROPS.get(selected_crop, CROPS["Turnip"])
	ui["seed_preview_image"].texture = _seed_icon_texture(selected_crop)
	ui["seed_preview_info"].text = _crop_name(selected_crop) + "\n\nРост: " + _format_time(int(crop["seconds"])) + "\nОпыт: +" + str(CROP_XP.get(selected_crop, 1)) + " XP\nПродажа: " + str(crop["sell"]) + " монет\nСемена: " + str(crop["seed"]) + " монет."
	ui["seed_plant_button"].text = "ПОСАДИТЬ " + _crop_name(selected_crop).to_upper()
	ui["seed_plant_button"].disabled = int(crop["level"]) > level or coins < int(crop["seed"])
	var cards: Dictionary = ui.get("seed_card_buttons", {})
	var panels: Dictionary = ui.get("seed_card_panels", {})
	for crop_id in cards.keys():
		var card_button: Button = cards[crop_id]
		var selected := str(crop_id) == selected_crop
		card_button.text = "ВЫБРАНО" if selected else "ВЫБРАТЬ"
		var panel: PanelContainer = panels[crop_id]
		var style := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		style.bg_color = Color("#657e55") if selected else Color("#405943")
		style.border_color = Color("#f1d38a") if selected else Color("#8da06d")
		style.set_border_width_all(3 if selected else 1)
		panel.add_theme_stylebox_override("panel", style)

func _preview_seed(crop_id: String) -> void:
	if not CROPS.has(crop_id):
		return
	selected_seed_preview = crop_id
	selected_crop = crop_id
	_refresh_seed_selection()
	if str(ui.get("popup_kind", "")) == "Plot":
		_refresh_plot_panel()

func _plant_selected_seed() -> void:
	if selected_plot < 0 or selected_plot >= plots.size():
		return
	var before := str(plots[selected_plot].get("crop", ""))
	_plant(selected_plot)
	var after := str(plots[selected_plot].get("crop", ""))
	if after != before and after == selected_crop:
		_close_popup()


func _refresh_land() -> void:
	var list: VBoxContainer = ui["land_list"]
	_clear_children(list)
	_label(list, "Открывай новые участки за очки земли, полученные при повышении уровня. Строй грядки и мастерские на свободных подсвеченных клетках.", 11)
	for area in AREAS:
		var area_id := str(area["id"])
		var unlocked := bool(unlocked_areas.get(area_id, false))
		var beds := _beds_in_area(area_id)
		var card := PanelContainer.new()
		_skin_panel(card, Color("#77563a"), Color("#97784b"))
		list.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 5)
		card.add_child(body)
		var title := _label(body, str(area["name"]) + ("  ·  ОТКРЫТ" if unlocked else "  ·  ЗАКРЫТ"), 14)
		title.add_theme_color_override("font_color", Color("#f0d294"))
		_label(body, str(area["description"]), 10)
		_label(body, "Грядки: " + str(beds) + " / " + str(area["capacity"]), 10)
		if not unlocked:
			var unlock := _button(body, "ОТКРЫТЬ · " + str(area["points"]) + " ОЧК. ЗЕМЛИ", _unlock_area.bind(area_id))
			unlock.disabled = level < int(area["level"]) or estate_points < int(area["points"])
		elif beds < int(area["capacity"]):
			var price := _bed_cost(area_id)
			var build := _button(body, "ПОСТАВИТЬ ГРЯДКУ · " + str(price) + " МОНЕТ", _build_bed.bind(area_id))
			build.disabled = coins < price or _find_free_cell_in_area(area_id) == Vector2i(-1, -1)
		else:
			_label(body, "На участке больше нет свободных мест для грядок.", 10)

func _refresh_build_menu() -> void:
	var list: VBoxContainer = ui["build_list"]
	_clear_children(list)
	_label(list, "Выбери постройку, затем нажми на подсвеченную свободную клетку. Старые мастерские можно восстановить на их прежнем месте.", 11)
	_label(list, "ГРЯДКИ", 13)
	for area in AREAS:
		var area_id := str(area["id"])
		if not bool(unlocked_areas.get(area_id, false)) or _beds_in_area(area_id) >= int(area["capacity"]):
			continue
		var price := _bed_cost(area_id)
		var bed_button := _button(list, str(area["name"]) + " · ПОСТАВИТЬ ГРЯДКУ · " + str(price) + " монет", _build_bed.bind(area_id))
		bed_button.disabled = coins < price or wood < 8 or _find_free_cell_in_area(area_id) == Vector2i(-1, -1)
	_label(list, "ПРОИЗВОДСТВЕННЫЕ ЗДАНИЯ", 13)
	for building_id in RECIPES.keys():
		var recipe: Dictionary = RECIPES[building_id]
		var built := buildings.has(building_id)
		var is_landmark := BACKDROP_BUILDINGS.has(str(building_id))
		var button_text := _building_title(str(building_id)) + " · " + ("ОТКРЫТЬ" if built else ("ВОССТАНОВИТЬ · " + str(recipe["cost"]) + " монет" if is_landmark else "КУПИТЬ И РАЗМЕСТИТЬ · " + str(recipe["cost"]) + " монет"))
		var action: Callable
		if built:
			action = _open_building_popup.bind(str(building_id))
		elif is_landmark:
			action = _restore_static_building.bind(str(building_id))
		else:
			action = _begin_building_placement.bind(str(building_id))
		var building_button := _button(list, button_text, action)
		var wood_cost := maxi(8, int(ceil(float(recipe["cost"]) / 100.0))) if is_landmark else maxi(10, int(ceil(float(recipe["cost"]) / 150.0)))
		building_button.disabled = not built and (level < int(recipe["level"]) or coins < int(recipe["cost"]) or wood < wood_cost or (not is_landmark and not _has_free_construction_cell()))

func _refresh_workshops() -> void:
	var list: VBoxContainer = ui["workshop_list"]
	_clear_children(list)
	_label(list, "Нажми на построенную мастерскую, чтобы выбрать её рецепты. Мельницу и пекарню можно восстановить на исторических местах.", 11)
	if buildings.is_empty():
		_label(list, "Пока ни одна мастерская не работает.", 12)
	for building_id in buildings.keys():
		var recipe: Dictionary = RECIPES[str(building_id)]
		var button := _button(list, _building_title(str(building_id)) + " · " + _building_status(str(building_id)), _open_building_popup.bind(str(building_id)))
		button.custom_minimum_size.y = 42
	for building_id in RECIPES.keys():
		if buildings.has(building_id):
			continue
		var recipe: Dictionary = RECIPES[building_id]
		var is_landmark := BACKDROP_BUILDINGS.has(str(building_id))
		var label_text := ("ВОССТАНОВИТЬ " if is_landmark else "КУПИТЬ И РАЗМЕСТИТЬ ") + _building_title(str(building_id)) + " · " + str(recipe["cost"]) + " монет"
		var action: Callable
		if is_landmark:
			action = _restore_static_building.bind(str(building_id))
		else:
			action = _begin_building_placement.bind(str(building_id))
		var button := _button(list, label_text, action)
		var wood_cost := maxi(8, int(ceil(float(recipe["cost"]) / 100.0))) if is_landmark else maxi(10, int(ceil(float(recipe["cost"]) / 150.0)))
		button.disabled = level < int(recipe["level"]) or coins < int(recipe["cost"]) or wood < wood_cost

func _build_building_menu(content: VBoxContainer, building_id: String) -> void:
	if not buildings.has(building_id):
		_label(content, "Эта мастерская ещё не построена.", 11)
		return
	var building: Dictionary = buildings[building_id]
	var base: Dictionary = RECIPES[building_id]
	var building_level := int(building.get("level", 1))
	_label(content, "УРОВЕНЬ " + str(building_level) + " · " + _building_status(building_id), 11)
	var active_id := str(building.get("active_recipe_id", ""))
	if bool(building.get("running", false)):
		var active_recipe := _get_building_recipe(building_id, active_id)
		if active_recipe.is_empty():
			active_recipe = BUILDING_RECIPES[building_id][0]
		_label(content, "ТЕКУЩАЯ ПАРТИЯ: " + _product_name(str(active_recipe["product"])) + " · " + _format_time(maxi(0, int(building.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))), 12)
		if int(building.get("ready_at", 0)) <= int(Time.get_unix_time_from_system()):
			_button(content, "ЗАБРАТЬ " + _product_name(str(active_recipe["product"])), _claim_product.bind(building_id))
		else:
			var wait := _button(content, "ПРОИЗВОДСТВО ИДЁТ", func(): _open_building_popup(building_id))
			wait.disabled = true
	else:
		_label(content, "Выберите продукт. Здесь доступны только рецепты этой мастерской.", 11)
		for recipe_data in BUILDING_RECIPES[building_id]:
			var recipe: Dictionary = recipe_data
			var can_make := _has_inputs(recipe["inputs"])
			var card := PanelContainer.new()
			_skin_panel(card, Color("#886342"), Color("#997b50"))
			content.add_child(card)
			var body := VBoxContainer.new()
			body.add_theme_constant_override("separation", 4)
			card.add_child(body)
			var heading := _label(body, _product_name(str(recipe["product"])), 13)
			heading.add_theme_color_override("font_color", Color("#f0d294"))
			_label(body, _format_inputs(recipe["inputs"]) + "  →  " + _product_name(str(recipe["product"])), 10)
			_label(body, _format_time(int(recipe["seconds"])) + "  ·  Цена продажи: " + str(recipe["value"]) + " монет", 10)
			var start := _button(body, "НАЧАТЬ ПРОИЗВОДСТВО" if can_make else "НУЖНО: " + _format_inputs(recipe["inputs"]), _start_production.bind(building_id, str(recipe["id"])))
			start.disabled = not can_make
			start.custom_minimum_size.y = 36
	var upgrade_cost := int(base["upgrade"]) * building_level
	var upgrade := _button(content, "УЛУЧШИТЬ ДО УР. " + str(building_level + 1) + " · " + str(upgrade_cost) + " МОНЕТ", _upgrade_building.bind(building_id))
	upgrade.disabled = building_level >= 3 or coins < upgrade_cost or bool(building.get("running", false))

func _refresh_building_panel() -> void:
	if str(ui.get("popup_kind", "")) != "Building" or not ui.has("popup_body"):
		return
	var content: VBoxContainer = ui["popup_body"].get_child(1).get_child(0) as VBoxContainer
	if content != null:
		_clear_children(content)
		_build_building_menu(content, selected_building_id)

func _get_building_recipe(building_id: String, recipe_id: String) -> Dictionary:
	var choices: Array = BUILDING_RECIPES.get(building_id, [])
	for recipe in choices:
		if str(recipe["id"]) == recipe_id:
			return recipe
	if not choices.is_empty():
		return choices[0]
	return {}


func _refresh_storage() -> void:
	var list: VBoxContainer = ui["storage_list"]
	_clear_children(list)
	var heading := _label(list, "СКЛАД", 20)
	heading.add_theme_color_override("font_color", Color("#e9c17b"))
	_label(list, "Сырьё и готовые товары хранятся отдельно. Урожай можно продать сразу или использовать в рецептах мастерских.", 12)
	_label(list, "СОБРАННЫЙ УРОЖАЙ", 14)
	var found := false
	for crop_id in CROPS.keys():
		var count := int(inventory.get(crop_id, 0))
		if count > 0:
			found = true
			_label(list, _crop_name(crop_id) + "   × " + str(count) + "   ·   Продажа: " + str(int(CROPS[crop_id]["sell"]) * count) + " монет", 13)
	if not found:
		_label(list, "На складе пока нет собранного урожая.", 11)
	_label(list, "ГОТОВЫЕ ТОВАРЫ", 14)
	var goods_found := false
	for product_id in PRODUCT_NAMES.keys():
		var count := int(inventory.get(product_id, 0))
		if count > 0:
			goods_found = true
			var price := _product_price(product_id)
			_label(list, _product_name(str(product_id)) + "   × " + str(count) + "   ·   " + str(price) + " монет за штуку", 13)
	if not goods_found:
		_label(list, "Пока нет готовых товаров. Построй мастерскую и запусти производство.", 11)

func _refresh_market() -> void:
	var list: VBoxContainer = ui["market_list"]
	_clear_children(list)
	var heading := _label(list, "ДЕРЕВЕНСКИЙ РЫНОК", 20)
	heading.add_theme_color_override("font_color", Color("#e9c17b"))
	_label(list, "Продавай урожай, чтобы быстро получить монеты, или готовые товары по более высокой цене.", 12)
	_label(list, "СЫРЬЁ", 14)
	for crop_id in CROPS.keys():
		var count := int(inventory.get(crop_id, 0))
		if count <= 0:
			continue
		var row := HBoxContainer.new()
		list.add_child(row)
		var info := _label(row, _crop_name(crop_id) + " × " + str(count) + "   ·   " + str(int(CROPS[crop_id]["sell"]) * count) + " монет", 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_button(row, "Продать всё", _sell_crop.bind(crop_id))
	_label(list, "ГОТОВЫЕ ТОВАРЫ", 14)
	for product_id in PRODUCT_NAMES.keys():
		var count := int(inventory.get(product_id, 0))
		if count <= 0:
			continue
		var row := HBoxContainer.new()
		list.add_child(row)
		var info := _label(row, _product_name(str(product_id)) + " × " + str(count) + "   ·   " + str(_product_price(product_id) * count) + " монет", 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_button(row, "Продать всё", _sell_product.bind(product_id))
	if _inventory_is_empty():
		_label(list, "Пока нечего продавать. Сначала собери урожай или забери готовый товар.", 12)

func _unlock_area(area_id: String) -> void:
	var area := _get_area(area_id)
	if area.is_empty() or bool(unlocked_areas.get(area_id, false)):
		return
	if level < int(area["level"]) or estate_points < int(area["points"]):
		status_text = "Для открытия участка нужен уровень " + str(area["level"]) + " и " + str(area["points"]) + " очков земли."
		_refresh()
		return
	estate_points -= int(area["points"])
	unlocked_areas[area_id] = true
	status_text = str(area["name"]) + " открыт. Теперь можно размещать грядки и мастерские."
	_save_game()
	_refresh()

func _build_bed(area_id: String) -> void:
	_begin_bed_placement(area_id)

func _bed_cost(area_id: String) -> int:
	return 120 + _beds_in_area(area_id) * 80

func _beds_in_area(area_id: String) -> int:
	var count := 0
	for plot in plots:
		if str(plot.get("area", "Home")) == area_id:
			count += 1
	return count

func _build_building(building_id: String) -> void:
	_begin_building_placement(building_id)

func _start_production(building_id: String, recipe_id: String = "") -> void:
	if not buildings.has(building_id):
		return
	var recipe := _get_building_recipe(building_id, recipe_id)
	if recipe.is_empty():
		return
	var building: Dictionary = buildings[building_id]
	if bool(building.get("running", false)):
		status_text = "Это здание уже занято производством."
		_refresh()
		return
	if not _has_inputs(recipe["inputs"]):
		status_text = "Не хватает ингредиентов. Нужно: " + _format_inputs(recipe["inputs"]) + "."
		_refresh()
		return
	for item_id in recipe["inputs"].keys():
		inventory[item_id] = int(inventory.get(item_id, 0)) - int(recipe["inputs"][item_id])
	var building_level := int(building.get("level", 1))
	var duration := int(float(recipe["seconds"]) * pow(0.85, building_level - 1))
	building["running"] = true
	building["ready_at"] = int(Time.get_unix_time_from_system()) + duration
	building["active_recipe_id"] = str(recipe["id"])
	buildings[building_id] = building
	status_text = _product_name(str(recipe["product"])) + " запущено в здании «" + _building_title(building_id) + "». Завершение через " + _format_time(duration) + "."
	_save_game()
	_refresh()

func _claim_product(building_id: String) -> void:
	if not buildings.has(building_id):
		return
	var building: Dictionary = buildings[building_id]
	if not bool(building.get("running", false)):
		return
	if int(building.get("ready_at", 0)) > int(Time.get_unix_time_from_system()):
		status_text = "Production is not finished yet."
		_refresh()
		return
	var recipe := _get_building_recipe(building_id, str(building.get("active_recipe_id", "")))
	if recipe.is_empty():
		return
	var amount := 2 if int(building.get("level", 1)) >= 3 else 1
	var product_id := str(recipe["product"])
	inventory[product_id] = int(inventory.get(product_id, 0)) + amount
	building["running"] = false
	building["ready_at"] = 0
	building["active_recipe_id"] = str(recipe["id"])
	buildings[building_id] = building
	_progress_task("produced", amount)
	status_text = "Получено: " + str(amount) + " × " + _product_name(str(recipe["product"])) + ". Товар отправлен на склад."
	_save_game()
	_refresh()


func _has_inputs(inputs: Dictionary) -> bool:
	for item_id in inputs.keys():
		if int(inventory.get(item_id, 0)) < int(inputs[item_id]):
			return false
	return true

func _format_inputs(inputs: Dictionary) -> String:
	var parts: Array[String] = []
	for item_id in inputs.keys():
		parts.append(str(inputs[item_id]) + " " + str(item_id))
	return ", ".join(PackedStringArray(parts))

func _upgrade_building(building_id: String) -> void:
	if not buildings.has(building_id):
		return
	var building: Dictionary = buildings[building_id]
	var building_level := int(building.get("level", 1))
	var cost := int(RECIPES[building_id]["upgrade"]) * building_level
	if building_level >= 3 or coins < cost or bool(building.get("running", false)):
		status_text = "Сейчас эту мастерскую нельзя улучшить."
		_refresh()
		return
	coins -= cost
	building["level"] = building_level + 1
	buildings[building_id] = building
	status_text = _building_title(building_id) + " улучшена до уровня " + str(building_level + 1) + "."
	_save_game()
	_refresh()

func _building_status(building_id: String) -> String:
	if not buildings.has(building_id):
		return "Not built"
	var building: Dictionary = buildings[building_id]
	var building_level := int(building.get("level", 1))
	var active_recipe := _get_building_recipe(building_id, str(building.get("active_recipe_id", "")))
	var product_name := str(active_recipe.get("product_name", "product"))
	if bool(building.get("running", false)):
		var remaining := maxi(0, int(building.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))
		if remaining <= 0:
			return "Готово · забери " + _product_name(product_name) + " · уровень " + str(building_level)
		return "Making " + product_name + " · " + _format_time(remaining) + " left"
	return "Idle · Level " + str(building_level) + " · choose a recipe"


func _built_building_names() -> Array[String]:
	var result: Array[String] = []
	for building_id in buildings.keys():
		result.append(str(building_id))
	return result

func _sell_crop(crop_id: String) -> void:
	var count := int(inventory.get(crop_id, 0))
	if count <= 0:
		return
	var earned := count * int(CROPS[crop_id]["sell"])
	inventory[crop_id] = 0
	_complete_sale(earned, count, crop_id)
	_refresh()

func _sell_product(product_id: String) -> void:
	var count := int(inventory.get(product_id, 0))
	if count <= 0:
		return
	var earned := count * _product_price(product_id)
	inventory[product_id] = 0
	_complete_sale(earned, count, str(PRODUCT_NAMES[product_id]))
	_refresh()

func _complete_sale(earned: int, count: int, item_name: String) -> void:
	coins += earned
	_progress_task("sold", count)
	var gained_xp := maxi(1, int(earned / 5))
	xp += gained_xp
	var levels_gained := 0
	while xp >= _xp_to_next():
		xp -= _xp_to_next()
		level += 1
		levels_gained += 1
	status_text = "Продано: " + str(count) + " × " + item_name + " за " + str(earned) + " монет. +" + str(gained_xp) + " XP."
	if levels_gained > 0:
		estate_points += levels_gained
		status_text += " Новый уровень: " + str(level) + ". +" + str(levels_gained) + " очков земли."
	_save_game()

func _product_price(product_id: String) -> int:
	if product_id == "Milk":
		return 90
	if product_id == "Egg":
		return 55
	if product_id == "Apple":
		return 40
	for building_recipes in BUILDING_RECIPES.values():
		for recipe in building_recipes:
			if str(recipe["product"]) == product_id:
				return int(recipe["value"])
	return 0

func _inventory_is_empty() -> bool:
	for value in inventory.values():
		if int(value) > 0:
			return false
	return true

func _xp_to_next() -> int:
	return 150 + level * 75

func _get_area(area_id: String) -> Dictionary:
	for area in AREAS:
		if str(area["id"]) == area_id:
			return area
	return {}

func _format_time(seconds: int) -> String:
	var total := maxi(0, seconds)
	var hours := int(total / 3600)
	var minutes := int((total % 3600) / 60)
	var secs := total % 60
	if hours > 0:
		return str(hours) + "h " + str(minutes) + "m"
	if minutes > 0:
		return str(minutes) + "m " + str(secs) + "s"
	return str(secs) + "s"

func _clear_children(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _set_profile_name() -> void:
	var entered := str(ui["profile_edit"].text).strip_edges()
	if entered.length() < 2:
		status_text = "Farmer name must contain at least two characters."
	else:
		profile_name = entered.substr(0, 18)
		status_text = "Welcome, " + profile_name + "."
	_save_game()
	_refresh()


func _new_plot(area_id: String, cell_x: int = -1, cell_y: int = -1, slot: int = -1) -> Dictionary:
	return {"area": area_id, "cell_x": cell_x, "cell_y": cell_y, "slot": slot, "crop": "", "planted_at": 0, "ready_at": 0, "harvested": false}

func _save_game() -> void:
	if active_profile_id == "":
		return
	var data := {
		"profile_name": profile_name,
		"coins": coins,
		"xp": xp,
		"estate_points": estate_points,
		"level": level,
		"selected_crop": selected_crop,
		"selected_plot": selected_plot,
		"wood": wood,
		"gems": gems,
		"animal_state": animal_state,
		"quest_progress": quest_progress,
		"claimed_tasks": claimed_tasks,
		"settings": settings,
		"mail_claimed": mail_claimed,
		"last_neighbor_gift_at": last_neighbor_gift_at,
		"last_daily_reward_at": last_daily_reward_at,
		"last_tree_harvest_at": last_tree_harvest_at,
		"plots": plots,
		"inventory": inventory,
		"buildings": buildings,
		"unlocked_areas": unlocked_areas
	}
	_write_json_file(_profile_save_path(active_profile_id), data)
	for i in range(profiles.size()):
		if str(profiles[i].get("id", "")) == active_profile_id:
			profiles[i]["name"] = profile_name
			profiles[i]["level"] = level
			profiles[i]["last_played"] = int(Time.get_unix_time_from_system())
			break
	_save_profile_catalog()

func _read_save_dictionary(path: String) -> Dictionary:
	# Сначала читаем основной файл, затем резервную копию — даже если основной файл существует, но повреждён.
	for candidate_path in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate_path):
			continue
		var file := FileAccess.open(candidate_path, FileAccess.READ)
		if file == null:
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if parsed is Dictionary and not parsed.is_empty():
			if candidate_path != path:
				push_warning("Основное сохранение повреждено. Прогресс восстановлен из резервной копии.")
			return parsed
	return {}

func _load_game() -> void:
	_reset_game_state()
	var path := _profile_save_path(active_profile_id)
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".bak"):
		for i in range(4):
			plots.append(_new_plot("Home", HOME_START_CELLS[i].x, HOME_START_CELLS[i].y, i))
		return
	var parsed := _read_save_dictionary(path)
	if parsed.is_empty():
		push_error("Could not load active farmer save or its backup.")
		return
	profile_name = str(parsed.get("profile_name", "Farmer"))
	coins = int(parsed.get("coins", 120))
	wood = int(parsed.get("wood", 142))
	gems = int(parsed.get("gems", 12))
	animal_state = parsed.get("animal_state", {"dog_happiness": 70, "cow_ready_at": 0, "hen_ready_at": 0, "waterwheel_last_used": 0})
	quest_progress = parsed.get("quest_progress", {"planted": 0, "harvested": 0, "restored": 0, "produced": 0, "sold": 0})
	claimed_tasks = parsed.get("claimed_tasks", [])
	settings = parsed.get("settings", {"reduce_animations": false, "show_build_grid": true})
	mail_claimed = bool(parsed.get("mail_claimed", false))
	last_neighbor_gift_at = int(parsed.get("last_neighbor_gift_at", 0))
	last_daily_reward_at = int(parsed.get("last_daily_reward_at", 0))
	last_tree_harvest_at = int(parsed.get("last_tree_harvest_at", 0))
	xp = int(parsed.get("xp", 0))
	estate_points = maxi(0, int(parsed.get("estate_points", 1 + maxi(0, int(parsed.get("level", 1)) - 1))))
	level = maxi(1, int(parsed.get("level", 1)))
	selected_crop = str(parsed.get("selected_crop", "Turnip"))
	selected_plot = int(parsed.get("selected_plot", 0))
	var loaded_plots: Variant = parsed.get("plots", [])
	if loaded_plots is Array:
		plots = loaded_plots
	inventory = parsed.get("inventory", {})
	buildings = parsed.get("buildings", {})
	unlocked_areas = parsed.get("unlocked_areas", {"Home": true})
	unlocked_areas["Home"] = true
	if plots.is_empty():
		for i in range(HOME_START_CELLS.size()):
			var start_cell: Vector2i = HOME_START_CELLS[i]
			plots.append(_new_plot("Home", start_cell.x, start_cell.y, i))
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		if not plot.has("area"):
			plot["area"] = "Home"
		var plot_area := str(plot.get("area", "Home"))
		if not plot.has("slot"):
			plot["slot"] = i if (i < HOME_START_CELLS.size() and plot_area == "Home") else -1
		if i < HOME_START_CELLS.size() and plot_area == "Home" and int(plot.get("slot", -1)) >= 0:
			plot["slot"] = i
			plot["cell_x"] = HOME_START_CELLS[i].x
			plot["cell_y"] = HOME_START_CELLS[i].y
		elif not plot.has("cell_x") or not plot.has("cell_y") or int(plot.get("cell_x", -1)) < 0 or int(plot.get("cell_y", -1)) < 0:
			var migration_cell := _find_free_cell_in_area(plot_area, i)
			if migration_cell == Vector2i(-1, -1):
				migration_cell = HOME_START_CELLS[i % HOME_START_CELLS.size()]
			plot["cell_x"] = migration_cell.x
			plot["cell_y"] = migration_cell.y
		if not plot.has("ready_at"):
			plot["ready_at"] = 0
		if not plot.has("planted_at"):
			var old_crop := str(plot.get("crop", ""))
			var old_duration := int(CROPS.get(old_crop, {"seconds": 120})["seconds"])
			plot["planted_at"] = maxi(0, int(plot.get("ready_at", 0)) - old_duration)
		plots[i] = plot
	# Older saves had only four starter beds. Add the two illustrated empty
	# beds without touching any already planted crops or player inventory.
	for slot in range(HOME_START_CELLS.size()):
		var slot_exists := false
		for existing_plot in plots:
			if str(existing_plot.get("area", "Home")) == "Home" and int(existing_plot.get("slot", -1)) == slot:
				slot_exists = true
				break
		if not slot_exists:
			var cell: Vector2i = HOME_START_CELLS[slot]
			plots.append(_new_plot("Home", cell.x, cell.y, slot))
	for building_id in buildings.keys():
		var building: Dictionary = buildings[building_id]
		if bool(building.get("backdrop", false)):
			continue
		if not building.has("cell_x") or not building.has("cell_y") or int(building.get("cell_x", -1)) < 0:
			var target_area := str(building.get("area", "Home"))
			var target_cell := _find_free_cell_in_area(target_area)
			if target_cell == Vector2i(-1, -1):
				for area in AREAS:
					var candidate_area := str(area["id"])
					if bool(unlocked_areas.get(candidate_area, false)):
						target_cell = _find_free_cell_in_area(candidate_area)
						if target_cell != Vector2i(-1, -1):
							target_area = candidate_area
							break
			if target_cell != Vector2i(-1, -1):
				building["cell_x"] = target_cell.x
				building["cell_y"] = target_cell.y
				building["area"] = target_area
		if not building.has("active_recipe_id"):
			var choices: Array = BUILDING_RECIPES.get(str(building_id), [])
			if not choices.is_empty():
				building["active_recipe_id"] = str(choices[0]["id"])
		buildings[building_id] = building
	if not CROPS.has(selected_crop) or int(CROPS[selected_crop]["level"]) > level:
		selected_crop = "Turnip"
	selected_plot = clampi(selected_plot, 0, maxi(0, plots.size() - 1))

func _reset_game_state() -> void:
	profile_name = "Farmer"
	coins = 120
	wood = 142
	gems = 12
	animal_state = {"dog_happiness": 70, "cow_ready_at": 0, "hen_ready_at": 0, "waterwheel_last_used": 0}
	quest_progress = {"planted": 0, "harvested": 0, "restored": 0, "produced": 0, "sold": 0}
	claimed_tasks = []
	settings = {"reduce_animations": false, "show_build_grid": true}
	mail_claimed = false
	last_neighbor_gift_at = 0
	last_daily_reward_at = 0
	last_tree_harvest_at = 0
	xp = 0
	estate_points = 1
	level = 1
	selected_crop = "Turnip"
	selected_plot = 0
	selected_building_id = ""
	placement_mode = ""
	placement_area = ""
	pending_building_id = ""
	plots.clear()
	inventory.clear()
	buildings.clear()
	unlocked_areas = {"Home": true}

func _exit_tree() -> void:
	if app_started:
		_save_game()
