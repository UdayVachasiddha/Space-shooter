extends Node

const SAVE_PATH = "user://save_data.cfg"
var config = ConfigFile.new()

var score := 0
var best_score: int = 0
var master_volume: float = 0.8
var is_fullscreen: bool = false

func _ready():
	best_score = load_highscore()
	load_settings()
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
