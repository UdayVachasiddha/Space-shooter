extends Node

const KENNEY_FUTURE_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")
const STAR_WARS_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

const SAVE_PATH = "user://save_data.cfg"
var config = ConfigFile.new()

signal font_changed(new_font: FontFile, font_id: String)
signal theme_color_changed(new_color: Color, color_id: String)

const FONTS: Dictionary = {
	"kenney": {
		"id": "kenney",
		"name": "Kenney Future",
		"vibe": "Clean Sci-Fi Aerospace",
		"path": "res://Graphics/Fonts/kenney_future.ttf"
	},
	"starwars": {
		"id": "starwars",
		"name": "Star Wars / Star Jedi",
		"vibe": "Galactic Space Opera",
		"path": "res://Graphics/Fonts/kenney_future.ttf"
	},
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
var current_font_id: String = "kenney"
var current_theme_color_id: String = "cyan"
var loaded_font_cache: Dictionary = {}
var last_selected_mode: String = "practice"

# Story Mode: Protocol Echo-Zero state
var current_story_chapter: int = 1
var max_unlocked_chapter: int = 1
var story_completed: bool = false
var is_story_mode: bool = false
var chapter_deaths: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}

# Chaos Mode: Debuff Roulette state
var is_chaos_mode: bool = false
var chaos_best_score: int = 0

# Endless Runner: 4-Map System
var current_endless_map: String = "map1_inertia"
var map_highscores: Dictionary = {
	"map1_inertia": 0,
	"map2_depth": 0,
	"map3_ghost": 0,
	"map4_mirror": 0
}

const ENDLESS_MAPS: Dictionary = {
	"map1_inertia": {
		"id": "map1_inertia",
		"name": "MAP 1: INERTIA & TIME",
		"subtitle": "KINETIC DRIFT // SLOWED ASTEROID VELOCITY",
		"scene": "res://Scenes/Endless/map1_inertia.tscn",
		"description": "Momentum-based spacecraft movement with low drag, contrasting against slowed asteroid drift in deep temporal stasis."
	},
	"map2_depth": {
		"id": "map2_depth",
		"name": "MAP 2: DEPTH ILLUSION",
		"subtitle": "2.5D PERSPECTIVE // SPATIAL FORESHORTENING",
		"scene": "res://Scenes/Endless/map2_depth.tscn",
		"description": "Visual depth perspective on a 2D plane: meteors and alien hazards descend from deep space, expanding as they breach your plane."
	},
	"map3_ghost": {
		"id": "map3_ghost",
		"name": "MAP 3: THE GHOST MAP",
		"subtitle": "GHOST SHIFT // POWERUP DISPLACEMENT // PHANTOM HAZARDS",
		"scene": "res://Scenes/Endless/map3_ghost.tscn",
		"description": "Colliding with the Ghost Meteor spawns your spectral avatar. The Ghost takes damage while the original body uses displaced powerups."
	},
	"map4_mirror": {
		"id": "map4_mirror",
		"name": "MAP 4: QUANTUM MIRROR",
		"subtitle": "REALITY INVERSION // SYMMETRIC ECHOES",
		"scene": "res://Scenes/Endless/map4_mirror.tscn",
		"description": "The simulation reality seam splits space. Mirrored asteroid echoes and inverted hazards challenge sensory perception."
	}
}

# Practice Mode: Flight Academy state
var practice_completed: bool = false
signal practice_completed_reward_claimed(credits_amount: int, keys_amount: int)

func record_story_death(chapter: int):
	if not chapter_deaths.has(chapter):
		chapter_deaths[chapter] = 0
	chapter_deaths[chapter] += 1

func get_story_deaths(chapter: int) -> int:
	return chapter_deaths.get(chapter, 0)

func save_map_highscore(map_id: String, new_score: int):
	if new_score > map_highscores.get(map_id, 0):
		map_highscores[map_id] = new_score
		config.set_value("ScoreData", "map_hs_" + map_id, new_score)
		config.save(SAVE_PATH)

