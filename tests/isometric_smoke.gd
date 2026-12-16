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

	# Relaunch as if the Android app had been closed: the active profile
	# must load automatically, without showing the profile lobby.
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
	var game_ui: Dictionary = relaunched.get("ui")
	if not game_ui.has("popup_panel"):
		push_error("SMOKE: profile startup did not construct popup UI.")
		quit(1)
		return

	for popup_name in ["Seeds", "Land", "Workshops", "Storage", "Market", "Profile", "Plot"]:
		relaunched.call("_open_popup", popup_name)
		await process_frame
		game_ui = relaunched.get("ui")
		var popup: PanelContainer = game_ui.get("popup_panel")
		print("SMOKE: requested popup=", popup_name, " present=", popup != null, " visible=", popup.visible if popup != null else false, " in_tree=", popup.is_inside_tree() if popup != null else false)
		if popup == null or not popup.visible:
			push_error("SMOKE: popup did not open: " + popup_name)
			quit(1)
			return

	var farm: Control = game_ui.get("farm_art")
	farm.call("zoom_by", 1.12)
	farm.call("center_camera")
	relaunched.set("level", 2)
	relaunched.call("_select_crop", "Carrot")
	relaunched.call("_on_plot_pressed", 0)
	relaunched.call("_plant", 0)
	var planted_check: Array = relaunched.get("plots")
	if str(planted_check[0].get("crop", "")) != "Carrot":
		push_error("SMOKE: carrot did not plant; selected=" + str(relaunched.get("selected_crop")) + " level=" + str(relaunched.get("level")) + " status=" + str(relaunched.get("status_text")))
		quit(1)
		return

	# Simulate a five-minute crop after three minutes have elapsed offline.
	var plots: Array = relaunched.get("plots")
	var first_plot: Dictionary = plots[0]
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
		push_error("SMOKE: harvesting did not add a carrot to storage.")
		quit(1)
		return
	relaunched.call("_open_popup", "Market")
	relaunched.call("_sell_crop", "Carrot")

	relaunched.set("level", 20)
	relaunched.set("coins", 100000)
	inventory = relaunched.get("inventory")
	inventory["Wheat"] = 2
	relaunched.set("inventory", inventory)
	relaunched.call("_open_popup", "Workshops")
	relaunched.call("_build_building", "Mill")
	relaunched.call("_start_production", "Mill")

	var buildings: Dictionary = relaunched.get("buildings")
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
	relaunched.call("_sell_product", "Flour")
	await process_frame
	print("SMOKE: multi-profile isolation, automatic resume, offline timers, popups, camera, harvest, storage, production and sales passed.")
	quit(0)
