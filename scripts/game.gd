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
	art_panel.add_child(art)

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
	extends Control

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color("#74965d"))
		draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color("#9a8059"))
		for row in range(3):
			for col in range(4):
				var x := w * 0.12 + col * w * 0.21 + (row % 2) * 9
				var y := h * 0.24 + row * h * 0.17
				var diamond := PackedVector2Array([Vector2(x, y + 12), Vector2(x + 42, y - 3), Vector2(x + 84, y + 12), Vector2(x + 42, y + 28)])
				draw_colored_polygon(diamond, Color("#806044"))
				draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), Color("#d0a36d"), 2.0)
				for plant in range(3):
					var px := x + 20 + plant * 21
					draw_line(Vector2(px, y + 8), Vector2(px, y - 8), Color("#355b37"), 3)
					draw_circle(Vector2(px, y - 10), 4, Color("#e4bd68"))
		draw_rect(Rect2(w * 0.67, h * 0.16, w * 0.22, h * 0.25), Color("#d3b887"))
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.64, h * 0.18), Vector2(w * 0.78, h * 0.04), Vector2(w * 0.93, h * 0.18)]), Color("#744b40"))
		draw_rect(Rect2(w * 0.75, h * 0.28, w * 0.055, h * 0.13), Color("#47372f"))
		draw_circle(Vector2(w * 0.2, h * 0.73), 18, Color("#c59b4a"))
		draw_rect(Rect2(w * 0.18, h * 0.73, 40, 26), Color("#ad8540"))
		draw_circle(Vector2(w * 0.18, h * 0.7), 4, Color("#6ed1c1"))
		draw_circle(Vector2(w * 0.26, h * 0.7), 4, Color("#6ed1c1"))
		for i in range(9):
			var x := fmod(float(i) * 83.0, w)
			var y := h * 0.12 + fmod(float(i) * 37.0, h * 0.3)
			draw_rect(Rect2(x - 3, y, 6, 20), Color("#654832"))
			draw_circle(Vector2(x, y - 7), 14, Color("#355b42"))
