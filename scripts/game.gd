extends Control

const SAVE_PATH := "user://savegame.json"
const XP_PER_LEVEL := 100
const CROPS := {
	"Turnip": {"seed_cost": 3, "sell": 12, "seconds": 8},
	"Carrot": {"seed_cost": 5, "sell": 20, "seconds": 13},
	"Moonberry": {"seed_cost": 9, "sell": 38, "seconds": 20}
}
const CHAPTERS := [
	{"level": 1, "title": "The Quiet Plot", "text": "The old farm is yours now. The village says the iron giant beneath the hill has been silent for a hundred years. Your first harvest will buy the tools to clear the eastern field."},
	{"level": 2, "title": "A Gear in the Soil", "text": "A brass gear turns up among the roots. It bears the crest of the vanished royal engineers. Something is waking beneath the farm."},
	{"level": 3, "title": "The Sleeping Warden", "text": "A small automaton crawls from the barn, patched with moss and copper. It calls you Keeper and asks for a spark to relight the irrigation engine."},
	{"level": 4, "title": "Water for the Valley", "text": "The irrigation engine roars back to life. Dry terraces turn green, and villagers return with seeds and stories of the old machine kingdom."}
]

var profile_name := ""
var coins := 35
var xp := 0
var level := 1
var selected_crop := "Turnip"
var plots: Array[Dictionary] = []
var status_text := "A new morning on the frontier."
var ui: Dictionary = {}

func _ready() -> void:
	_load_game()
	_build_ui()
	_refresh()

func _process(_delta: float) -> void:
	var changed := false
	var now := int(Time.get_unix_time_from_system())
	for plot in plots:
		if plot["crop"] != "" and not plot["ready"] and now >= int(plot["ready_at"]):
			plot["ready"] = true
			changed = true
	if changed:
		_save_game()
		_refresh()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#18251f")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 14
	scroll.offset_right = -14
	scroll.offset_top = 16
	scroll.offset_bottom = -16
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	root.add_theme_color_override("font_color", Color("#f3e8c8"))
	scroll.add_child(root)

	var title := Label.new()
	title.text = "RUST & ROOTS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#e6bb72"))
	root.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "A MEDIEVAL FRONTIER • ANCIENT MACHINES"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 10)
	subtitle.add_theme_color_override("font_color", Color("#9eae92"))
	root.add_child(subtitle)

	ui["stats"] = _label(root, "", 15)
	var profile_row := HBoxContainer.new()
	root.add_child(profile_row)
	ui["profile"] = _label(profile_row, "", 13)
	ui["profile"].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rename := LineEdit.new()
	rename.placeholder_text = "Farmer name"
	rename.custom_minimum_size.x = 120
	profile_row.add_child(rename)
	ui["rename"] = rename
	_button(profile_row, "Save", _set_profile_name)

	var art_panel := PanelContainer.new()
	art_panel.custom_minimum_size.y = 245
	root.add_child(art_panel)
	var art := FarmArt.new()
	art.custom_minimum_size = Vector2(0, 245)
	art.plot_pressed.connect(_on_farm_plot_pressed)
	art_panel.add_child(art)
	ui["farm_art"] = art

	var fields_label := _label(root, "YOUR FIELDS", 16)
	fields_label.add_theme_color_override("font_color", Color("#e6bb72"))
	var field_grid := GridContainer.new()
	field_grid.columns = 2
	field_grid.add_theme_constant_override("h_separation", 8)
	field_grid.add_theme_constant_override("v_separation", 8)
	root.add_child(field_grid)
	for i in range(4):
		var panel := PanelContainer.new()
		panel.custom_minimum_size.y = 74
		field_grid.add_child(panel)
		var body := VBoxContainer.new()
		panel.add_child(body)
		ui["plot_" + str(i)] = _label(body, "Empty", 12)
		ui["plot_button_" + str(i)] = _button(body, "Plant", func(): _plant(i))

	var crop_row := HBoxContainer.new()
	root.add_child(crop_row)
	for crop_name in CROPS.keys():
		var crop_button := _button(crop_row, crop_name, func(): _select_crop(crop_name))
		crop_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var action_row := HBoxContainer.new()
	root.add_child(action_row)
	_button(action_row, "Harvest all", _harvest)
	_button(action_row, "Sell harvest", _sell)

	var story_panel := PanelContainer.new()
	root.add_child(story_panel)
	var story := VBoxContainer.new()
	story_panel.add_child(story)
	ui["chapter"] = _label(story, "", 16)
	ui["story"] = _label(story, "", 12)
	ui["status"] = _label(root, "", 11)

