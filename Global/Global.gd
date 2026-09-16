extends Node

const SAVE_PATH = "user://save_data.cfg"
var config = ConfigFile.new()

signal font_changed(new_font: FontFile, font_id: String)
signal theme_color_changed(new_color: Color, color_id: String)

const FONTS: Dictionary = {
	"agency": {
		"id": "agency",
		"name": "Agency FB",
		"vibe": "Aerospace Tactical HUD",
		"path": "res://Graphics/Fonts/agency_fb.ttf"
	},
	"bahnschrift": {
		"id": "bahnschrift",
		"name": "Bahnschrift",
		"vibe": "Modern DIN Geometric",
		"path": "res://Graphics/Fonts/bahnschrift.ttf"
	},
	"consolas": {
		"id": "consolas",
		"name": "Consolas",
		"vibe": "Cybernetic Terminal Code",
		"path": "res://Graphics/Fonts/consolas.ttf"
	},
	"century_gothic": {
		"id": "century_gothic",
		"name": "Century Gothic",
		"vibe": "Deep-Space Minimalist",
		"path": "res://Graphics/Fonts/century_gothic.ttf"
	},
	"impact": {
		"id": "impact",
		"name": "Impact",
		"vibe": "Heavy Shmup Arcade",
		"path": "res://Graphics/Fonts/impact.ttf"
	},
	"inter": {
		"id": "inter",
		"name": "Inter",
		"vibe": "Clean Contemporary UI",
		"path": "res://Graphics/Fonts/inter.ttf"
	},
	"trebuchet": {
		"id": "trebuchet",
		"name": "Trebuchet MS",
		"vibe": "Humanist Military Comms",
		"path": "res://Graphics/Fonts/trebuchet_ms.ttf"
	},
	"garamond": {
		"id": "garamond",
		"name": "Garamond",
		"vibe": "Literary & Existential Drama",
		"path": "res://Graphics/Fonts/garamond.ttf"
	},
	"times": {
		"id": "times",
		"name": "Times New Roman",
		"vibe": "Classified Military Dossier",
		"path": "res://Graphics/Fonts/times_new_roman.ttf"
	}
}

const THEME_COLORS: Dictionary = {
	"cyan": {
		"id": "cyan",
		"name": "Cyber Cyan",
		"color": Color(0.0, 0.9, 1.0),
		"vibe": "Starfighter Tactical HUD"
	},
	"amber": {
		"id": "amber",
		"name": "Solar Amber",
		"color": Color(1.0, 0.72, 0.1),
		"vibe": "Cheyenne Command Overdrive"
	},
	"emerald": {
		"id": "emerald",
		"name": "Matrix Emerald",
		"color": Color(0.1, 0.95, 0.5),
		"vibe": "Quantum Bio-Telemetry"
	},
	"violet": {
		"id": "violet",
		"name": "Singularity Violet",
		"color": Color(0.85, 0.2, 1.0),
		"vibe": "Warp Anomaly Matrix"
	},
	"crimson": {
		"id": "crimson",
		"name": "Crimson Hazard",
		"color": Color(1.0, 0.2, 0.3),
		"vibe": "Red Alert Combat Protocol"
	},
	"titanium": {
		"id": "titanium",
		"name": "Titanium Ice",
		"color": Color(0.88, 0.96, 1.0),
		"vibe": "Monochrome Minimalist Terminal"
	}
}

var score := 0
var best_score: int = 0
var master_volume: float = 0.8
var is_fullscreen: bool = false
var current_font_id: String = "agency"
var current_theme_color_id: String = "cyan"
var loaded_font_cache: Dictionary = {}

# Story Mode: Protocol Echo-Zero state
var current_story_chapter: int = 1
var max_unlocked_chapter: int = 1
var story_completed: bool = false
var is_story_mode: bool = false

# --- Economy & Subway Surfers Revive System ---
var credits: int = 500
var keys: int = 3
var run_credits_collected: int = 0
var run_revives_used: int = 0
const MAX_RUN_REVIVES: int = 3

signal credits_changed(total_credits: int, delta_amount: int)
signal keys_changed(total_keys: int, delta_amount: int)

