extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke")

func _run_smoke() -> void:
	# Проверяем соответствие runtime-грядок координатам грядок, нарисованных в SVG-фоне.
	var farm_source := FileAccess.get_file_as_string("res://assets/farm_world.svg")
	var bed_positions := [
		Vector2(800, 610), Vector2(360, 635), Vector2(570, 700),
		Vector2(800, 775), Vector2(1030, 700), Vector2(1190, 690)
	]
	for bed_position in bed_positions:
		if not farm_source.contains("translate(%d %d)" % [int(bed_position.x), int(bed_position.y)]):
			push_error("SMOKE: runtime garden-bed coordinates do not match the static farm background.")
			quit(1)
			return
	if not farm_source.contains("<!-- barn at left -->\n<g transform=\"translate(0 200)\">"):
		push_error("SMOKE: barn has not been separated from the farmhouse footprint.")
		quit(1)
		return
	var farm_script_source := FileAccess.get_file_as_string("res://scripts/farm_art.gd")
	if not farm_script_source.contains('"position": Vector2(300, 680), "scale": 0.84'):
		push_error("SMOKE: oak tree still overlaps the relocated barn area.")
		quit(1)
		return
	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("SMOKE: main scene could not be loaded.")
		quit(1)
		return

	var game: Control = packed.instantiate() as Control
	root.add_child(game)
	await process_frame
	game.set("active_profile_id", "")
	game.set("app_started", false)
	game.call("_show_profile_lobby")
	await create_timer(1.1).timeout
	if bool(game.get("app_started")):
		push_error("SMOKE: profile lobby unexpectedly entered a farm.")
		quit(1)
		return

	game.call("_create_profile", "First Farmer")
	await process_frame
	var first_id := str(game.get("active_profile_id"))
	game.set("coins", 333)
	game.call("_save_game")
	game.call("_create_profile", "Second Farmer")
	await process_frame
	var second_id := str(game.get("active_profile_id"))
	if first_id == second_id or int(game.get("coins")) != 120:
		push_error("SMOKE: new farmer profile was not independent.")
		quit(1)
		return
	game.set("coins", 777)
	game.call("_save_game")
	game.queue_free()
	await process_frame

	var relaunched: Control = packed.instantiate() as Control
	root.add_child(relaunched)
	await process_frame
	if str(relaunched.get("active_profile_id")) != second_id or str(relaunched.get("profile_name")) != "Second Farmer" or int(relaunched.get("coins")) != 777:
		push_error("SMOKE: active profile did not restore automatically.")
		quit(1)
		return
	relaunched.call("_start_profile", first_id)
	await process_frame
	if str(relaunched.get("profile_name")) != "First Farmer" or int(relaunched.get("coins")) != 333:
		push_error("SMOKE: switching profiles leaked player progress.")
		quit(1)
		return
	relaunched.call("_start_profile", second_id)
	await process_frame
	var ui: Dictionary = relaunched.get("ui")
	if not ui.has("popup_panel"):
		push_error("SMOKE: profile startup did not construct popup UI.")
		quit(1)
		return
	# Верхний HUD обязан оставаться компактным: длинные подписи не должны переноситься по буквам.
	await process_frame
	var header_panel := ui.get("header_panel") as PanelContainer
	var header_stats := ui.get("header_stats") as HBoxContainer
	if header_panel == null:
		push_error("SMOKE: top HUD panel is missing.")
		quit(1)
		return
	if header_panel.size.y > 96.0:
		push_error("SMOKE: top HUD expanded vertically instead of staying compact.")
		quit(1)
		return
	if header_stats == null or header_stats.size.x < 480.0:
		push_error("SMOKE: resource counters do not receive enough horizontal space.")
		quit(1)
		return
	var header_labels: Dictionary = ui.get("stat_labels", {})
	for label_key in ["level", "xp", "coins", "wood", "gems", "land"]:
		var header_label := header_labels.get(label_key) as Label
		if header_label == null or header_label.autowrap_mode != TextServer.AUTOWRAP_OFF:
			push_error("SMOKE: HUD label can wrap vertically: " + label_key)
			quit(1)
			return
	# Узкий landscape-экран должен сжимать HUD, а не выталкивать счётчики за край.
	relaunched.call("_apply_responsive_hud", 720.0)
	if float(ui["header_identity"].custom_minimum_size.x) > 126.1 or float(ui["header_avatar_frame"].custom_minimum_size.x) > 36.1:
		push_error("SMOKE: narrow-screen HUD did not enter its compact profile layout.")
		quit(1)
		return
	if float(ui["xp_bar"].custom_minimum_size.x) > 78.1:
		push_error("SMOKE: XP bar forced the profile column wider than its narrow-screen allocation.")
		quit(1)
		return
	var compact_chips: Dictionary = ui.get("stat_chips", {})
	var compact_chip_width := 0.0
	for chip in compact_chips.values():
		compact_chip_width += float(chip.custom_minimum_size.x)
	if compact_chip_width > 380.0:
		push_error("SMOKE: narrow-screen resource chips did not compact enough.")
		quit(1)
		return
	relaunched.call("_apply_responsive_hud", 1280.0)
	if float(ui["header_identity"].custom_minimum_size.x) < 189.0:
		push_error("SMOKE: HUD did not restore its wide-screen layout.")
		quit(1)
		return
	var farm_view := ui.get("farm_art") as Control
	await process_frame
	var expected_farm_zoom := minf(farm_view.size.x / 1600.0, farm_view.size.y / 900.0)
	if absf(float(farm_view.get("zoom")) - expected_farm_zoom) > 0.02:
		push_error("SMOKE: farm camera is not fitting the complete world to the available viewport.")
		quit(1)
		return
	var toolbar_buttons: Dictionary = ui.get("toolbar_buttons", {})
	for tab_id in ["Build", "Inventory", "Recipes", "Market", "Profile"]:
		if not toolbar_buttons.has(tab_id):
			push_error("SMOKE: reference navigation tab is missing: " + tab_id)
			quit(1)
			return
	var expected_toolbar_icons := {"Build": "build", "Inventory": "inventory", "Recipes": "recipes", "Market": "market", "Profile": "profile"}
	var reference_ui_indexes: Dictionary = relaunched.get("REFERENCE_UI_ICON_INDEX")
	for tab_id in expected_toolbar_icons.keys():
		var nav_button: Button = toolbar_buttons[tab_id]
		var nav_icon := nav_button.icon as AtlasTexture
		var sprite_index := int(reference_ui_indexes[expected_toolbar_icons[tab_id]])
		var expected_region := Vector2(float(sprite_index % 6) * 200.0, float(floori(float(sprite_index) / 6.0)) * 200.0)
		if nav_icon == null or nav_icon.atlas.get_width() != 1200 or nav_icon.region.position != expected_region:
			push_error("SMOKE: bottom navigation does not use the correct reference sprite: " + str(tab_id))
			quit(1)
			return
	var side_buttons: Dictionary = ui.get("left_rail_buttons", {})
	var top_buttons: Dictionary = ui.get("top_action_buttons", {})
	var camera_buttons: Dictionary = ui.get("camera_buttons", {})
	for entry in [
		[side_buttons, "Quests", "tasks"], [side_buttons, "Map", "map"], [side_buttons, "Achievements", "trophy"],
		[top_buttons, "Mail", "mail"], [top_buttons, "Neighbors", "friends"], [top_buttons, "Settings", "settings"],
		[camera_buttons, "camera_plus", "camera_plus"], [camera_buttons, "camera_minus", "camera_minus"], [camera_buttons, "camera_pan", "camera_pan"]
	]:
		var button_collection: Dictionary = entry[0]
		var action_id: String = str(entry[1])
		var icon_id: String = str(entry[2])
		var action_button: Button = button_collection.get(action_id)
		var sprite_index := int(reference_ui_indexes[icon_id])
		var expected_region := Vector2(float(sprite_index % 6) * 200.0, float(floori(float(sprite_index) / 6.0)) * 200.0)
		var action_icon := action_button.icon as AtlasTexture if action_button != null else null
		if action_icon == null or action_icon.region.position != expected_region:
			push_error("SMOKE: an interactive reference UI control is missing its independent sprite: " + action_id)
			quit(1)
			return
	if str(ui.get("popup_kind", "")) != "Seeds" or not bool(ui["popup_panel"].visible):
		push_error("SMOKE: the seed catalog was not opened with the selected empty bed at startup.")
		quit(1)
		return

	for popup_name in ["Seeds", "Land", "Build", "Workshops", "Склад", "Рынок", "Profile"]:
		relaunched.call("_open_popup", popup_name)
		await process_frame
		ui = relaunched.get("ui")
		var popup: PanelContainer = ui.get("popup_panel")
		if popup == null or not popup.visible:
			push_error("SMOKE: popup did not open: " + popup_name)
			quit(1)
			return

	var farm_texture := load("res://assets/farm_world.svg") as Texture2D
	var oak_tree_texture := load("res://assets/tree_oak.svg") as Texture2D
	var fence_texture := load("res://assets/fence_wood.svg") as Texture2D
	var flower_texture := load("res://assets/flower_white.svg") as Texture2D
	var grass_tuft_texture := load("res://assets/grass_tuft.svg") as Texture2D
	var lantern_texture := load("res://assets/lantern_wood.svg") as Texture2D
	var moss_texture := load("res://assets/moss_clump.svg") as Texture2D
	var wildflower_pink_texture := load("res://assets/wildflower_pink.svg") as Texture2D
	var wildflower_gold_texture := load("res://assets/wildflower_gold.svg") as Texture2D
	var wildflower_lavender_texture := load("res://assets/wildflower_lavender.svg") as Texture2D
	var farm_art_script := load("res://scripts/farm_art.gd")
	var crop_atlas := load("res://assets/crops_growth.svg") as Texture2D
	var extra_crop_atlas := load("res://assets/crops_extra.svg") as Texture2D
	var reference_ui_atlas := load("res://assets/reference_ui_atlas.svg") as Texture2D
	var reference_seed_atlas := load("res://assets/reference_seed_icons.svg") as Texture2D
	var buildings_atlas := load("res://assets/farm_buildings.svg") as Texture2D
	if farm_texture == null or farm_texture.get_width() != 1600 or farm_texture.get_height() != 900:
		push_error("SMOKE: the full isometric farm landscape did not load at 1600x900.")
		quit(1)
		return
	if oak_tree_texture == null or oak_tree_texture.get_width() != 240 or oak_tree_texture.get_height() != 260:
		push_error("SMOKE: the independently extracted oak sprite did not load at 240x260.")
		quit(1)
		return
	var tree_instances: Array = farm_art_script.get_script_constant_map().get("OAK_TREE_INSTANCES", [])
	if tree_instances.size() != 8:
		push_error("SMOKE: the farm does not render all eight independent oak instances.")
		quit(1)
		return
	if fence_texture == null or fence_texture.get_width() != 172 or fence_texture.get_height() != 100:
		push_error("SMOKE: the independently extracted wooden fence sprite did not load.")
		quit(1)
		return
	var fence_instances: Array = farm_art_script.get_script_constant_map().get("WOOD_FENCE_INSTANCES", [])
	if fence_instances.size() != 8:
		push_error("SMOKE: the farm does not render all eight independent fence segments.")
		quit(1)
		return
	var world_source := FileAccess.get_file_as_string("res://assets/farm_world.svg")
	if world_source.contains('href="#tree"') or world_source.contains('href="#fence"'):
		push_error("SMOKE: trees or fence segments are still baked into the background illustration.")
		quit(1)
		return
	if world_source.contains('href="#flower"') or world_source.contains('href="#grassTuft"') or world_source.contains('href="#lamp"'):
		push_error("SMOKE: decorative flora or lanterns are still baked into the background illustration.")
		quit(1)
		return
	if world_source.contains("translate(81 90)") or world_source.contains("translate(150 180)"):
		push_error("SMOKE: moss or tiny wildflower placements are still baked into the background illustration.")
		quit(1)
		return
	var moss_instances: Array = farm_art_script.get_script_constant_map().get("MOSS_INSTANCES", [])
	var wildflower_instances: Array = farm_art_script.get_script_constant_map().get("WILDFLOWER_INSTANCES", [])
	if moss_texture == null or moss_texture.get_width() != 48 or moss_texture.get_height() != 48 or moss_instances.size() != 42:
		push_error("SMOKE: the forty-two independent moss clumps are not configured correctly.")
		quit(1)
		return
	if wildflower_pink_texture == null or wildflower_gold_texture == null or wildflower_lavender_texture == null:
		push_error("SMOKE: one or more independent wildflower color sprites did not load.")
		quit(1)
		return
	if wildflower_pink_texture.get_width() != 24 or wildflower_pink_texture.get_height() != 32 or wildflower_gold_texture.get_width() != 24 or wildflower_gold_texture.get_height() != 32 or wildflower_lavender_texture.get_width() != 24 or wildflower_lavender_texture.get_height() != 32 or wildflower_instances.size() != 26:
		push_error("SMOKE: the twenty-six independent tiny wildflowers are not configured correctly.")
		quit(1)
		return
	var flower_instances: Array = farm_art_script.get_script_constant_map().get("FLOWER_INSTANCES", [])
	var grass_instances: Array = farm_art_script.get_script_constant_map().get("GRASS_TUFT_INSTANCES", [])
	var lantern_instances: Array = farm_art_script.get_script_constant_map().get("LANTERN_INSTANCES", [])
	if flower_texture == null or flower_texture.get_width() != 96 or flower_texture.get_height() != 96 or flower_instances.size() != 12:
		push_error("SMOKE: the twelve independent flower sprites are not configured correctly.")
		quit(1)
		return
	if grass_tuft_texture == null or grass_tuft_texture.get_width() != 72 or grass_tuft_texture.get_height() != 72 or grass_instances.size() != 5:
		push_error("SMOKE: the five independent grass tuft sprites are not configured correctly.")
		quit(1)
		return
	if lantern_texture == null or lantern_texture.get_width() != 72 or lantern_texture.get_height() != 128 or lantern_instances.size() != 4:
		push_error("SMOKE: the four independent lantern sprites are not configured correctly.")
		quit(1)
		return
	if crop_atlas == null or crop_atlas.get_width() != 1152 or crop_atlas.get_height() != 288:
		push_error("SMOKE: the original crop atlas has the wrong dimensions.")
		quit(1)
		return
	if extra_crop_atlas == null or extra_crop_atlas.get_width() != 192 or extra_crop_atlas.get_height() != 288:
		push_error("SMOKE: the cabbage and beet three-stage crop atlas did not load.")
		quit(1)
		return
	if reference_ui_atlas == null or reference_ui_atlas.get_width() != 1200 or reference_ui_atlas.get_height() != 600:
		push_error("SMOKE: the reference UI icon atlas did not load at 1200x600.")
		quit(1)
		return
	if reference_seed_atlas == null or reference_seed_atlas.get_width() != 720 or reference_seed_atlas.get_height() != 128:
		push_error("SMOKE: the six reference seed sprites did not load at 720x128.")
		quit(1)
		return
	if buildings_atlas == null or buildings_atlas.get_width() != 768 or buildings_atlas.get_height() != 512:
		push_error("SMOKE: the six-building illustration atlas did not load.")
		quit(1)
		return

	ui = relaunched.get("ui")
	ui["expand_seed_list"] = true
	relaunched.set("ui", ui)
	relaunched.call("_open_popup", "Seeds")
	await process_frame
	ui = relaunched.get("ui")
	var all_seed_buttons: Dictionary = ui.get("seed_card_buttons", {})
	if all_seed_buttons.size() != 14:
		push_error("SMOKE: expanding the seed picker did not show all fourteen crops.")
		quit(1)
		return
	for crop_id in ["Turnip", "Carrot", "Potato", "Wheat", "Tomato", "Corn", "Pumpkin", "Strawberry", "Sunflower", "Grape", "Moonberry", "Crystalroot", "Cabbage", "Beet"]:
		var seed_button: Button = all_seed_buttons[crop_id]
		var seed_image: TextureRect = seed_button.get_parent().get_child(0) as TextureRect
		var sprite_texture := seed_image.texture as AtlasTexture
		var seed_icon_indexes: Dictionary = relaunched.get("REFERENCE_SEED_ICON_INDEX")
		var expected_atlas_width := 0
		var expected_x := 0.0
		var expected_y := 0.0
		if seed_icon_indexes.has(crop_id):
			expected_atlas_width = 720
			expected_x = float(seed_icon_indexes[crop_id]) * 120.0
			expected_y = 0.0
		else:
			var expected_sprite := int(relaunched.call("_crop_sprite_index", crop_id))
			expected_x = float(expected_sprite if expected_sprite < 12 else expected_sprite - 12) * 96.0
			expected_y = 192.0
			expected_atlas_width = 1152 if expected_sprite < 12 else 192
		if sprite_texture == null or sprite_texture.atlas.get_width() != expected_atlas_width or sprite_texture.region.position != Vector2(expected_x, expected_y):
			push_error("SMOKE: incorrect reference crop icon or growth atlas region for " + crop_id)
			quit(1)
			return
	ui = relaunched.get("ui")
	ui["expand_seed_list"] = false
	relaunched.set("ui", ui)

	# Каменный мост загружается отдельным спрайтом, а его исходная геометрия удалена из фоновой SVG.
	var bridge_texture := load("res://assets/stone_bridge.svg") as Texture2D
	var planters_texture := load("res://assets/garden_planters.svg") as Texture2D
	if bridge_texture == null or bridge_texture.get_width() != 260 or bridge_texture.get_height() != 160:
		push_error("SMOKE: the standalone stone bridge sprite did not load at 260x160.")
		quit(1)
		return
	if planters_texture == null or planters_texture.get_width() != 200 or planters_texture.get_height() != 140:
		push_error("SMOKE: the independent garden planter sprite did not load at 200x140.")
		quit(1)
		return
	var bridge_world_source := FileAccess.get_file_as_string("res://assets/farm_world.svg")
	if bridge_world_source.contains("M1125 805") or bridge_world_source.contains("M1137 797") or bridge_world_source.contains("M1135 777"):
		push_error("SMOKE: the bridge geometry is still baked into the farm background.")
		quit(1)
		return
	if bridge_world_source.contains("M580 755") or bridge_world_source.contains("M705 795"):
		push_error("SMOKE: garden planter geometry is still baked into the farm background.")
		quit(1)
		return
	var art_source := FileAccess.get_file_as_string("res://scripts/farm_art.gd")
	if not art_source.contains("_draw_decomposed_bridge") or not art_source.contains("STONE_BRIDGE_TEXTURE") or not art_source.contains("_draw_decomposed_planters") or not art_source.contains("GARDEN_PLANTERS_TEXTURE"):
		push_error("SMOKE: the standalone bridge renderer is missing.")
		quit(1)
		return

	var farm: Control = ui.get("farm_art")
	var ambience_material := farm.material as ShaderMaterial
	if ambience_material == null or ambience_material.shader == null:
		push_error("SMOKE: the farm canvas does not have its live foliage/water ambience shader.")
		quit(1)
		return
	farm.call("zoom_by", 1.12)
	farm.call("center_camera")

	# Отсечение декора должно сохранять объекты в кадре и пропускать дальние объекты.
	var camera_offset_for_culling: Vector2 = farm.get("camera_offset")
	var camera_zoom_for_culling: float = float(farm.get("zoom"))
	var viewport_size_for_culling: Vector2 = farm.get("size")
	var world_center_for_culling := (viewport_size_for_culling * 0.5 - camera_offset_for_culling) / camera_zoom_for_culling
	var visible_probe := Rect2(world_center_for_culling - Vector2(8.0, 8.0), Vector2(16.0, 16.0))
	var offscreen_probe := Rect2(Vector2(-5000.0, -5000.0), Vector2(16.0, 16.0))
	if not bool(farm.call("_is_world_rect_visible", visible_probe, 0.0)):
		push_error("SMOKE: viewport culling rejected an object at the camera centre.")
		quit(1)
		return
	if bool(farm.call("_is_world_rect_visible", offscreen_probe, 0.0)):
		push_error("SMOKE: viewport culling retained an object far outside the camera view.")
		quit(1)
		return
	var culling_source := FileAccess.get_file_as_string("res://scripts/farm_art.gd")
	if culling_source.count("_is_world_rect_visible(") < 12:
		push_error("SMOKE: not all independent world-object passes use viewport culling.")
		quit(1)
		return

	# Все крупные фоновые эффекты и актёры должны отсекаться той же камерой.
	for ambient_pass in ["_draw_world_ambience", "_draw_birds", "_draw_fire_embers", "_draw_floating_pollen", "_draw_river_current", "_draw_fluttering_petals", "_draw_farm_characters"]:
		var pass_start := culling_source.find("func " + ambient_pass + "(")
		if pass_start < 0:
			push_error("SMOKE: ambient render pass is missing: " + ambient_pass)
			quit(1)
			return
		var pass_end := culling_source.find("\nfunc ", pass_start + 1)
		if pass_end < 0:
			pass_end = culling_source.length()
		var pass_source := culling_source.substr(pass_start, pass_end - pass_start)
		if not pass_source.contains("_is_world_rect_visible"):
			push_error("SMOKE: ambient render pass has no viewport culling: " + ambient_pass)
			quit(1)
			return
	var character_atlas := load("res://assets/characters_atlas.svg") as Texture2D
	if character_atlas == null or character_atlas.get_width() < 1024 or character_atlas.get_height() < 768:
		push_error("SMOKE: the four-row illustrated character atlas did not load.")
		quit(1)
		return
	var portrait_texture := load("res://assets/farmer_portrait.svg") as Texture2D
	if portrait_texture == null or portrait_texture.get_width() < 128 or portrait_texture.get_height() < 128:
		push_error("SMOKE: the profile farmer portrait did not load.")
		quit(1)
		return
	var crop_sprite_indexes: Array[int] = []
	for crop_id in ["Turnip", "Carrot", "Potato", "Wheat", "Tomato", "Corn", "Pumpkin", "Strawberry", "Sunflower", "Grape", "Moonberry", "Crystalroot", "Cabbage", "Beet"]:
		crop_sprite_indexes.append(int(relaunched.call("_crop_sprite_index", crop_id)))
	crop_sprite_indexes.sort()
	for sprite_index in range(14):
		if crop_sprite_indexes[sprite_index] != sprite_index:
			push_error("SMOKE: seed catalog does not map each of the fourteen crops to a unique illustration.")
			quit(1)
			return
	if int(farm.call("character_frame_at", 0.0, 1.2)) != 0 or int(farm.call("character_frame_at", 1.0, 1.2)) != 1 or int(farm.call("character_frame_at", 3.0, 1.2)) != 3:
		push_error("SMOKE: the farmer/animal sprite animation cycle is not advancing through its frames.")
		quit(1)
		return
	var first_six_seed_ids := ["Carrot", "Tomato", "Cabbage", "Corn", "Pumpkin", "Beet"]
	var seed_grid: GridContainer = all_seed_buttons["Carrot"].get_parent().get_parent().get_parent() as GridContainer
	for seed_index in range(first_six_seed_ids.size()):
		var seed_card: PanelContainer = seed_grid.get_child(seed_index) as PanelContainer
		var seed_image: TextureRect = seed_card.get_child(0).get_child(0) as TextureRect
		var displayed_seed: AtlasTexture = seed_image.texture as AtlasTexture
		var expected_region := Rect2(float(seed_index) * 120.0, 0.0, 120.0, 128.0)
		if displayed_seed == null or displayed_seed.atlas.get_width() != 720 or displayed_seed.region != expected_region:
			push_error("SMOKE: the first six seed cards do not use the matching reference sprite for " + first_six_seed_ids[seed_index] + ".")
			quit(1)
			return
	if absf(float(farm.call("crop_stage_transition", 0.34, 0)) - 0.5) > 0.01 or absf(float(farm.call("crop_stage_transition", 0.72, 1)) - 0.5) > 0.01:
		push_error("SMOKE: crop growth stage transitions are not smoothly interpolated.")
		quit(1)
		return
	# The well, orchard tree and waterwheel shown in the reference are not
	# decorative: their world hitboxes must open the corresponding actions.
	var tapped_entities: Array[String] = []
	farm.entity_pressed.connect(func(entity_id: String): tapped_entities.append(entity_id))
	var camera_offset: Vector2 = farm.get("camera_offset")
	var camera_zoom: float = float(farm.get("zoom"))
	farm.call("_handle_tap", camera_offset + Vector2(280, 705) * camera_zoom)
	if tapped_entities.is_empty() or tapped_entities.back() != "Well":
		push_error("SMOKE: the visible well did not receive taps.")
		quit(1)
		return
	tapped_entities.clear()
	farm.call("_handle_tap", camera_offset + Vector2(112, 748) * camera_zoom)
	if tapped_entities.is_empty() or tapped_entities.back() != "Tree":
		push_error("SMOKE: the orchard tree did not receive taps.")
		quit(1)
		return
	tapped_entities.clear()
	farm.call("_handle_tap", camera_offset + Vector2(1466, 522) * camera_zoom)
	if tapped_entities.is_empty() or tapped_entities.back() != "Waterwheel":
		push_error("SMOKE: the waterwheel tap was intercepted by the workshop.")
		quit(1)
		return
	for actor in [
		{"id": "Farmer", "point": Vector2(950, 660)},
		{"id": "Dog", "point": Vector2(1032, 684)},
		{"id": "Cow", "point": Vector2(1200, 790)},
		{"id": "Chicken", "point": Vector2(425, 720)}
	]:
		tapped_entities.clear()
		farm.call("_handle_tap", camera_offset + actor["point"] * camera_zoom)
		if tapped_entities.is_empty() or tapped_entities.back() != str(actor["id"]):
			push_error("SMOKE: visible actor did not receive taps: " + str(actor["id"]))
			quit(1)
			return

	relaunched.call("_on_farm_entity_pressed", "Dog")
	if str(relaunched.get("ui").get("popup_kind", "")) != "Animal" or str(relaunched.get("selected_animal_id")) != "Dog":
		push_error("SMOKE: dog did not open animal-care controls.")
		quit(1)
		return
	var farm_animal_happiness_before := int(relaunched.get("animal_state").get("dog_happiness", 70))
	relaunched.call("_care_for_animal", "pet")
	if int(relaunched.get("animal_state").get("dog_happiness", 0)) <= farm_animal_happiness_before:
		push_error("SMOKE: petting the dog did not increase happiness.")
		quit(1)
		return
	relaunched.set("selected_animal_id", "Cow")
	relaunched.call("_care_for_animal", "collect")
	var farm_animal_inventory: Dictionary = relaunched.get("inventory")
	if int(farm_animal_inventory.get("Milk", 0)) != 1:
		push_error("SMOKE: cow did not produce milk.")
		quit(1)
		return
	relaunched.set("selected_animal_id", "Chicken")
	relaunched.call("_care_for_animal", "collect")
	farm_animal_inventory = relaunched.get("inventory")
	if int(farm_animal_inventory.get("Egg", 0)) != 2:
		push_error("SMOKE: hens did not produce two eggs.")
		quit(1)
		return

	for actor in [
		{"id": "Farmer", "point": Vector2(950, 660)},
		{"id": "Dog", "point": Vector2(1032, 684)},
		{"id": "Cow", "point": Vector2(1200, 790)},
		{"id": "Chicken", "point": Vector2(425, 720)}
	]:
		tapped_entities.clear()
		farm.call("_handle_tap", camera_offset + actor["point"] * camera_zoom)
		if tapped_entities.is_empty() or tapped_entities.back() != str(actor["id"]):
			push_error("SMOKE: visible actor did not receive taps: " + str(actor["id"]))
			quit(1)
			return

	relaunched.call("_on_farm_entity_pressed", "Dog")
	if str(relaunched.get("ui").get("popup_kind", "")) != "Animal" or str(relaunched.get("selected_animal_id")) != "Dog":
		push_error("SMOKE: dog did not open animal-care controls.")
		quit(1)
		return
	var happiness_before := int(relaunched.get("animal_state").get("dog_happiness", 70))
	relaunched.call("_care_for_animal", "pet")
	if int(relaunched.get("animal_state").get("dog_happiness", 0)) <= happiness_before:
		push_error("SMOKE: petting the dog did not increase happiness.")
		quit(1)
		return
	relaunched.set("selected_animal_id", "Cow")
	relaunched.call("_care_for_animal", "collect")
	var animal_inventory: Dictionary = relaunched.get("inventory")
	if int(animal_inventory.get("Milk", 0)) != 1:
		push_error("SMOKE: cow did not produce milk.")
		quit(1)
		return
	relaunched.set("selected_animal_id", "Chicken")
	relaunched.call("_care_for_animal", "collect")
	animal_inventory = relaunched.get("inventory")
	if int(animal_inventory.get("Egg", 0)) != 2:
		push_error("SMOKE: hens did not produce two eggs.")
		quit(1)
		return

	relaunched.set("level", 2)
	relaunched.call("_on_plot_pressed", 0)
	ui = relaunched.get("ui")
	if str(ui.get("popup_kind", "")) != "Plot":
		push_error("SMOKE: tapping an empty bed did not open its contextual bed panel.")
		quit(1)
		return
	var plot_plant_button: Button = ui.get("plot_detail_action")
	if plot_plant_button == null or not plot_plant_button.text.begins_with("ПОСАДИТЬ"):
		push_error("SMOKE: the empty-bed panel did not offer planting the selected seed.")
		quit(1)
		return
	var change_seed_button: Button = ui.get("plot_detail_seed_button")
	if change_seed_button == null:
		push_error("SMOKE: the bed panel did not offer a seed-picker action.")
		quit(1)
		return
	change_seed_button.emit_signal("pressed")
	await process_frame
	if str(relaunched.get("ui").get("popup_kind", "")) != "Seeds":
		push_error("SMOKE: the bed panel's seed-picker button did not open the seed catalog.")
		quit(1)
		return
	relaunched.call("_select_crop", "Carrot")
	var crop_indices: Dictionary = {}
	for crop_id in relaunched.get("CROPS").keys():
		var sprite_index := int(relaunched.call("_crop_sprite_index", str(crop_id)))
		if sprite_index < 0 or sprite_index >= 14 or crop_indices.has(sprite_index):
			push_error("SMOKE: crop artwork atlas indices are not unique for all fourteen crops.")
			quit(1)
			return
		crop_indices[sprite_index] = str(crop_id)
	var cabbage_preview := relaunched.call("_make_crop_preview", "Cabbage", 2) as AtlasTexture
	var beet_preview := relaunched.call("_make_crop_preview", "Beet", 2) as AtlasTexture
	if cabbage_preview == null or cabbage_preview.atlas.get_width() != 192 or cabbage_preview.region.position != Vector2(0, 192):
		push_error("SMOKE: cabbage did not resolve to the correct extension atlas stage.")
		quit(1)
		return
	if beet_preview == null or beet_preview.atlas.get_width() != 192 or beet_preview.region.position != Vector2(96, 192):
		push_error("SMOKE: beet did not resolve to the correct extension atlas stage.")
		quit(1)
		return
	var plots: Array = relaunched.get("plots")
	var first_plot: Dictionary = plots[0]
	if str(first_plot.get("crop", "")) != "":
		push_error("SMOKE: choosing a seed planted it before confirmation.")
		quit(1)
		return
	relaunched.call("_open_popup", "Plot")
	ui = relaunched.get("ui")
	plot_plant_button = ui.get("plot_detail_action")
	if plot_plant_button == null or plot_plant_button.text != "ПОСАДИТЬ МОРКОВЬ":
		push_error("SMOKE: the selected crop was not reflected in the bed planting action.")
		quit(1)
		return
	var seed_preview: TextureRect = ui.get("plot_crop_preview")
	var seed_atlas: AtlasTexture = seed_preview.texture as AtlasTexture
	if seed_atlas == null or seed_atlas.atlas.get_width() != 720 or seed_atlas.region.position != Vector2(0, 0):
		push_error("SMOKE: the selected carrot did not use its separate reference seed sprite.")
		quit(1)
		return
	plot_plant_button.emit_signal("pressed")
	plots = relaunched.get("plots")
	first_plot = plots[0]
	if str(first_plot.get("crop", "")) != "Carrot":
		push_error("SMOKE: confirming the seed choice did not plant the crop.")
		quit(1)
		return
	relaunched.call("_open_popup", "Plot")
	ui = relaunched.get("ui")
	var planted_preview: TextureRect = ui.get("plot_crop_preview")
	var planted_atlas: AtlasTexture = planted_preview.texture as AtlasTexture
	var planted_growth: ProgressBar = ui.get("plot_growth_bar")
	if planted_atlas == null or planted_atlas.region.position != Vector2(96, 0) or planted_growth == null or not planted_growth.visible:
		push_error("SMOKE: a newly planted crop did not show its first growth sprite and progress meter.")
		quit(1)
		return

	var now := int(Time.get_unix_time_from_system())
	first_plot["planted_at"] = now - 180
	first_plot["ready_at"] = now + 120
	plots[0] = first_plot
	relaunched.set("plots", plots)
	relaunched.call("_reconcile_offline_timers")
	relaunched.call("_refresh_plot_panel")
	ui = relaunched.get("ui")
	var growing_preview: AtlasTexture = (ui.get("plot_crop_preview") as TextureRect).texture as AtlasTexture
	var growing_bar: ProgressBar = ui.get("plot_growth_bar")
	if growing_preview == null or growing_preview.region.position != Vector2(96, 96) or absf(growing_bar.value - 500.0) > 2.0:
		push_error("SMOKE: a crop at 50% growth did not display the middle sprite and matching progress.")
		quit(1)
		return
	if bool(relaunched.call("_plot_ready", first_plot)) or int(first_plot["ready_at"]) - now != 120:
		push_error("SMOKE: offline growth timer did not preserve remaining time.")
		quit(1)
		return
	first_plot["ready_at"] = now - 1
	plots[0] = first_plot
	relaunched.set("plots", plots)
	relaunched.call("_refresh_plot_panel")
	ui = relaunched.get("ui")
	var ripe_preview: AtlasTexture = (ui.get("plot_crop_preview") as TextureRect).texture as AtlasTexture
	var ripe_bar: ProgressBar = ui.get("plot_growth_bar")
	var harvest_button: Button = ui.get("plot_detail_action")
	if ripe_preview == null or ripe_preview.region.position != Vector2(96, 192) or ripe_bar.value != 1000.0 or harvest_button == null or not harvest_button.text.begins_with("СОБРАТЬ"):
		push_error("SMOKE: a mature crop did not show its final artwork, full progress and harvest action.")
		quit(1)
		return
	var xp_before_harvest := int(relaunched.get("xp"))
	relaunched.call("_harvest_plot", 0)
	var inventory: Dictionary = relaunched.get("inventory")
	if int(inventory.get("Carrot", 0)) != 1:
		push_error("SMOKE: harvest did not add a carrot to storage.")
		quit(1)
		return
	if int(relaunched.get("xp")) <= xp_before_harvest:
		push_error("SMOKE: harvest did not award crop XP.")
		quit(1)
		return
	relaunched.call("_open_popup", "Market")
	relaunched.call("_sell_crop", "Carrot")

	relaunched.set("level", 20)
	relaunched.set("estate_points", 20)
	relaunched.set("coins", 100000)
	relaunched.call("_unlock_area", "Meadow")
	var unlocked: Dictionary = relaunched.get("unlocked_areas")
	if not bool(unlocked.get("Meadow", false)):
		push_error("SMOKE: land points did not unlock the Meadow.")
		quit(1)
		return

	var bed_cell: Vector2i = relaunched.call("_find_free_cell_in_area", "Meadow")
	relaunched.call("_begin_bed_placement", "Meadow")
	relaunched.call("_on_cell_pressed", bed_cell, "Meadow")
	plots = relaunched.get("plots")
	var placed_bed: Dictionary = plots[plots.size() - 1]
	if str(placed_bed.get("area", "")) != "Meadow" or int(placed_bed.get("cell_x", -1)) != bed_cell.x or int(placed_bed.get("cell_y", -1)) != bed_cell.y:
		push_error("SMOKE: garden bed was not placed on the selected tile.")
		quit(1)
		return

	relaunched.call("_on_building_pressed", "Mill")
	await process_frame
	ui = relaunched.get("ui")
	if str(ui.get("popup_kind", "")) != "RestoreBuilding":
		push_error("SMOKE: tapping the illustrated windmill did not open its restoration panel.")
		quit(1)
		return
	relaunched.call("_restore_static_building", "Mill")
	var buildings: Dictionary = relaunched.get("buildings")
	if not buildings.has("Mill") or not bool(buildings["Mill"].get("backdrop", false)):
		push_error("SMOKE: the landmark windmill was not restored in place.")
		quit(1)
		return

	# A separate workshop is bought and placed manually on a highlighted tile.
	relaunched.call("_begin_building_placement", "OilPress")
	var oil_cell: Vector2i = relaunched.call("_find_free_cell_in_area", "Meadow")
	if oil_cell == Vector2i(-1, -1):
		push_error("SMOKE: no free manual workshop tile found.")
		quit(1)
		return
	relaunched.call("_on_cell_pressed", oil_cell, "Meadow")
	buildings = relaunched.get("buildings")
	if not buildings.has("OilPress") or int(buildings["OilPress"].get("cell_x", -1)) != oil_cell.x:
		push_error("SMOKE: a new production building was not placed on the chosen tile.")
		quit(1)
		return

	inventory = relaunched.get("inventory")
	inventory["Wheat"] = 2
	relaunched.set("inventory", inventory)
	relaunched.call("_start_production", "Mill", "Flour")
	buildings = relaunched.get("buildings")
	var mill: Dictionary = buildings["Mill"]
	mill["ready_at"] = now - 1
	buildings["Mill"] = mill
	relaunched.set("buildings", buildings)
	relaunched.call("_claim_product", "Mill")
	inventory = relaunched.get("inventory")
	if int(inventory.get("Flour", 0)) != 1:
		push_error("SMOKE: mill did not produce flour.")
		quit(1)
		return

	inventory["Corn"] = 2
	relaunched.set("inventory", inventory)
	relaunched.call("_start_production", "Mill", "Cornmeal")
	buildings = relaunched.get("buildings")
	mill = buildings["Mill"]
	mill["ready_at"] = now - 1
	buildings["Mill"] = mill
	relaunched.set("buildings", buildings)
	relaunched.call("_claim_product", "Mill")
	inventory = relaunched.get("inventory")
	if int(inventory.get("Cornmeal", 0)) != 1:
		push_error("SMOKE: mill-specific second recipe did not produce cornmeal.")
		quit(1)
		return
	relaunched.call("_sell_product", "Flour")
	relaunched.call("_sell_product", "Cornmeal")


	# Clickable farm residents and animated utility objects have real gameplay effects.
	var dog_happiness_before := int(relaunched.get("animal_state").get("dog_happiness", 70))
	relaunched.call("_on_farm_entity_pressed", "Dog")
	relaunched.call("_care_for_animal", "pet")
	if int(relaunched.get("animal_state").get("dog_happiness", 0)) <= dog_happiness_before:
		push_error("SMOKE: petting the dog did not change its state.")
		quit(1)
		return
	relaunched.call("_on_farm_entity_pressed", "Cow")
	relaunched.call("_care_for_animal", "collect")
	relaunched.call("_on_farm_entity_pressed", "Chicken")
	relaunched.call("_care_for_animal", "collect")
	inventory = relaunched.get("inventory")
	if int(inventory.get("Milk", 0)) != 1 or int(inventory.get("Egg", 0)) != 2:
		push_error("SMOKE: farm animals did not produce milk and eggs.")
		quit(1)
		return
	relaunched.call("_on_farm_entity_pressed", "Tree")
	relaunched.call("_harvest_orchard_tree")
	inventory = relaunched.get("inventory")
	if int(inventory.get("Apple", 0)) != 3:
		push_error("SMOKE: the orchard tree did not yield apples.")
		quit(1)
		return


	# The waterwheel shortens every active crop timer.
	plots = relaunched.get("plots")
	first_plot = plots[0]
	first_plot["crop"] = "Carrot"
	first_plot["ready_at"] = now + 240
	plots[0] = first_plot
	relaunched.set("plots", plots)
	relaunched.call("_on_farm_entity_pressed", "Waterwheel")
	relaunched.call("_use_waterwheel")
	plots = relaunched.get("plots")
	first_plot = plots[0]
	if int(first_plot["ready_at"]) > now + 151:
		push_error("SMOKE: the waterwheel did not accelerate crop growth.")
		quit(1)
		return

	# The stone well uses a limited bucket and has its own refill cooldown.
	var farm_animals: Dictionary = relaunched.get("animal_state")
	farm_animals["well_water"] = 1
	farm_animals["well_refill_ready_at"] = 0
	relaunched.set("animal_state", farm_animals)
	var well_now := int(Time.get_unix_time_from_system())
	relaunched.set("selected_plot", 0)
	relaunched.call("_on_farm_entity_pressed", "Well")
	relaunched.call("_use_well_water")
	plots = relaunched.get("plots")
	first_plot = plots[0]
	if int(first_plot["ready_at"]) > well_now + 91 or int(relaunched.get("animal_state").get("well_water", 0)) != 0:
		push_error("SMOKE: the well did not water the selected bed or spend a charge.")
		quit(1)
		return
	relaunched.call("_refill_well")
	if int(relaunched.get("animal_state").get("well_water", 0)) != 3:
		push_error("SMOKE: the well did not refill its water supply.")
		quit(1)
		return

	relaunched.call("_claim_mail_reward")
	relaunched.call("_claim_neighbor_gift")
	if not bool(relaunched.get("mail_claimed")) or int(relaunched.get("wood")) <= 0:
		push_error("SMOKE: the mailbox and neighbour gift did not award resources.")
		quit(1)
		return
	relaunched.call("_progress_task", "planted", 3)
	relaunched.call("_claim_task", "plant_three")
	if not relaunched.get("claimed_tasks").has("plant_three"):
		push_error("SMOKE: completing a task did not award its reward.")
		quit(1)
		return

	# Новые культуры включены в производственную цепочку, а не являются только декором.
	relaunched.call("_begin_building_placement", "Preserves")
	var preserves_cell: Vector2i = relaunched.call("_find_free_cell_in_area", "Meadow")
	if preserves_cell == Vector2i(-1, -1):
		push_error("SMOKE: no free tile was available for the preserving workshop.")
		quit(1)
		return
	relaunched.call("_on_cell_pressed", preserves_cell, "Meadow")
	var preserved_stock: Dictionary = relaunched.get("inventory")
	preserved_stock["Cabbage"] = 2
	preserved_stock["Beet"] = 2
	preserved_stock["Carrot"] = 2
	relaunched.set("inventory", preserved_stock)
	relaunched.call("_start_production", "Preserves", "CabbagePickles")
	var preserves_buildings: Dictionary = relaunched.get("buildings")
	var preserves_state: Dictionary = preserves_buildings["Preserves"]
	preserves_state["ready_at"] = now - 1
	preserves_buildings["Preserves"] = preserves_state
	relaunched.set("buildings", preserves_buildings)
	relaunched.call("_claim_product", "Preserves")
	preserved_stock = relaunched.get("inventory")
	if int(preserved_stock.get("CabbagePickles", 0)) != 1:
		push_error("SMOKE: cabbage did not flow through the preserving recipe.")
		quit(1)
		return
	relaunched.call("_start_production", "Preserves", "BeetPickles")
	preserves_buildings = relaunched.get("buildings")
	preserves_state = preserves_buildings["Preserves"]
	preserves_state["ready_at"] = now - 1
	preserves_buildings["Preserves"] = preserves_state
	relaunched.set("buildings", preserves_buildings)
	relaunched.call("_claim_product", "Preserves")
	preserved_stock = relaunched.get("inventory")
	if int(preserved_stock.get("BeetPickles", 0)) != 1:
		push_error("SMOKE: beet did not flow through the preserving recipe.")
		quit(1)
		return
	# Resource plus buttons, exchanges and premium acceleration are functional.
	relaunched.set("gems", 10)
	plots = relaunched.get("plots")
	first_plot = plots[0]
	first_plot["ready_at"] = now + 500
	plots[0] = first_plot
	relaunched.set("plots", plots)
	relaunched.call("_open_popup", "ResourceShop")
	relaunched.call("_gem_speed_up")
	plots = relaunched.get("plots")
	first_plot = plots[0]
	if int(relaunched.get("gems")) != 8 or int(first_plot["ready_at"]) > now + 201:
		push_error("SMOKE: gems did not speed up the selected crop.")
		quit(1)
		return
	var wood_before_exchange := int(relaunched.get("wood"))
	relaunched.call("_exchange_coins_for_wood")
	if int(relaunched.get("wood")) != wood_before_exchange + 10:
		push_error("SMOKE: coin-to-wood resource exchange failed.")
		quit(1)
		return
	relaunched.call("_set_setting", "reduce_animations", true)
	if not bool(relaunched.get("settings").get("reduce_animations", false)):
		push_error("SMOKE: the reduced-animation setting was not saved.")
		quit(1)
		return

	relaunched.call("_open_building_popup", "Mill")
	await process_frame
	ui = relaunched.get("ui")
	if str(ui.get("popup_kind", "")) != "Building":
		push_error("SMOKE: tapping a built workshop did not open its recipe menu.")
		quit(1)
		return

	relaunched.call("_logout_to_profiles")
	await process_frame
	var logged_out: Control = packed.instantiate() as Control
	root.add_child(logged_out)
	await process_frame
	await create_timer(1.1).timeout
	if bool(logged_out.get("app_started")) or str(logged_out.get("active_profile_id")) != "":
		push_error("SMOKE: explicit logout did not persist across relaunch.")
		quit(1)
		return

	# Повреждённый или отсутствующий основной файл должен восстанавливаться из .bak.
	var recovery_game: Control = packed.instantiate() as Control
	root.add_child(recovery_game)
	await process_frame
	recovery_game.set("active_profile_id", "smoke_recovery")
	var recovery_path := str(recovery_game.call("_profile_save_path", "smoke_recovery"))
	recovery_game.call("_write_json_file", recovery_path, {"profile_name": "Backup Farmer", "coins": 777})
	recovery_game.call("_write_json_file", recovery_path, {"profile_name": "Current Farmer", "coins": 888})
	var corrupted_file := FileAccess.open(recovery_path, FileAccess.WRITE)
	if corrupted_file == null:
		push_error("SMOKE: could not prepare corrupted-save recovery test.")
		quit(1)
		return
	corrupted_file.store_string("{ invalid json")
	corrupted_file.close()
	recovery_game.call("_load_game")
	if str(recovery_game.get("profile_name")) != "Backup Farmer" or int(recovery_game.get("coins")) != 777:
		push_error("SMOKE: corrupted primary save was not recovered from its backup.")
		quit(1)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(recovery_path))
	recovery_game.call("_load_game")
	if str(recovery_game.get("profile_name")) != "Backup Farmer" or int(recovery_game.get("coins")) != 777:
		push_error("SMOKE: backup-only recovery failed when the primary save was missing.")
		quit(1)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(recovery_path + ".bak"))
	recovery_game.queue_free()
	await process_frame

	print("SMOKE: profiles, backup recovery, fourteen crop sprites and growth stages, seed picker, production recipes, landmarks, animals, construction, economy, save system and UI passed.")
	quit(0)
