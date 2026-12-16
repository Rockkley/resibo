extends Control

const FarmArt = preload("res://scripts/farm_art.gd")
const SAVE_PATH := "user://savegame.json"

const CROPS := {
	"Turnip": {"name": "Turnip", "level": 1, "seed": 4, "sell": 18, "seconds": 120},
	"Carrot": {"name": "Carrot", "level": 2, "seed": 7, "sell": 34, "seconds": 240},
	"Potato": {"name": "Potato", "level": 3, "seed": 10, "sell": 58, "seconds": 420},
	"Wheat": {"name": "Wheat", "level": 4, "seed": 14, "sell": 84, "seconds": 600},
	"Tomato": {"name": "Tomato", "level": 5, "seed": 20, "sell": 120, "seconds": 900},
	"Corn": {"name": "Corn", "level": 6, "seed": 27, "sell": 165, "seconds": 1200},
	"Pumpkin": {"name": "Pumpkin", "level": 7, "seed": 35, "sell": 230, "seconds": 1800},
	"Strawberry": {"name": "Strawberry", "level": 8, "seed": 45, "sell": 310, "seconds": 2400},
	"Sunflower": {"name": "Sunflower", "level": 9, "seed": 55, "sell": 390, "seconds": 3000},
	"Grape": {"name": "Grape", "level": 10, "seed": 70, "sell": 520, "seconds": 4200},
	"Moonberry": {"name": "Moonberry", "level": 12, "seed": 90, "sell": 700, "seconds": 5400},
	"Crystalroot": {"name": "Crystalroot", "level": 15, "seed": 120, "sell": 980, "seconds": 7200}
}

const AREAS := [
	{"id": "Home", "name": "Homestead", "level": 1, "cost": 0, "capacity": 6, "description": "The original farmstead. A few beds, the cottage and the old barn."},
	{"id": "Meadow", "name": "Meadow", "level": 3, "cost": 700, "capacity": 6, "description": "A sunny open field with room for six more beds."},
	{"id": "Orchard", "name": "Old Orchard", "level": 6, "cost": 2500, "capacity": 6, "description": "An overgrown orchard. Clear the ground and turn it into productive land."},
	{"id": "Riverside", "name": "Riverside", "level": 9, "cost": 7000, "capacity": 6, "description": "Rich riverside soil, ideal for large crops and workshops."},
	{"id": "Highlands", "name": "Highlands", "level": 13, "cost": 16000, "capacity": 6, "description": "A remote terrace with rare soil and space for advanced farming."}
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
	"Flour": "Flour", "Bread": "Bread", "Jam": "Berry Jam",
	"Oil": "Sunflower Oil", "Preserves": "Vegetable Preserves", "Essence": "Moon Essence"
}

const CHAPTERS := [
	{"level": 1, "title": "A New Beginning", "text": "The old farm is yours. Start with the homestead, grow a few crops and rebuild what time has taken."},
	{"level": 3, "title": "Beyond the Fence", "text": "The meadow is open. There is finally enough room to expand the farm and grow something more ambitious."},
	{"level": 5, "title": "The Village Returns", "text": "The first workshops are running. The villagers have started visiting again, looking for flour and fresh bread."},
	{"level": 9, "title": "A Working Estate", "text": "The riverside has been reclaimed. Your farm is becoming a small production estate."},
	{"level": 13, "title": "The Old Highlands", "text": "The high terraces are yours. Strange roots grow here, and the old machines beneath the land are stirring."}
]

var profile_name := ""
var coins := 120
var xp := 0
var level := 1
var selected_crop := "Turnip"
var selected_plot := 0
var plots: Array = []
var inventory: Dictionary = {}
var buildings: Dictionary = {}
var unlocked_areas: Dictionary = {"Home": true}
var status_text := "Welcome to the homestead. Choose a plot and plant your first crop."
var ui: Dictionary = {}
var tick_elapsed := 0.0

func _ready() -> void:
	_load_game()
	_build_ui()
	_refresh()

