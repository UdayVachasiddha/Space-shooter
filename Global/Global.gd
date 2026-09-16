extends Node

const SAVE_PATH = "user://save_data.cfg"
var config = ConfigFile.new()

var score := 0
var best_score: int = 0
var master_volume: float = 0.8
var is_fullscreen: bool = false

# Story Mode: Protocol Echo-Zero state
var current_story_chapter: int = 1
var max_unlocked_chapter: int = 1
var story_completed: bool = false
var is_story_mode: bool = false
var is_debug_overlay_hovered: bool = false
var prologue_seen: bool = false
var chapter_deaths: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}

func record_chapter_death(chapter: int) -> void:
	if not chapter_deaths.has(chapter):
		chapter_deaths[chapter] = 0
	chapter_deaths[chapter] += 1

func get_chapter_deaths(chapter: int) -> int:
	return chapter_deaths.get(chapter, 0)

func reset_chapter_deaths(chapter: int) -> void:
	chapter_deaths[chapter] = 0

func _ready():
	best_score = load_highscore()
	load_settings()
	load_story_progress()
	apply_settings()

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

func save_settings(vol: float, fullscreen: bool):
	master_volume = clampf(vol, 0.0, 1.0)
	is_fullscreen = fullscreen
	config.set_value("Settings", "master_volume", master_volume)
	config.set_value("Settings", "fullscreen", is_fullscreen)
	config.save(SAVE_PATH)
	apply_settings()

func load_settings():
	var err = config.load(SAVE_PATH)
	if err == OK:
		master_volume = config.get_value("Settings", "master_volume", 0.8)
		is_fullscreen = config.get_value("Settings", "fullscreen", false)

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
	prologue_seen = false
	chapter_deaths = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	config.set_value("StoryData", "max_unlocked_chapter", 1)
	config.set_value("StoryData", "story_completed", false)
	config.save(SAVE_PATH)