func _label(parent: Node, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f3e8c8"))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Node, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 38
	button.add_theme_color_override("font_color", Color("#f3e8c8"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#526d4d")
	style.border_color = Color("#87956a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color("#6c895d")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _select_crop(crop_name: String) -> void:
	selected_crop = crop_name
	status_text = "Selected: " + crop_name
	_refresh()

func _set_profile_name() -> void:
	var entered := (ui["rename"] as LineEdit).text.strip_edges()
	if entered.length() < 2:
		status_text = "Choose a name with at least 2 characters."
	else:
		profile_name = entered.substr(0, 18)
		status_text = "Welcome, " + profile_name + ". Your story begins."
		_save_game()
	_refresh()

func _plant(index: int) -> void:
	while plots.size() <= index:
		plots.append({"crop": "", "ready": false, "ready_at": 0, "harvested": false})
	var plot: Dictionary = plots[index]
	if plot["crop"] != "":
		status_text = "This plot is occupied. Harvest it first."
		_refresh()
		return
	var crop: Dictionary = CROPS[selected_crop]
	if coins < int(crop["seed_cost"]):
		status_text = "Not enough coins for these seeds."
		_refresh()
		return
	coins -= int(crop["seed_cost"])
	plot["crop"] = selected_crop
	plot["ready"] = false
	plot["harvested"] = false
	plot["ready_at"] = int(Time.get_unix_time_from_system()) + int(crop["seconds"])
	plots[index] = plot
	status_text = selected_crop + " planted."
	_save_game()
	_refresh()

func _harvest() -> void:
	var harvested := 0
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		if plot["crop"] != "" and bool(plot["ready"]) and not bool(plot["harvested"]):
			plot["harvested"] = true
			plots[i] = plot
			harvested += 1
	status_text = "Harvest gathered: " + str(harvested) if harvested > 0 else "Nothing is ripe yet."
	_save_game()
	_refresh()

func _on_farm_plot_pressed(index: int) -> void:
	while plots.size() <= index:
		plots.append({"crop": "", "ready": false, "ready_at": 0, "harvested": false})
	var plot: Dictionary = plots[index]
	if str(plot.get("crop", "")) == "":
		_plant(index)
	elif bool(plot.get("ready", false)) and not bool(plot.get("harvested", false)):
		_harvest_plot(index)
	elif bool(plot.get("harvested", false)):
		status_text = "This harvest is already in your basket. Sell it at the market."
		_refresh()
	else:
		status_text = "This crop is still growing."
		_refresh()

func _harvest_plot(index: int) -> void:
	if index < plots.size():
		var plot: Dictionary = plots[index]
		if bool(plot["ready"]) and not bool(plot["harvested"]):
			plot["harvested"] = true
			plots[index] = plot
			status_text = str(plot["crop"]) + " added to your basket."
			_save_game()
			_refresh()

func _sell() -> void:
	var earned := 0
	var sold := 0
	for i in range(plots.size()):
		var plot: Dictionary = plots[i]
		if bool(plot.get("harvested", false)):
			earned += int(CROPS[plot["crop"]]["sell"])
			plots[i] = {"crop": "", "ready": false, "ready_at": 0, "harvested": false}
			sold += 1
	if sold == 0:
		status_text = "Harvest something before visiting the market."
	else:
		coins += earned
		xp += earned
		var old_level := level
		level = int(floor(float(xp) / XP_PER_LEVEL)) + 1
		status_text = "Sold " + str(sold) + " crop(s): +" + str(earned) + " coins and XP."
		if level > old_level:
			status_text += " Level up!"
	_save_game()
	_refresh()

func _chapter() -> Dictionary:
	var result: Dictionary = CHAPTERS[0]
	for chapter in CHAPTERS:
		if level >= int(chapter["level"]):
			result = chapter
	return result

func _refresh() -> void:
	if not ui.has("stats"):
		return
	if ui.has("farm_art"):
		ui["farm_art"].set_plot_states(plots)
	ui["stats"].text = "LEVEL " + str(level) + "     XP " + str(xp % XP_PER_LEVEL) + "/" + str(XP_PER_LEVEL) + "     COINS " + str(coins)
	ui["profile"].text = "Farmer: " + (profile_name if profile_name != "" else "New settler") + "  •  " + selected_crop
	for i in range(4):
		var plot: Dictionary = plots[i] if i < plots.size() else {"crop": "", "ready": false, "harvested": false}
		var crop_name := str(plot.get("crop", ""))
		var text_value := "Empty"
		var action := "Plant"
		var disabled := false
		if crop_name != "":
			if bool(plot.get("harvested", false)):
				text_value = crop_name + "\nIn basket"
				action = "Collected"
				disabled = true
			elif bool(plot.get("ready", false)):
				text_value = crop_name + "\nRipe!"
				action = "Harvest"
			else:
				var remaining := maxi(0, int(plot.get("ready_at", 0)) - int(Time.get_unix_time_from_system()))
				text_value = crop_name + "\nGrowing " + str(remaining) + "s"
				action = "Growing"
				disabled = true
		ui["plot_" + str(i)].text = "PLOT " + str(i + 1) + "\n" + text_value
		var button: Button = ui["plot_button_" + str(i)]
		button.text = action
		button.disabled = disabled
		if action == "Harvest":
			for connection in button.pressed.get_connections():
				button.pressed.disconnect(connection["callable"])
			button.pressed.connect(func(): _harvest_plot(i))
		elif action == "Plant":
			for connection in button.pressed.get_connections():
				button.pressed.disconnect(connection["callable"])
			button.pressed.connect(func(): _plant(i))
	var chapter := _chapter()
	ui["chapter"].text = "CHAPTER " + str(int(chapter["level"])) + " · " + str(chapter["title"])
	ui["story"].text = str(chapter["text"])
	ui["status"].text = status_text

func _save_game() -> void:
	var data := {"profile_name": profile_name, "coins": coins, "xp": xp, "level": level, "selected_crop": selected_crop, "plots": plots}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	profile_name = str(parsed.get("profile_name", ""))
	coins = int(parsed.get("coins", 35))
	xp = int(parsed.get("xp", 0))
	level = int(parsed.get("level", 1))
	selected_crop = str(parsed.get("selected_crop", "Turnip"))
	plots = parsed.get("plots", [])

func _exit_tree() -> void:
	_save_game()

class FarmArt:
	extends SubViewportContainer

	signal plot_pressed(index: int)

	var world: Node3D
	var crop_visuals: Array[Node3D] = []
	var crop_colors := {
		"Turnip": Color("#d9c6a0"),
		"Carrot": Color("#e58b42"),
		"Moonberry": Color("#8c78c9")
	}

	func _ready() -> void:
		stretch = true
		var viewport := SubViewport.new()
		viewport.size = Vector2i(720, 390)
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(viewport)
		world = Node3D.new()
		viewport.add_child(world)
		_build_world()
		custom_minimum_size = Vector2(0, 245)

	func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = roughness
		return material

	func _mesh(parent: Node3D, mesh: Mesh, position: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		instance.position = position
		instance.rotation = rotation
		instance.material_override = _material(color)
		parent.add_child(instance)
		return instance

	func _box(parent: Node3D, dimensions: Vector3, position: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
		var mesh := BoxMesh.new()
		mesh.size = dimensions
		return _mesh(parent, mesh, position, color, rotation)

	func _sphere(parent: Node3D, radius: float, position: Vector3, color: Color) -> MeshInstance3D:
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		return _mesh(parent, mesh, position, color)

	func _cylinder(parent: Node3D, radius: float, height: float, position: Vector3, color: Color) -> MeshInstance3D:
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		return _mesh(parent, mesh, position, color)

	func _build_world() -> void:
		var camera := Camera3D.new()
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 14.8
		camera.position = Vector3(9.5, 10.5, 12.5)
		camera.current = true
		world.add_child(camera)
		camera.look_at(Vector3(0, 0.1, 0), Vector3.UP)

		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-48, -32, 0)
		sun.light_energy = 1.25
		sun.shadow_enabled = true
		world.add_child(sun)

		var environment := WorldEnvironment.new()
		var env := Environment.new()
		env.background_mode = Environment.BG_SKY
		env.sky = Sky.new()
		var sky_material := ProceduralSkyMaterial.new()
		sky_material.sky_top_color = Color("#526e86")
		sky_material.sky_horizon_color = Color("#d5b987")
		sky_material.ground_bottom_color = Color("#273a2d")
		sky_material.ground_horizon_color = Color("#9b8b68")
		env.sky.sky_material = sky_material
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color("#b9c4a0")
		env.ambient_light_energy = 0.65
		environment.environment = env
		world.add_child(environment)

		_box(world, Vector3(18, 0.35, 18), Vector3(0, -0.28, 0), Color("#6d9254"))
		# Worn stone path through the farm.
		for i in range(9):
			_box(world, Vector3(0.82, 0.08, 0.58), Vector3(-0.1 + (i % 2) * 0.12, -0.06, 3.8 - i * 0.78), Color("#b7a27b"))
		# Four raised, individually framed crop beds.
		var positions := [Vector3(-2.35, 0, -1.35), Vector3(1.15, 0, -1.35), Vector3(-2.35, 0, 1.35), Vector3(1.15, 0, 1.35)]
		for i in range(4):
			var p: Vector3 = positions[i]
			_box(world, Vector3(2.75, 0.22, 1.72), p, Color("#79543b"))
			_box(world, Vector3(2.48, 0.07, 1.45), p + Vector3(0, 0.14, 0), Color("#4a382b"))
			for rail in [-1.0, 1.0]:
				_box(world, Vector3(2.85, 0.16, 0.12), p + Vector3(0, 0.22, rail * 0.78), Color("#c49a61"))
			_box(world, Vector3(0.12, 0.16, 1.55), p + Vector3(-1.34, 0.22, 0), Color("#c49a61"))
			_box(world, Vector3(0.12, 0.16, 1.55), p + Vector3(1.34, 0.22, 0), Color("#c49a61"))
			var crop_group := Node3D.new()
			crop_group.position = p + Vector3(0, 0.2, 0)
			world.add_child(crop_group)
			crop_visuals.append(crop_group)
			_add_crop(crop_group, "Turnip", i)
			var plot_body := StaticBody3D.new()
			plot_body.position = p + Vector3(0, 0.36, 0)
			plot_body.input_ray_pickable = true
			var plot_collision := CollisionShape3D.new()
			var plot_shape := BoxShape3D.new()
			plot_shape.size = Vector3(2.7, 0.5, 1.65)
			plot_collision.shape = plot_shape
			plot_body.add_child(plot_collision)
			plot_body.input_event.connect(_on_plot_input.bind(i))
			world.add_child(plot_body)

		# Timber farmhouse, stone foundation and separate pitched roof pieces.
		_box(world, Vector3(3.25, 2.0, 2.55), Vector3(-5.15, 1.0, -3.7), Color("#b99462"))
		_box(world, Vector3(3.45, 0.28, 2.75), Vector3(-5.15, 0.16, -3.7), Color("#74624c"))
		_box(world, Vector3(1.9, 1.1, 0.16), Vector3(-5.15, 1.0, -2.39), Color("#5a392b"))
		_box(world, Vector3(3.8, 0.22, 1.75), Vector3(-5.15, 2.05, -3.7), Color("#7b4338"), Vector3(0, 0, 0.58))
		_box(world, Vector3(3.8, 0.22, 1.75), Vector3(-5.15, 2.05, -3.7), Color("#8e5140"), Vector3(0, 1.57, -0.58))
		_box(world, Vector3(0.62, 1.05, 0.12), Vector3(-5.15, 0.75, -2.35), Color("#4c3328"))
		_box(world, Vector3(0.55, 0.62, 0.12), Vector3(-5.95, 1.3, -2.34), Color("#8bc1bd"))

		# Orchard trees with visible trunks and layered crowns.
		for tree_pos in [Vector3(5.3, 0, -4.8), Vector3(6.6, 0, -2.7), Vector3(-6.8, 0, 1.8), Vector3(6.7, 0, 3.9)]:
			_cylinder(world, 0.16, 1.45, tree_pos + Vector3(0, 0.72, 0), Color("#68442f"))
			_sphere(world, 0.83, tree_pos + Vector3(0, 1.8, 0), Color("#426b43"))
			_sphere(world, 0.57, tree_pos + Vector3(0.48, 1.62, 0.08), Color("#527c49"))
			_sphere(world, 0.48, tree_pos + Vector3(-0.42, 1.58, -0.12), Color("#355b3b"))
			_sphere(world, 0.11, tree_pos + Vector3(0.35, 1.92, 0.5), Color("#d66c4c"))

		# A small brass-and-iron warden beside the beds.
		_cylinder(world, 0.38, 0.78, Vector3(4.25, 0.58, 0.1), Color("#a77a42"))
		_sphere(world, 0.42, Vector3(4.25, 1.22, 0.1), Color("#b88c4c"))
		_box(world, Vector3(0.56, 0.12, 0.16), Vector3(4.25, 1.25, -0.3), Color("#463d31"))
		_sphere(world, 0.09, Vector3(4.08, 1.25, -0.31), Color("#72e0d0"))
		_sphere(world, 0.09, Vector3(4.42, 1.25, -0.31), Color("#72e0d0"))
		_box(world, Vector3(0.16, 0.5, 0.18), Vector3(3.78, 0.62, 0.1), Color("#80613d"), Vector3(0, 0, -0.35))
		_box(world, Vector3(0.16, 0.5, 0.18), Vector3(4.72, 0.62, 0.1), Color("#80613d"), Vector3(0, 0, 0.35))

		# Farmer silhouette with tunic, head, arms and boots.
		_cylinder(world, 0.28, 0.82, Vector3(0.0, 0.62, 4.7), Color("#526b83"))
		_sphere(world, 0.24, Vector3(0.0, 1.2, 4.7), Color("#d4ad82"))
		_box(world, Vector3(0.54, 0.14, 0.52), Vector3(0.0, 1.42, 4.7), Color("#6c4935"))
		_box(world, Vector3(0.18, 0.55, 0.18), Vector3(-0.16, 0.22, 4.7), Color("#493b34"))
		_box(world, Vector3(0.18, 0.55, 0.18), Vector3(0.16, 0.22, 4.7), Color("#493b34"))

	func _on_plot_input(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int, index: int) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			plot_pressed.emit(index)
		elif event is InputEventScreenTouch and event.pressed:
			plot_pressed.emit(index)

	func _add_crop(parent: Node3D, crop_name: String, index: int) -> void:
		var color: Color = crop_colors.get(crop_name, Color("#74a65a"))
		for row in range(2):
			for col in range(4):
				var x := -0.82 + col * 0.54
				var z := -0.38 + row * 0.7
				var stem := _cylinder(parent, 0.035, 0.42, Vector3(x, 0.36, z), Color("#477343"))
				stem.rotation_degrees.z = -8.0
				_sphere(parent, 0.19, Vector3(x, 0.58, z), color)
				_sphere(parent, 0.13, Vector3(x - 0.13, 0.43, z + 0.08), Color("#65904c"))

	func set_plot_states(states: Array) -> void:
		if crop_visuals.is_empty():
			return
		for i in range(crop_visuals.size()):
			var group := crop_visuals[i]
			for child in group.get_children():
				child.queue_free()
			if i < states.size():
				var plot: Dictionary = states[i]
				var crop_name := str(plot.get("crop", ""))
				if crop_name != "" and not bool(plot.get("harvested", false)):
					_add_crop(group, crop_name, i)