func _process(delta: float) -> void:
	tick_elapsed += delta
	if tick_elapsed < 1.0:
		return
	tick_elapsed = 0.0
	_refresh_clock()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#202c25")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 16
	root.offset_right = -16
	root.offset_top = 10
	root.offset_bottom = -10
	root.add_theme_constant_override("separation", 7)
	add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 54
	root.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_box)
	var title := _label(title_box, "RUST & ROOTS", 25)
	title.add_theme_color_override("font_color", Color("#e9c17b"))
	var subtitle := _label(title_box, "A FARMING AND PRODUCTION STORY", 9)
	subtitle.add_theme_color_override("font_color", Color("#a9b99d"))

	ui["stats"] = _label(header, "", 14)
	ui["stats"].vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ui["stats"].custom_minimum_size.x = 330
	var profile_edit := LineEdit.new()
	profile_edit.placeholder_text = "Farmer name"
	profile_edit.custom_minimum_size = Vector2(125, 38)
	profile_edit.text = profile_name
	header.add_child(profile_edit)
	ui["profile_edit"] = profile_edit
	_button(header, "Save name", _set_profile_name)

	var nav := HBoxContainer.new()
	nav.custom_minimum_size.y = 42
	nav.add_theme_constant_override("separation", 6)
	root.add_child(nav)
	var pages := TabContainer.new()
	pages.tabs_visible = false
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(pages)
	ui["pages"] = pages

	var tab_names := ["Farm", "Land", "Workshops", "Storage", "Market"]
	for i in range(tab_names.size()):
		var tab_button := _button(nav, tab_names[i], _show_tab.bind(i))
		tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui["nav_" + str(i)] = tab_button

	_build_farm_page(pages)
	_build_land_page(pages)
	_build_workshop_page(pages)
	_build_storage_page(pages)
	_build_market_page(pages)

	ui["status"] = _label(root, "", 11)
	ui["status"].custom_minimum_size.y = 23
	ui["status"].add_theme_color_override("font_color", Color("#e2c88e"))

func _build_farm_page(pages: TabContainer) -> void:
	var page := HBoxContainer.new()
	page.name = "Farm"
	page.add_theme_constant_override("separation", 12)
	pages.add_child(page)
	pages.set_tab_title(pages.get_tab_count() - 1, "Farm")

	var art_panel := PanelContainer.new()
	art_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art_panel.custom_minimum_size = Vector2(690, 475)
	page.add_child(art_panel)
	var art := FarmArt.new()
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.plot_pressed.connect(_on_plot_pressed)
	art_panel.add_child(art)
	ui["farm_art"] = art

	var side := PanelContainer.new()
	side.custom_minimum_size.x = 360
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(side)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 7)
	side.add_child(body)
	ui["farm_plot_title"] = _label(body, "SELECTED PLOT", 18)
	ui["farm_plot_info"] = _label(body, "", 12)
	var crop_title := _label(body, "AVAILABLE SEEDS", 13)
	crop_title.add_theme_color_override("font_color", Color("#e8c17a"))
	var crop_scroll := ScrollContainer.new()
	crop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	crop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(crop_scroll)
	var crop_grid := GridContainer.new()
	crop_grid.columns = 2
	crop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crop_grid.add_theme_constant_override("h_separation", 6)
	crop_grid.add_theme_constant_override("v_separation", 5)
	crop_scroll.add_child(crop_grid)
	for crop_id in CROPS.keys():
		var crop_button := _button(crop_grid, crop_id, _select_crop.bind(crop_id))
		crop_button.custom_minimum_size = Vector2(160, 36)
		ui["crop_" + crop_id] = crop_button
	ui["farm_action"] = _button(body, "Plant selected seed", _act_on_selected_plot)
	ui["farm_action"].custom_minimum_size.y = 46
	ui["farm_hint"] = _label(body, "", 10)

func _build_land_page(pages: TabContainer) -> void:
	var page := ScrollContainer.new()
	page.name = "Land"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages.add_child(page)
	pages.set_tab_title(pages.get_tab_count() - 1, "Land")
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	page.add_child(list)
	ui["land_list"] = list

