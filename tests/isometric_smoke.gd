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

	for popup_name in ["Seeds", "Land", "Workshops", "Storage", "Market", "Profile", "Plot"]:
		game.call("_open_popup", popup_name)
		await process_frame
		var ui: Dictionary = game.get("ui")
		var popup: PanelContainer = ui.get("popup_panel")
		if popup == null or not popup.visible:
			push_error("SMOKE: popup did not open: " + popup_name)
			quit(1)
			return

	var ui: Dictionary = game.get("ui")
	var farm: Control = ui.get("farm_art")
	farm.call("zoom_by", 1.12)
	farm.call("center_camera")
	game.call("_select_crop", "Turnip")
	game.call("_on_plot_pressed", 0)
	game.call("_act_on_selected_plot")

	var plots: Array = game.get("plots")
	var first_plot: Dictionary = plots[0]
	first_plot["ready_at"] = int(Time.get_unix_time_from_system()) - 1
	plots[0] = first_plot
	game.set("plots", plots)
	game.call("_harvest_plot", 0)

	var inventory: Dictionary = game.get("inventory")
	if int(inventory.get("Turnip", 0)) != 1:
		push_error("SMOKE: harvesting did not add a turnip to storage.")
		quit(1)
		return
	game.call("_open_popup", "Market")
	game.call("_sell_crop", "Turnip")

	game.set("level", 20)
	game.set("coins", 100000)
	inventory = game.get("inventory")
	inventory["Wheat"] = 2
	game.set("inventory", inventory)
	game.call("_open_popup", "Workshops")
	game.call("_build_building", "Mill")
	game.call("_start_production", "Mill")

	var buildings: Dictionary = game.get("buildings")
	var mill: Dictionary = buildings["Mill"]
	mill["ready_at"] = int(Time.get_unix_time_from_system()) - 1
	buildings["Mill"] = mill
	game.set("buildings", buildings)
	game.call("_claim_product", "Mill")

	inventory = game.get("inventory")
	if int(inventory.get("Flour", 0)) != 1:
		push_error("SMOKE: mill did not produce flour.")
		quit(1)
		return
	game.call("_sell_product", "Flour")
	await process_frame
	print("SMOKE: popups, camera, crop growth, harvest, storage, production and sales passed.")
	quit(0)
