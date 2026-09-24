class_name RunnerMapData
extends RefCounted

const MAPS: Dictionary = {
	1: {
		"id": 1,
		"key": "debris",
		"code": "MAP 01 // SECTOR 01",
		"name": "ORBITAL DEBRIS FIELD",
		"subtitle": "Inertial Drift Zone",
		"bg_tex": "res://Graphics/Backgrounds/darkPurple.png",
		"theme_color": Color(0.65, 0.4, 1.0),
		"speed_mult": 0.5,
		"spawn_wait": 0.65,
		"is_25d": false,
		"slippery": true,
		"modifier_tag": "INERTIAL DRIFT // 0.5x SPEED",
		"desc": "Calibrated zero-G drift mechanics through an asteroid belt. Reduced meteor velocity allows precise evasion.",
		"badge": "CLASSIC DRIFT"
	},
	2: {
		"id": 2,
		"key": "cygnus",
		"code": "MAP 02 // SECTOR 02",
		"name": "CYGNUS RADIANT TRENCH",
		"subtitle": "2.5D Deep Space Matrix",
		"bg_tex": "res://Graphics/Backgrounds/black.png",
		"theme_color": Color(0.2, 0.9, 1.0),
		"speed_mult": 0.5,
		"spawn_wait": 0.60,
		"is_25d": true,
		"slippery": false,
		"modifier_tag": "2.5D DEPTH MATRIX // 0.5x SPEED",
		"desc": "Deep space void with 2.5D celestial perspective, directional 3D asteroid lighting, and slowed approaching debris.",
		"badge": "2.5D PERSPECTIVE"
	},
	3: {
		"id": 3,
		"key": "corona",
		"code": "MAP 03 // SECTOR 03",
		"name": "SOLAR CORONA HAZARD",
		"subtitle": "Superheated Thermal Flare",
		"bg_tex": "res://Graphics/Backgrounds/purple.png",
		"theme_color": Color(1.0, 0.55, 0.1),
		"speed_mult": 0.55,
		"spawn_wait": 0.55,
		"is_25d": false,
		"slippery": false,
		"modifier_tag": "THERMAL GLOW // 0.55x SPEED",
		"desc": "Solar flare radiation zone with glowing molten meteoroids descending at calibrated sub-light speed.",
		"badge": "SOLAR FLARE"
	},
	4: {
		"id": 4,
		"key": "void",
		"code": "MAP 04 // SECTOR 04",
		"name": "SOVEREIGN CYBER VOID",
		"subtitle": "Singularity Overdrive",
		"bg_tex": "res://Graphics/Backgrounds/black.png",
		"theme_color": Color(0.9, 0.2, 1.0),
		"speed_mult": 1.25,
		"spawn_wait": 0.38,
		"is_25d": false,
		"slippery": false,
		"modifier_tag": "SINGULARITY OVERDRIVE // FULL SPEED",
		"desc": "Gravitational anomaly zone near a singularity. Uncapped asteroid velocities test peak evasion reflexes.",
		"badge": "OVERDRIVE"
	},
	5: {
		"id": 5,
		"key": "ghost",
		"code": "MAP 05 // SECTOR 05",
		"name": "PHANTOM NEBULA",
		"subtitle": "Spectral Illusion Space",
		"bg_tex": "res://Graphics/Backgrounds/darkPurple.png",
		"theme_color": Color(0.2, 1.0, 0.5),
		"speed_mult": 0.5,
		"spawn_wait": 0.60,
		"is_25d": false,
		"slippery": false,
		"modifier_tag": "ILLUSION PROTOCOL // BEWARE THE SHADOWS",
		"desc": "Anomalous space where meteors and enemies form illusions. Spectral hazards trigger phantom states.",
		"badge": "PHANTOM"
	},
	6: {
		"id": 6,
		"key": "chaos",
		"code": "MAP 06 // SECTOR 06",
		"name": "CHAOS DIMENSION",
		"subtitle": "Inverted Reality",
		"bg_tex": "res://Graphics/Backgrounds/purple.png",
		"theme_color": Color(1.0, 0.2, 0.2),
		"speed_mult": 0.6,
		"spawn_wait": 0.55,
		"is_25d": false,
		"slippery": true,
		"modifier_tag": "INVERTED LAWS // ENEMIES ARE METEORS",
		"desc": "The laws of physics are reversed. Meteors behave like enemy fighters and enemies act like meteors.",
		"badge": "CHAOS"
	}
}

static func get_map(map_id: int) -> Dictionary:
	return MAPS.get(map_id, MAPS[1])
