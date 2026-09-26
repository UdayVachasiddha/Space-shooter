class_name RunnerMapData
extends RefCounted

const MAPS: Dictionary = {
	1: {
		"id": 1,
		"key": "debris",
		"code": "MAP 01 // SECTOR 01",
		"name": "ORBITAL DEBRIS FIELD",
		"subtitle": "Standard Space Combat",
		"bg_tex": "res://Graphics/Backgrounds/darkPurple.png",
		"theme_color": Color(0.65, 0.4, 1.0),
		"speed_mult": 0.5,
		"spawn_wait": 0.65,
		"is_25d": false,
		"slippery": false,
		"modifier_tag": "STANDARD GRAVITY // 0.5x SPEED",
		"desc": "Standard engagement zone. Predictable flight controls and meteor patterns.",
		"badge": "CLASSIC"
	},
	2: {
		"id": 2,
		"key": "drift",
		"code": "MAP 02 // SECTOR 02",
		"name": "DRIFT NEBULA",
		"subtitle": "Inertial Drift Zone",
		"bg_tex": "res://Graphics/Backgrounds/black.png",
		"theme_color": Color(0.2, 0.9, 1.0),
		"speed_mult": 0.5,
		"spawn_wait": 0.60,
		"is_25d": false,
		"slippery": true,
		"modifier_tag": "INERTIAL DRIFT // 0.5x SPEED",
		"desc": "Calibrated zero-G drift mechanics through a nebula. Reduced traction makes evasion slippery.",
		"badge": "SLIPPERY DRIFT"
	},
	3: {
		"id": 3,
		"key": "mode7_hyperway",
		"code": "MAP 03 // SECTOR 03",
		"name": "STARFOX TRENCH",
		"subtitle": "2.5D Radial Matrix",
		"bg_tex": "res://Graphics/Backgrounds/black.png",
		"theme_color": Color(0.15, 0.95, 1.0),
		"speed_mult": 0.65,
		"spawn_wait": 0.50,
		"is_25d": true,
		"is_mode7_radial": true,
		"slippery": false,
		"modifier_tag": "TRUE 2.5D RADIAL PROJECTION // MODE-7 FLOOR",
		"desc": "Groundbreaking 2.5D pseudo-3D flight arena. Asteroids emerge from the vanishing horizon via radial Z-projection.",
		"badge": "TRUE 2.5D"
	},
	4: {
		"id": 4,
		"key": "ghost",
		"code": "MAP 04 // SECTOR 04",
		"name": "PHANTOM NEBULA",
		"subtitle": "Spectral Illusion Space",
		"bg_tex": "res://Graphics/Backgrounds/phantom_bg.png",
		"theme_color": Color(0.2, 1.0, 0.5),
		"speed_mult": 0.5,
		"spawn_wait": 0.60,
		"is_25d": false,
		"slippery": false,
		"modifier_tag": "ILLUSION PROTOCOL // BEWARE THE SHADOWS",
		"desc": "Anomalous space where meteors and enemies form illusions. Spectral hazards trigger phantom states.",
		"badge": "PHANTOM"
	},
	5: {
		"id": 5,
		"key": "chaos",
		"code": "MAP 05 // SECTOR 05",
		"name": "CHAOS DIMENSION",
		"subtitle": "Inverted Reality",
		"bg_tex": "res://Graphics/Backgrounds/purple.png",
		"theme_color": Color(1.0, 0.2, 0.2),
		"speed_mult": 0.6,
		"spawn_wait": 0.55,
		"is_25d": false,
		"slippery": false,
		"modifier_tag": "INVERTED LAWS // ENEMIES ARE METEORS",
		"desc": "The laws of physics are reversed. Meteors behave like enemy fighters and enemies act like meteors.",
		"badge": "CHAOS"
	}
}

static func get_map(map_id: int) -> Dictionary:
	return MAPS.get(map_id, MAPS[1])
