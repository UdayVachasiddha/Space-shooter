extends Node

const SAVE_PATH = "user://save_data.cfg"
var config = ConfigFile.new()

var score := 0
var best_score: int = 0

func _ready():
	# Load the personal best as soon as the game opens
	best_score = load_highscore()

func save_highscore(new_score: int):
	config.set_value("ScoreData", "highscore", new_score)
	config.save(SAVE_PATH)

func load_highscore() -> int:
	var err = config.load(SAVE_PATH)
	if err == OK:
		return config.get_value("ScoreData", "highscore", 0)
	return 0