func _build_workshop_page(pages: TabContainer) -> void:
	var page := ScrollContainer.new()
	page.name = "Workshops"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages.add_child(page)
	pages.set_tab_title(pages.get_tab_count() - 1, "Workshops")
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	page.add_child(list)
	ui["workshop_list"] = list
	ui["building_status_labels"] = {}

func _build_storage_page(pages: TabContainer) -> void:
	var page := ScrollContainer.new()
	page.name = "Storage"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages.add_child(page)
	pages.set_tab_title(pages.get_tab_count() - 1, "Storage")
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	page.add_child(list)
	ui["storage_list"] = list

func _build_market_page(pages: TabContainer) -> void:
	var page := ScrollContainer.new()
	page.name = "Market"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages.add_child(page)
	pages.set_tab_title(pages.get_tab_count() - 1, "Market")
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	page.add_child(list)
	ui["market_list"] = list

func _label(parent: Node, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f1e8d1"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Node, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 34
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("#f7efd9"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#506d4c")
	normal.border_color = Color("#819268")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 7
	normal.content_margin_right = 7
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#66865b")
	button.add_theme_stylebox_override("hover", hover)
	var disabled := normal.duplicate()
	disabled.bg_color = Color("#424a3e")
	button.add_theme_stylebox_override("disabled", disabled)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _show_tab(index: int) -> void:
	ui["pages"].current_tab = index
	if index == 1:
		_refresh_land()
	elif index == 2:
		_refresh_workshops()
	elif index == 3:
		_refresh_storage()
	elif index == 4:
		_refresh_market()

func _select_crop(crop_id: String) -> void:
	if not CROPS.has(crop_id):
		return
	if int(CROPS[crop_id]["level"]) > level:
		status_text = "This seed unlocks at level " + str(CROPS[crop_id]["level"]) + "."
		_refresh()
		return
	selected_crop = crop_id
	status_text = str(CROPS[crop_id]["name"]) + " selected."
	_refresh()

func _on_plot_pressed(index: int) -> void:
	selected_plot = index
	_refresh()
	var plot: Dictionary = plots[index]
	if str(plot.get("crop", "")) == "":
		status_text = "Empty bed selected. Choose a seed and plant it."
	elif _plot_ready(plot):
		status_text = "The crop is ready to harvest."
	else:
		status_text = "The crop is growing. You can return later."
	_refresh()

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
		status_text = "You have not unlocked this crop yet."
		_refresh()
		return
	var plot: Dictionary = plots[index]
	if str(plot.get("crop", "")) != "":
		status_text = "This bed is occupied. Harvest the crop first."
		_refresh()
		return
	var price := int(crop["seed"])
	if coins < price:
		status_text = "Not enough coins for seeds. You need " + str(price) + "."
		_refresh()
		return
	coins -= price
	plot["crop"] = selected_crop
	plot["ready_at"] = int(Time.get_unix_time_from_system()) + int(crop["seconds"])
	plot["harvested"] = false
	plots[index] = plot
	selected_plot = index
	status_text = selected_crop + " planted. Growth time: " + _format_time(int(crop["seconds"])) + "."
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
	plot["crop"] = ""
	plot["ready_at"] = 0
	plot["harvested"] = false
	plots[index] = plot
	status_text = "Harvest collected: 1 " + crop_id + ". It is now in storage."
	_save_game()
	_refresh()

func _refresh_clock() -> void:
	if ui.is_empty():
		return
	if ui.has("farm_art"):
		ui["farm_art"].set_farm_state(plots, selected_plot, _built_building_names())
	_refresh_header()
	_refresh_plot_panel()
	var building_labels: Dictionary = ui.get("building_status_labels", {})
	for building_id in building_labels.keys():
		var label: Label = building_labels[building_id]
		if is_instance_valid(label):
			label.text = _building_status(str(building_id))

func _refresh() -> void:
	if ui.is_empty():
		return
	_refresh_header()
	_refresh_farm()
	_refresh_land()
	_refresh_workshops()
	_refresh_storage()
	_refresh_market()
	ui["status"].text = status_text

func _refresh_header() -> void:
	var threshold := _xp_to_next()
	ui["stats"].text = "LEVEL " + str(level) + "   XP " + str(xp) + "/" + str(threshold) + "   COINS " + str(coins)

func _refresh_farm() -> void:
	if ui.has("farm_art"):
		ui["farm_art"].set_farm_state(plots, selected_plot, _built_building_names())
	_refresh_plot_panel()
	for crop_key in CROPS.keys():
		var crop_id: String = str(crop_key)
		var button: Button = ui["crop_" + crop_id]
		var required: int = int(CROPS[crop_id]["level"])
		var unlocked: bool = required <= level
		button.disabled = not unlocked
		var caption: String = crop_id + " · " + _format_time(int(CROPS[crop_id]["seconds"]))
		if not unlocked:
			caption += " · L" + str(required)
		elif selected_crop == crop_id:
			caption = "✓ " + caption
		button.text = caption
	ui["farm_hint"].text = "Seeds cost coins. Harvested crops go to storage; sell them or use them in a workshop."

func _refresh_plot_panel() -> void:
	if not ui.has("farm_plot_info") or plots.is_empty():
		return
	if selected_plot < 0 or selected_plot >= plots.size():
		selected_plot = 0
	var plot: Dictionary = plots[selected_plot]
	var crop_id := str(plot.get("crop", ""))
	if crop_id == "":
		ui["farm_plot_title"].text = "BED " + str(selected_plot + 1) + " · EMPTY"
		ui["farm_plot_info"].text = "This bed is ready for planting. Selected seed: " + selected_crop + ". Seed cost: " + str(CROPS[selected_crop]["seed"]) + " coins."
		ui["farm_action"].text = "Plant " + selected_crop
		ui["farm_action"].disabled = false
	else:
		var remaining := maxi(0, int(plot.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))
		ui["farm_plot_title"].text = "BED " + str(selected_plot + 1) + " · " + crop_id.to_upper()
		if remaining == 0:
			ui["farm_plot_info"].text = "Harvest ready. Collect it to storage, then sell it or process it."
			ui["farm_action"].text = "Harvest " + crop_id
			ui["farm_action"].disabled = false
		else:
			ui["farm_plot_info"].text = "Growing: " + _format_time(remaining) + " remaining."
			ui["farm_action"].text = "Growing · " + _format_time(remaining)
			ui["farm_action"].disabled = true

func _refresh_land() -> void:
	var list: VBoxContainer = ui["land_list"]
	_clear_children(list)
	var heading := _label(list, "EXPAND THE FARM", 20)
	heading.add_theme_color_override("font_color", Color("#e9c17b"))
	_label(list, "Unlock new parts of the estate, then build individual garden beds there. Each area has a limited number of beds.", 12)
	for area in AREAS:
		var area_id := str(area["id"])
		var unlocked := bool(unlocked_areas.get(area_id, false))
		var built := _beds_in_area(area_id)
		var capacity := int(area["capacity"])
		var card := PanelContainer.new()
		list.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 5)
		card.add_child(body)
		var line := HBoxContainer.new()
		body.add_child(line)
		var title := _label(line, str(area["name"]), 17)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var state := "OPEN" if unlocked else "LOCKED · LEVEL " + str(area["level"])
		_label(line, state, 11)
		_label(body, str(area["description"]), 11)
		_label(body, "Garden beds: " + str(built) + " / " + str(capacity), 12)
		var actions := HBoxContainer.new()
		body.add_child(actions)
		if not unlocked:
			var unlock := _button(actions, "Unlock · " + str(area["cost"]) + " coins", _unlock_area.bind(area_id))
			unlock.disabled = level < int(area["level"]) or coins < int(area["cost"])
		elif built < capacity:
			var price := _bed_cost(area_id)
			var build := _button(actions, "Build garden bed · " + str(price) + " coins", _build_bed.bind(area_id))
			build.disabled = coins < price
		else:
			_label(actions, "All beds built", 11)

func _refresh_workshops() -> void:
	var list: VBoxContainer = ui["workshop_list"]
	_clear_children(list)
	ui["building_status_labels"] = {}
	var heading := _label(list, "PRODUCTION BUILDINGS", 20)
	heading.add_theme_color_override("font_color", Color("#e9c17b"))
	_label(list, "Turn harvested crops into goods. Production takes time; collect the finished goods and sell them at the market. Upgrades shorten production time and increase output.", 12)
	for building_id in RECIPES.keys():
		var recipe: Dictionary = RECIPES[building_id]
		var card := PanelContainer.new()
		list.add_child(card)
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 5)
		card.add_child(body)
		var header := HBoxContainer.new()
		body.add_child(header)
		var title := _label(header, str(recipe["name"]), 17)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var required := int(recipe["level"])
		var built: bool = buildings.has(building_id)
		var state := "BUILT" if built else ("LOCKED · LEVEL " + str(required) if level < required else "AVAILABLE")
		_label(header, state, 11)
		_label(body, str(recipe["description"]), 11)
		var ingredients := _format_inputs(recipe["inputs"])
		_label(body, "Recipe: " + ingredients + "  →  " + str(recipe["product_name"]) + "  ·  Sale price " + str(recipe["value"]) + " coins", 12)
		var status := _label(body, _building_status(building_id), 12)
		ui["building_status_labels"][building_id] = status
		var actions := HBoxContainer.new()
		body.add_child(actions)
		if not built:
			var build_button := _button(actions, "Build · " + str(recipe["cost"]) + " coins", _build_building.bind(building_id))
			build_button.disabled = level < required or coins < int(recipe["cost"])
		else:
			var building: Dictionary = buildings[building_id]
			var running := bool(building.get("running", false))
			if running and int(building.get("ready_at", 0)) <= int(Time.get_unix_time_from_system()):
				_button(actions, "Collect product", _claim_product.bind(building_id))
			elif running:
				var wait := _button(actions, "In production", _claim_product.bind(building_id))
				wait.disabled = true
			else:
				var start := _button(actions, "Start production", _start_production.bind(building_id))
				start.disabled = not _has_inputs(recipe["inputs"])
			var building_level := int(building.get("level", 1))
			var upgrade_cost := int(recipe["upgrade"]) * building_level
			var upgrade := _button(actions, "Upgrade to L" + str(building_level + 1) + " · " + str(upgrade_cost), _upgrade_building.bind(building_id))
			upgrade.disabled = building_level >= 3 or coins < upgrade_cost