# --- Hangar & Starfighter Arsenal System ---
const SHIPS: Dictionary = {
	"vanguard": {
		"id": "vanguard",
		"name": "VANGUARD MK-I",
		"class": "BALANCED STARFIGHTER",
		"cost_credits": 0,
		"cost_keys": 0,
		"base_health": 3,
		"base_speed": 500.0,
		"base_fire_rate": 0.25,
		"base_magnet": 175.0,
		"ability": "Balanced thrusters and calibrated energy deflectors.",
		"skins": {
			"red": "res://Graphics/PNG/playerShip1_red.png",
			"blue": "res://Graphics/PNG/playerShip1_blue.png",
			"green": "res://Graphics/PNG/playerShip1_green.png",
			"orange": "res://Graphics/PNG/playerShip1_orange.png"
		}
	},
	"phantom": {
		"id": "phantom",
		"name": "PHANTOM STRIKER",
		"class": "AGILE INTERCEPTOR",
		"cost_credits": 1200,
		"cost_keys": 0,
		"base_health": 2,
		"base_speed": 620.0,
		"base_fire_rate": 0.18,
		"base_magnet": 190.0,
		"ability": "+24% Velocity & Rapid Twin Blasters. Fragile hull.",
		"skins": {
			"blue": "res://Graphics/PNG/playerShip2_blue.png",
			"red": "res://Graphics/PNG/playerShip2_red.png",
			"green": "res://Graphics/PNG/playerShip2_green.png",
			"orange": "res://Graphics/PNG/playerShip2_orange.png"
		}
	},
	"titan": {
		"id": "titan",
		"name": "TITAN DREADNOUGHT",
		"class": "HEAVY BATTLECRUISER",
		"cost_credits": 2500,
		"cost_keys": 0,
		"base_health": 4,
		"base_speed": 420.0,
		"base_fire_rate": 0.32,
		"base_magnet": 220.0,
		"ability": "+33% Hull Integrity & Heavy Plating Deflection.",
		"skins": {
			"red": "res://Graphics/PNG/playerShip3_red.png",
			"blue": "res://Graphics/PNG/playerShip3_blue.png",
			"green": "res://Graphics/PNG/playerShip3_green.png",
			"orange": "res://Graphics/PNG/playerShip3_orange.png"
		}
	},
	"sovereign": {
		"id": "sovereign",
		"name": "SOVEREIGN INTERCEPTOR",
		"class": "ALIEN MATRIX CRAFT",
		"cost_credits": 4000,
		"cost_keys": 5,
		"base_health": 3,
		"base_speed": 540.0,
		"base_fire_rate": 0.22,
		"base_magnet": 250.0,
		"ability": "Alien reverse-engineered matrix with wide collection aura.",
		"skins": {
			"blue": "res://Graphics/PNG/ufoBlue.png",
			"red": "res://Graphics/PNG/ufoRed.png",
			"green": "res://Graphics/PNG/ufoGreen.png",
			"yellow": "res://Graphics/PNG/ufoYellow.png"
		}
	}
}

const SUBSYSTEM_COSTS: Array[int] = [0, 150, 350, 750, 1500]

var equipped_ship: String = "vanguard"
var equipped_skins: Dictionary = {
	"vanguard": "red",
	"phantom": "blue",
	"titan": "red",
	"sovereign": "blue"
}
var unlocked_ships: Array = ["vanguard"]
var ship_upgrades: Dictionary = {
	"vanguard": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
	"phantom": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
	"titan": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
	"sovereign": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1}
}

signal ship_equipped(ship_id: String)
signal ship_skin_changed(ship_id: String, skin_id: String)
signal ship_subsystem_upgraded(ship_id: String, subsystem: String, new_level: int)

func _ready():
	best_score = load_highscore()
	load_settings()
	load_story_progress()
	load_economy()
	load_hangar()
	apply_settings()
	
	# Hook node additions so any dynamically instantiated UI inherits current font
	if is_inside_tree() and get_tree():
		get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node):
	var f = get_current_font()
	if f:
		_apply_font_to_single_node(node, f)

func get_current_font() -> FontFile:
	if loaded_font_cache.has(current_font_id):
		return loaded_font_cache[current_font_id]
	if FONTS.has(current_font_id):
		var path = FONTS[current_font_id].path
		var font_res = load(path)
		if font_res is FontFile:
			loaded_font_cache[current_font_id] = font_res
			return font_res
	return null

func get_current_theme_color() -> Color:
	var col_info = THEME_COLORS.get(current_theme_color_id, THEME_COLORS["cyan"])
	return col_info.color

func set_global_font(font_id: String):
	if not FONTS.has(font_id):
		return
	current_font_id = font_id
	config.set_value("Settings", "font_id", current_font_id)
	config.save(SAVE_PATH)
	var f = get_current_font()
	if f:
		ThemeDB.fallback_font = f
		if is_inside_tree() and get_tree() and get_tree().root:
			apply_font_to_tree(get_tree().root, f)
		font_changed.emit(f, current_font_id)

func set_theme_color(color_id: String):
	if not THEME_COLORS.has(color_id):
		return
	current_theme_color_id = color_id
	config.set_value("Settings", "theme_color_id", current_theme_color_id)
	config.save(SAVE_PATH)
	var col = get_current_theme_color()
	theme_color_changed.emit(col, current_theme_color_id)

func apply_font_to_tree(root_node: Node, font: FontFile):
	if not root_node or not font:
		return
	_apply_font_to_single_node(root_node, font)
	for child in root_node.get_children():
		apply_font_to_tree(child, font)

func _apply_font_to_single_node(node: Node, font: FontFile):
	if node is Label or node is Button:
		node.add_theme_font_override("font", font)
	elif node is RichTextLabel:
		node.add_theme_font_override("normal_font", font)
		node.add_theme_font_override("bold_font", font)
		node.add_theme_font_override("italics_font", font)
		node.add_theme_font_override("bold_italics_font", font)
		node.add_theme_font_override("mono_font", font)
	elif node is LineEdit or node is TextEdit:
		node.add_theme_font_override("font", font)

