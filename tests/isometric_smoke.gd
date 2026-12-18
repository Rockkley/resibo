extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke")

func _run_smoke() -> void:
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

	for popup_name in ["Seeds", "Land", "Build", "Workshops", "Storage", "Market", "Profile"]:
		relaunched.call("_open_popup", popup_name)
		await process_frame
		ui = relaunched.get("ui")
		var popup: PanelContainer = ui.get("popup_panel")
		if popup == null or not popup.visible:
			push_error("SMOKE: popup did not open: " + popup_name)
			quit(1)
			return

	var farm: Control = ui.get("farm_art")
	farm.call("zoom_by", 1.12)
	farm.call("center_camera")
	relaunched.set("level", 2)
	relaunched.call("_on_plot_pressed", 0)
	relaunched.call("_select_crop", "Carrot")
	var plots: Array = relaunched.get("plots")
	var first_plot: Dictionary = plots[0]
	if str(first_plot.get("crop", "")) != "":
		push_error("SMOKE: choosing a seed planted it before confirmation.")
		quit(1)
		return
	relaunched.call("_plant_selected_seed")
	plots = relaunched.get("plots")
	first_plot = plots[0]
	if str(first_plot.get("crop", "")) != "Carrot":
		push_error("SMOKE: confirming the seed choice did not plant the crop.")
		quit(1)
		return

	var now := int(Time.get_unix_time_from_system())
	first_plot["planted_at"] = now - 180
	first_plot["ready_at"] = now + 120
	plots[0] = first_plot
	relaunched.set("plots", plots)
	relaunched.call("_reconcile_offline_timers")
	if bool(relaunched.call("_plot_ready", first_plot)) or int(first_plot["ready_at"]) - now != 120:
		push_error("SMOKE: offline growth timer did not preserve remaining time.")
		quit(1)
		return
	first_plot["ready_at"] = now - 1
	plots[0] = first_plot
	relaunched.set("plots", plots)
	relaunched.call("_harvest_plot", 0)
	var inventory: Dictionary = relaunched.get("inventory")
	if int(inventory.get("Carrot", 0)) != 1:
		push_error("SMOKE: harvest did not add a carrot to storage.")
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

	relaunched.call("_begin_building_placement", "Mill")
	var mill_cell: Vector2i = relaunched.call("_find_free_cell_in_area", "Meadow")
	if mill_cell == Vector2i(-1, -1):
		push_error("SMOKE: no free workshop placement tile found.")
		quit(1)
		return
	relaunched.call("_on_cell_pressed", mill_cell, "Meadow")
	var buildings: Dictionary = relaunched.get("buildings")
	if not buildings.has("Mill"):
		push_error("SMOKE: mill was not purchased and placed.")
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

	print("SMOKE: profile lobby, profile isolation, auto-resume, logout, offline growth, popups, camera, land points, manual placement, crop harvest, building recipes, production, storage and sales passed.")
	quit(0)