func _refresh_storage() -> void:
	var list: VBoxContainer = ui["storage_list"]
	_clear_children(list)
	var heading := _label(list, "STORAGE", 20)
	heading.add_theme_color_override("font_color", Color("#e9c17b"))
	_label(list, "Raw crops and processed goods are stored separately. Raw crops can be sold directly or used as workshop ingredients.", 12)
	_label(list, "HARVESTED CROPS", 14)
	var found := false
	for crop_id in CROPS.keys():
		var count := int(inventory.get(crop_id, 0))
		if count > 0:
			found = true
			_label(list, crop_id + "   × " + str(count) + "   ·   Direct sale: " + str(int(CROPS[crop_id]["sell"]) * count) + " coins", 13)
	if not found:
		_label(list, "No harvested crops stored.", 11)
	_label(list, "PROCESSED GOODS", 14)
	var goods_found := false
	for product_id in PRODUCT_NAMES.keys():
		var count := int(inventory.get(product_id, 0))
		if count > 0:
			goods_found = true
			var price := _product_price(product_id)
			_label(list, str(PRODUCT_NAMES[product_id]) + "   × " + str(count) + "   ·   " + str(price) + " coins each", 13)
	if not goods_found:
		_label(list, "No finished goods yet. Build a workshop and start production.", 11)