func save_highscore(new_score: int):
	config.set_value("ScoreData", "highscore", new_score)
	config.save(SAVE_PATH)

func load_highscore() -> int:
	var err = config.load(SAVE_PATH)
	if err == OK:
		return config.get_value("ScoreData", "highscore", 0)
	return 0

func reset_highscore():
	best_score = 0
	save_highscore(0)

func save_settings(vol: float, fullscreen: bool, font_id: String = "", color_id: String = ""):
	master_volume = clampf(vol, 0.0, 1.0)
	is_fullscreen = fullscreen
	if font_id != "" and FONTS.has(font_id):
		current_font_id = font_id
	if color_id != "" and THEME_COLORS.has(color_id):
		current_theme_color_id = color_id
		
	config.set_value("Settings", "master_volume", master_volume)
	config.set_value("Settings", "fullscreen", is_fullscreen)
	config.set_value("Settings", "font_id", current_font_id)
	config.set_value("Settings", "theme_color_id", current_theme_color_id)
	config.save(SAVE_PATH)
	apply_settings()

func load_settings():
	var err = config.load(SAVE_PATH)
	if err == OK:
		master_volume = config.get_value("Settings", "master_volume", 0.8)
		is_fullscreen = config.get_value("Settings", "fullscreen", false)
		current_font_id = config.get_value("Settings", "font_id", "agency")
		if not FONTS.has(current_font_id):
			current_font_id = "agency"
		current_theme_color_id = config.get_value("Settings", "theme_color_id", "cyan")

func apply_settings():
	# Master bus is at index 0
	var master_bus_idx = AudioServer.get_bus_index("Master")
	if master_bus_idx != -1:
		if master_volume <= 0.01:
			AudioServer.set_bus_mute(master_bus_idx, true)
		else:
			AudioServer.set_bus_mute(master_bus_idx, false)
			AudioServer.set_bus_volume_db(master_bus_idx, linear_to_db(master_volume))
	
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		
	var f = get_current_font()
	if f:
		ThemeDB.fallback_font = f
		if is_inside_tree() and get_tree() and get_tree().root:
			apply_font_to_tree(get_tree().root, f)
		font_changed.emit(f, current_font_id)
		
	var col = get_current_theme_color()
	theme_color_changed.emit(col, current_theme_color_id)

func save_story_progress(chapter_unlocked: int, completed: bool):
	max_unlocked_chapter = maxi(max_unlocked_chapter, chapter_unlocked)
	if completed:
		story_completed = true
	config.set_value("StoryData", "max_unlocked_chapter", max_unlocked_chapter)
	config.set_value("StoryData", "story_completed", story_completed)
	config.save(SAVE_PATH)

func load_story_progress():
	var err = config.load(SAVE_PATH)
	if err == OK:
		max_unlocked_chapter = config.get_value("StoryData", "max_unlocked_chapter", 1)
		story_completed = config.get_value("StoryData", "story_completed", false)
	else:
		max_unlocked_chapter = 1
		story_completed = false

func reset_story_progress():
	max_unlocked_chapter = 1
	story_completed = false
	current_story_chapter = 1
	config.set_value("StoryData", "max_unlocked_chapter", 1)
	config.set_value("StoryData", "story_completed", false)
	config.save(SAVE_PATH)

# --- Economy System & Key Revive Methods ---
func add_credits(amount: int):
	if amount <= 0:
		return
	credits += amount
	run_credits_collected += amount
	save_economy()
	credits_changed.emit(credits, amount)

func spend_credits(amount: int) -> bool:
	if amount <= 0:
		return true
	if credits >= amount:
		credits -= amount
		save_economy()
		credits_changed.emit(credits, -amount)
		return true
	return false

func add_keys(amount: int):
	if amount <= 0:
		return
	keys += amount
	save_economy()
	keys_changed.emit(keys, amount)

func spend_keys(amount: int) -> bool:
	if amount <= 0:
		return true
	if keys >= amount:
		keys -= amount
		save_economy()
		keys_changed.emit(keys, -amount)
		return true
	return false

func get_next_revive_cost() -> int:
	# Escalation: 1st revive = 1 key, 2nd = 2 keys, 3rd = 4 keys
	return int(pow(2, run_revives_used))

func can_revive() -> bool:
	return run_revives_used < MAX_RUN_REVIVES and keys >= get_next_revive_cost()

func reset_run_economy():
	run_credits_collected = 0
	run_revives_used = 0

func save_economy():
	config.set_value("Economy", "credits", credits)
	config.set_value("Economy", "keys", keys)
	config.save(SAVE_PATH)

func load_economy():
	var err = config.load(SAVE_PATH)
	if err == OK:
		credits = config.get_value("Economy", "credits", 500)
		keys = config.get_value("Economy", "keys", 3)
	else:
		credits = 500
		keys = 3