func get_map_highscore(map_id: String) -> int:
	if not map_highscores.has(map_id):
		map_highscores[map_id] = config.get_value("ScoreData", "map_hs_" + map_id, 0)
	return map_highscores.get(map_id, 0)

func save_chaos_highscore(new_score: int):
	if new_score > chaos_best_score:
		chaos_best_score = new_score
		config.set_value("ScoreData", "chaos_highscore", new_score)
		config.save(SAVE_PATH)

func get_chaos_highscore() -> int:
	chaos_best_score = config.get_value("ScoreData", "chaos_highscore", chaos_best_score)
	return chaos_best_score

# --- Economy & Subway Surfers Revive System ---
var credits: int = 500
var keys: int = 3
var run_credits_collected: int = 0
var run_revives_used: int = 0
const MAX_RUN_REVIVES: int = 3

signal credits_changed(total_credits: int, delta_amount: int)
signal keys_changed(total_keys: int, delta_amount: int)

# --- Sector & Biome System (Pillar Three) ---
var current_sector_id: String = "debris"
signal sector_changed(new_sector_id: String, sector_data: Dictionary)

# --- Hangar & Starfighter Arsenal System ---
const SHIPS: Dictionary = {
	"vanguard": {
		"id": "vanguard",
		"name": "VANGUARD MK-I",
		"class": "BALANCED STARFIGHTER",
		"cost_credits": 0,
		"cost_keys": 0,
		"base_health": 100.0,
		"base_speed": 500.0,
		"base_fire_rate": 0.25,
		"base_magnet": 175.0,
		"ability": "Balanced thrusters with calibrated 30% impact armor plating.",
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
		"base_health": 100.0,
		"base_speed": 620.0,
		"base_fire_rate": 0.18,
		"base_magnet": 190.0,
		"ability": "+24% Velocity & Twin Blasters. Lightweight 36% impact profile.",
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
		"base_health": 100.0,
		"base_speed": 420.0,
		"base_fire_rate": 0.32,
		"base_magnet": 220.0,
		"ability": "Heavy Juggernaut Plating. -20% incoming damage (24% base impact).",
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
		"base_health": 100.0,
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
	load_practice_progress()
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

func get_current_font() -> Font:
	if current_font_id == "starwars" or not FONTS.has(current_font_id):
		current_font_id = "kenney"
	if not loaded_font_cache.has(current_font_id):
		var font_info = FONTS.get(current_font_id, FONTS["kenney"])
		if ResourceLoader.exists(font_info.path):
			loaded_font_cache[current_font_id] = load(font_info.path)
		else:
			loaded_font_cache[current_font_id] = KENNEY_FUTURE_FONT
	return loaded_font_cache.get(current_font_id, KENNEY_FUTURE_FONT)

func get_current_theme_color() -> Color:
	var col_info = THEME_COLORS.get(current_theme_color_id, THEME_COLORS["cyan"])
	return col_info.color

func set_global_font(font_id: String = "kenney"):
	current_font_id = font_id if FONTS.has(font_id) else "kenney"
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

func apply_font_to_tree(root_node: Node, font: Font):
	if not root_node or not font:
		return
	_apply_font_to_single_node(root_node, font)
	for child in root_node.get_children():
		apply_font_to_tree(child, font)

func _apply_font_recursively(root_node: Node, font: Font):
	apply_font_to_tree(root_node, font)

func _apply_font_to_single_node(node: Node, font: Font):
	if not node or not font:
		return
	# Never alter dialogue, cutscenes, radio broadcasts, or protected nodes
	if node.is_in_group("dialogue") or node.is_in_group("preserve_font"):
		return
	if node.name in ["ContentLabel", "SpeakerName", "SpeakerTag", "EmotionBadge", "PromptLabel", "SubtitleContent", "RadioMessage", "Callsign", "TickerText", "AdvancePrompt", "SkipPrompt", "InstructionLabel"]:
		return
	var curr = node.get_parent()
	while curr:
		if curr.is_in_group("dialogue") or curr.is_in_group("preserve_font") or curr.name in ["DialogueBox", "PrologueCutscene", "RadioChatter", "HUD", "SubtitleBar", "InstructorBanner"]:
			return
		curr = curr.get_parent()

	if node is Button:
		if node.text == "◀" or node.text == "▶":
			return
		node.add_theme_font_override("font", font)
	elif node is Label:
		# Preserve technical & settings labels from Star Wars font mapping
		if node.name in ["VolumeValue", "VolumeNumber", "PercentLabel", "VolumeLabel", "ModeLabel"] or node.text in ["VOLUME", "MODE", "Volume", "Mode"] or "%" in node.text:
			return
		var p = node.get_parent()
		if p and p.name in ["VolumeRow", "ModeRow", "VolumeValueBox"]:
			return
		# Preserve Help Manual labels from unreadable Star Wars glyph conversion
		var help_parent = node.get_parent()
		while help_parent:
			if help_parent.name == "HowToPlayModal":
				if node.name != "Title":
					return
				break
			help_parent = help_parent.get_parent()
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
		chaos_best_score = config.get_value("ScoreData", "chaos_highscore", 0)
		for map_id in ENDLESS_MAPS.keys():
			map_highscores[map_id] = config.get_value("ScoreData", "map_hs_" + map_id, 0)
		return config.get_value("ScoreData", "highscore", 0)
	return 0

func reset_highscore():
	best_score = 0
	save_highscore(0)

func set_master_volume(vol: float):
	master_volume = clampf(vol, 0.0, 1.0)
	var master_bus_idx = AudioServer.get_bus_index("Master")
	if master_bus_idx != -1:
		if master_volume <= 0.01:
			AudioServer.set_bus_mute(master_bus_idx, true)
		else:
			AudioServer.set_bus_mute(master_bus_idx, false)
			AudioServer.set_bus_volume_db(master_bus_idx, linear_to_db(master_volume))
	config.set_value("Settings", "master_volume", master_volume)
	config.save(SAVE_PATH)

func save_settings(vol: float, fullscreen: bool, font_id: String = "", color_id: String = ""):
	master_volume = clampf(vol, 0.0, 1.0)
	is_fullscreen = fullscreen
	var font_was_changed: bool = false
	if font_id != "" and font_id != current_font_id and FONTS.has(font_id):
		current_font_id = font_id
		font_was_changed = true
	if color_id != "" and THEME_COLORS.has(color_id):
		current_theme_color_id = color_id
		
	config.set_value("Settings", "master_volume", master_volume)
	config.set_value("Settings", "fullscreen", is_fullscreen)
	config.set_value("Settings", "font_id", current_font_id)
	config.set_value("Settings", "theme_color_id", current_theme_color_id)
	config.save(SAVE_PATH)
	
	# Apply audio & display settings without touching fonts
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
		
	if font_was_changed:
		var f = get_current_font()
		if f:
			ThemeDB.fallback_font = f
			font_changed.emit(f, current_font_id)

func load_settings():
	var err = config.load(SAVE_PATH)
	if err == OK:
		master_volume = config.get_value("Settings", "master_volume", 0.8)
		is_fullscreen = config.get_value("Settings", "fullscreen", false)
		current_font_id = config.get_value("Settings", "font_id", "kenney")
		if current_font_id == "starwars" or not FONTS.has(current_font_id):
			current_font_id = "kenney"
		current_theme_color_id = config.get_value("Settings", "theme_color_id", "cyan")
		last_selected_mode = config.get_value("Settings", "last_selected_mode", "practice")

func set_last_selected_mode(mode: String):
	if mode in ["endless", "story", "multiplayer", "practice"]:
		last_selected_mode = mode
		config.set_value("Settings", "last_selected_mode", last_selected_mode)
		config.save(SAVE_PATH)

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
	chapter_deaths = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	config.set_value("StoryData", "max_unlocked_chapter", 1)
	config.set_value("StoryData", "story_completed", false)
	config.save(SAVE_PATH)

# --- Practice Mode Save & Load ---
func save_practice_progress(completed: bool):
	practice_completed = completed
	config.set_value("PracticeData", "practice_completed", practice_completed)
	config.save(SAVE_PATH)

func load_practice_progress():
	var err = config.load(SAVE_PATH)
	if err == OK:
		practice_completed = config.get_value("PracticeData", "practice_completed", false)
	else:
		practice_completed = false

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
	current_sector_id = "debris"

# --- Sector System Methods ---
func get_current_sector_data() -> Dictionary:
	return SectorData.get_sector(current_sector_id)

func get_sector_credit_multiplier() -> float:
	return get_current_sector_data().get("credit_mult", 1.0)

func get_sector_key_multiplier() -> float:
	return get_current_sector_data().get("key_chance_mult", 1.0)

func get_sector_speed_multiplier() -> float:
	return get_current_sector_data().get("meteor_speed_mult", 1.0)

func get_sector_spawn_multiplier() -> float:
	return get_current_sector_data().get("meteor_spawn_mult", 1.0)

func get_sector_combo_cap() -> int:
	return get_current_sector_data().get("combo_cap", 5)

func set_current_sector(sector_id: String):
	current_sector_id = sector_id
	var data = get_current_sector_data()
	sector_changed.emit(current_sector_id, data)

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

# --- Hangar & Starfighter Arsenal Engine ---
func unlock_ship(ship_id: String) -> bool:
	if not SHIPS.has(ship_id):
		return false
	if unlocked_ships.has(ship_id):
		return true
	var spec = SHIPS[ship_id]
	var credit_cost = spec.get("cost_credits", 0)
	var key_cost = spec.get("cost_keys", 0)
	
	if credits >= credit_cost and keys >= key_cost:
		spend_credits(credit_cost)
		spend_keys(key_cost)
		unlocked_ships.append(ship_id)
		if not ship_upgrades.has(ship_id):
			ship_upgrades[ship_id] = {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1}
		save_hangar()
		return true
	return false

func equip_ship(ship_id: String) -> bool:
	if not SHIPS.has(ship_id):
		return false
	if not unlocked_ships.has(ship_id):
		return false
	equipped_ship = ship_id
	save_hangar()
	ship_equipped.emit(ship_id)
	return true

func set_ship_skin(ship_id: String, skin_id: String):
	if not SHIPS.has(ship_id):
		return
	var spec = SHIPS[ship_id]
	if spec.skins.has(skin_id):
		equipped_skins[ship_id] = skin_id
		save_hangar()
		ship_skin_changed.emit(ship_id, skin_id)

func get_ship_skin(ship_id: String) -> String:
	return equipped_skins.get(ship_id, "red")

func get_ship_texture(ship_id: String) -> String:
	if not SHIPS.has(ship_id):
		return "res://Graphics/PNG/playerShip1_red.png"
	var spec = SHIPS[ship_id]
	var skin_id = get_ship_skin(ship_id)
	return spec.skins.get(skin_id, spec.skins.values()[0])

func get_equipped_ship_texture() -> String:
	if is_story_mode:
		return "res://Graphics/PNG/playerShip1_red.png"
	return get_ship_texture(equipped_ship)

func get_ship_subsystem_level(ship_id: String, subsystem: String) -> int:
	if not ship_upgrades.has(ship_id):
		ship_upgrades[ship_id] = {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1}
	return ship_upgrades[ship_id].get(subsystem, 1)

func get_subsystem_cost(current_level: int) -> int:
	if current_level >= 5:
		return -1
	return SUBSYSTEM_COSTS[current_level]

func upgrade_ship_subsystem(ship_id: String, subsystem: String) -> bool:
	if not SHIPS.has(ship_id):
		return false
	var cur_lvl = get_ship_subsystem_level(ship_id, subsystem)
	if cur_lvl >= 5:
		return false
	var cost = get_subsystem_cost(cur_lvl)
	if cost <= 0 or spend_credits(cost):
		ship_upgrades[ship_id][subsystem] = cur_lvl + 1
		save_hangar()
		ship_subsystem_upgraded.emit(ship_id, subsystem, cur_lvl + 1)
		return true
	return false

func get_effective_speed(ship_id: String = "") -> float:
	if is_story_mode:
		return 500.0
	var sid = ship_id if ship_id != "" else equipped_ship
	var base_spd = SHIPS.get(sid, SHIPS["vanguard"]).base_speed
	var lvl = get_ship_subsystem_level(sid, "thrusters")
	return base_spd + ((lvl - 1) * 35.0)

func get_effective_fire_rate(ship_id: String = "") -> float:
	if is_story_mode:
		return 0.25
	var sid = ship_id if ship_id != "" else equipped_ship
	var base_fr = SHIPS.get(sid, SHIPS["vanguard"]).base_fire_rate
	var lvl = get_ship_subsystem_level(sid, "cannons")
	return maxf(base_fr * (1.0 - ((lvl - 1) * 0.08)), 0.08)

func get_effective_max_health(_ship_id: String = "") -> float:
	return 100.0

func get_effective_damage_taken_mult(ship_id: String = "") -> float:
	if is_story_mode:
		return 1.0
	var sid = ship_id if ship_id != "" else equipped_ship
	var base_mult: float = 1.0
	match sid:
		"vanguard": base_mult = 1.0
		"phantom": base_mult = 1.2
		"titan": base_mult = 0.8
		"sovereign": base_mult = 0.9333
		_: base_mult = 1.0
	var lvl = get_ship_subsystem_level(sid, "hull") # 1 to 5
	# Tier 1 = 1.0 (30% dmg), Tier 2 = 0.8333 (25% dmg), Tier 3 = 0.6667 (20% dmg), Tier 4 = 0.5000 (15% dmg), Tier 5 = 0.3333 (10% dmg)
	var tier_factor: float = 1.0 - (float(lvl - 1) * (1.0 / 6.0))
	return base_mult * tier_factor

func get_effective_meteor_damage(ship_id: String = "") -> float:
	var mult = get_effective_damage_taken_mult(ship_id)
	return snappedf(30.0 * mult, 0.1)

func get_effective_laser_damage(ship_id: String = "") -> float:
	var mult = get_effective_damage_taken_mult(ship_id)
	return snappedf(10.0 * mult, 0.1)

func get_damage_dampening_percentage(ship_id: String = "") -> float:
	if is_story_mode:
		return 0.0
	var sid = ship_id if ship_id != "" else equipped_ship
	var lvl = get_ship_subsystem_level(sid, "hull")
	# Returns 0.0% at Tier 1, up to 66.7% at Tier 5
	return snappedf(float(lvl - 1) * 16.67, 0.1)

func get_effective_magnet_radius(ship_id: String = "") -> float:
	if is_story_mode:
		return 120.0
	var sid = ship_id if ship_id != "" else equipped_ship
	var base_mag = SHIPS.get(sid, SHIPS["vanguard"]).base_magnet
	var lvl = get_ship_subsystem_level(sid, "magnet")
	return base_mag + ((lvl - 1) * 45.0)

func save_hangar():
	config.set_value("Hangar", "equipped_ship", equipped_ship)
	config.set_value("Hangar", "unlocked_ships", unlocked_ships)
	config.set_value("Hangar", "equipped_skins", equipped_skins)
	config.set_value("Hangar", "ship_upgrades", ship_upgrades)
	config.save(SAVE_PATH)

func load_hangar():
	var err = config.load(SAVE_PATH)
	if err == OK:
		equipped_ship = config.get_value("Hangar", "equipped_ship", "vanguard")
		unlocked_ships = config.get_value("Hangar", "unlocked_ships", ["vanguard"])
		equipped_skins = config.get_value("Hangar", "equipped_skins", {
			"vanguard": "red",
			"phantom": "blue",
			"titan": "red",
			"sovereign": "blue"
		})
		ship_upgrades = config.get_value("Hangar", "ship_upgrades", {
			"vanguard": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
			"phantom": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
			"titan": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
			"sovereign": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1}
		})
	else:
		equipped_ship = "vanguard"
		unlocked_ships = ["vanguard"]
		equipped_skins = {
			"vanguard": "red",
			"phantom": "blue",
			"titan": "red",
			"sovereign": "blue"
		}
		ship_upgrades = {
			"vanguard": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
			"phantom": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
			"titan": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1},
			"sovereign": {"hull": 1, "cannons": 1, "thrusters": 1, "magnet": 1}
		}