func _refresh_market() -> void:
	var list: VBoxContainer = ui["market_list"]
	_clear_children(list)
	var heading := _label(list, "VILLAGE MARKET", 20)
	heading.add_theme_color_override("font_color", Color("#e9c17b"))
	_label(list, "Sell harvested crops for quick money, or sell finished products for a higher return.", 12)
	_label(list, "RAW CROPS", 14)
	for crop_id in CROPS.keys():
		var count := int(inventory.get(crop_id, 0))
		if count <= 0:
			continue
		var row := HBoxContainer.new()
		list.add_child(row)
		var info := _label(row, crop_id + " × " + str(count) + "   ·   " + str(int(CROPS[crop_id]["sell"]) * count) + " coins", 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_button(row, "Sell all", _sell_crop.bind(crop_id))
	_label(list, "FINISHED PRODUCTS", 14)
	for product_id in PRODUCT_NAMES.keys():
		var count := int(inventory.get(product_id, 0))
		if count <= 0:
			continue
		var row := HBoxContainer.new()
		list.add_child(row)
		var info := _label(row, str(PRODUCT_NAMES[product_id]) + " × " + str(count) + "   ·   " + str(_product_price(product_id) * count) + " coins", 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_button(row, "Sell all", _sell_product.bind(product_id))
	if _inventory_is_empty():
		_label(list, "Nothing to sell yet. Harvest a crop or collect a finished product first.", 12)

func _unlock_area(area_id: String) -> void:
	var area := _get_area(area_id)
	if area.is_empty() or unlocked_areas.get(area_id, false):
		return
	if level < int(area["level"]) or coins < int(area["cost"]):
		status_text = "You do not meet the level or coin requirement."
		_refresh()
		return
	coins -= int(area["cost"])
	unlocked_areas[area_id] = true
	status_text = str(area["name"]) + " has been unlocked. You can now build garden beds there."
	_save_game()
	_refresh()

func _build_bed(area_id: String) -> void:
	var area := _get_area(area_id)
	if area.is_empty() or not bool(unlocked_areas.get(area_id, false)):
		return
	if _beds_in_area(area_id) >= int(area["capacity"]):
		status_text = "There is no room for another bed in this area."
		_refresh()
		return
	var price := _bed_cost(area_id)
	if coins < price:
		status_text = "Not enough coins to build this garden bed."
		_refresh()
		return
	coins -= price
	plots.append(_new_plot(area_id))
	selected_plot = plots.size() - 1
	status_text = "A new garden bed has been built in " + str(area["name"]) + "."
	_save_game()
	_refresh()

func _bed_cost(area_id: String) -> int:
	return 120 + _beds_in_area(area_id) * 80

func _beds_in_area(area_id: String) -> int:
	var count := 0
	for plot in plots:
		if str(plot.get("area", "Home")) == area_id:
			count += 1
	return count

func _build_building(building_id: String) -> void:
	var recipe: Dictionary = RECIPES[building_id]
	if buildings.has(building_id):
		return
	if level < int(recipe["level"]) or coins < int(recipe["cost"]):
		status_text = "This building is not available yet or costs more than you have."
		_refresh()
		return
	coins -= int(recipe["cost"])
	buildings[building_id] = {"level": 1, "running": false, "ready_at": 0}
	status_text = str(recipe["name"]) + " built. You can now process crops here."
	_save_game()
	_refresh()

func _start_production(building_id: String) -> void:
	if not buildings.has(building_id):
		return
	var recipe: Dictionary = RECIPES[building_id]
	var building: Dictionary = buildings[building_id]
	if bool(building.get("running", false)):
		status_text = "This building is already producing."
		_refresh()
		return
	if not _has_inputs(recipe["inputs"]):
		status_text = "Not enough ingredients. Required: " + _format_inputs(recipe["inputs"]) + "."
		_refresh()
		return
	for item_id in recipe["inputs"].keys():
		inventory[item_id] = int(inventory.get(item_id, 0)) - int(recipe["inputs"][item_id])
	var building_level := int(building.get("level", 1))
	var duration := int(float(recipe["seconds"]) * pow(0.85, building_level - 1))
	building["running"] = true
	building["ready_at"] = int(Time.get_unix_time_from_system()) + duration
	buildings[building_id] = building
	status_text = str(recipe["name"]) + " started. It will finish in " + _format_time(duration) + "."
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
	var recipe: Dictionary = RECIPES[building_id]
	var amount := 2 if int(building.get("level", 1)) >= 3 else 1
	var product_id := str(recipe["product"])
	inventory[product_id] = int(inventory.get(product_id, 0)) + amount
	building["running"] = false
	building["ready_at"] = 0
	buildings[building_id] = building
	status_text = "Collected " + str(amount) + " " + str(recipe["product_name"]) + ". It is ready to sell."
	_save_game()
	_refresh()

func _upgrade_building(building_id: String) -> void:
	if not buildings.has(building_id):
		return
	var recipe: Dictionary = RECIPES[building_id]
	var building: Dictionary = buildings[building_id]
	var old_level := int(building.get("level", 1))
	if old_level >= 3:
		status_text = "This building is already fully upgraded."
		_refresh()
		return
	if bool(building.get("running", false)):
		status_text = "Wait until production is finished before upgrading."
		_refresh()
		return
	var price := int(recipe["upgrade"]) * old_level
	if coins < price:
		status_text = "Not enough coins for this upgrade."
		_refresh()
		return
	coins -= price
	building["level"] = old_level + 1
	buildings[building_id] = building
	status_text = str(recipe["name"]) + " upgraded to level " + str(old_level + 1) + ". Production is faster."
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

func _building_status(building_id: String) -> String:
	if not buildings.has(building_id):
		return "Not built"
	var building: Dictionary = buildings[building_id]
	var building_level := int(building.get("level", 1))
	if bool(building.get("running", false)):
		var remaining := maxi(0, int(building.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))
		if remaining <= 0:
			return "Production complete · ready to collect · Level " + str(building_level)
		return "In production · " + _format_time(remaining) + " remaining · Level " + str(building_level)
	return "Idle · Level " + str(building_level) + " · Next upgrade improves output and speed"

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
	var gained_xp := maxi(1, int(earned / 5))
	xp += gained_xp
	var levels_gained := 0
	while xp >= _xp_to_next():
		xp -= _xp_to_next()
		level += 1
		levels_gained += 1
	status_text = "Sold " + str(count) + " " + item_name + " for " + str(earned) + " coins. +" + str(gained_xp) + " XP."
	if levels_gained > 0:
		status_text += " Level up! New level: " + str(level) + "."
	_save_game()

func _product_price(product_id: String) -> int:
	for recipe in RECIPES.values():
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

func _new_plot(area_id: String) -> Dictionary:
	return {"area": area_id, "crop": "", "ready_at": 0, "harvested": false}

func _save_game() -> void:
	var data := {
		"profile_name": profile_name,
		"coins": coins,
		"xp": xp,
		"level": level,
		"selected_crop": selected_crop,
		"selected_plot": selected_plot,
		"plots": plots,
		"inventory": inventory,
		"buildings": buildings,
		"unlocked_areas": unlocked_areas
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		for i in range(4):
			plots.append(_new_plot("Home"))
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	profile_name = str(parsed.get("profile_name", ""))
	coins = int(parsed.get("coins", 120))
	xp = int(parsed.get("xp", 0))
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
		for i in range(4):
			plots.append(_new_plot("Home"))
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		if not plot.has("area"):
			plot["area"] = "Home"
		if not plot.has("ready_at"):
			plot["ready_at"] = 0
		plots[i] = plot
	if not CROPS.has(selected_crop) or int(CROPS[selected_crop]["level"]) > level:
		selected_crop = "Turnip"
	selected_plot = clampi(selected_plot, 0, maxi(0, plots.size() - 1))

func _exit_tree() -> void:
	_save_game()
