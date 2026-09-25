class_name SectorData
extends RefCounted

const SECTOR_IDS: Array[String] = ["debris", "cygnus", "corona", "void", "ghost", "chaos", "illusion_depth", "illusion_horizon", "mode7_hyperway"]


const SECTORS: Dictionary = {
	"debris": {
		"id": "debris",
		"name": "ORBITAL DEBRIS FIELD",
		"code": "SECTOR 01",
		"bg_tex": "res://Graphics/Backgrounds/darkPurple.png",
		"nebula_color": Color(0.25, 0.1, 0.4, 0.2),
		"theme_color": Color(0.65, 0.4, 1.0),
		"star_color": Color(0.75, 0.85, 1.0, 0.8),
		"wind_color": Color(0.6, 0.8, 1.0, 0.25),
		"risk_level": "LOW RISK",
		"reward_level": "BASELINE (1.0x)",
		"credit_mult": 1.0,
		"key_chance_mult": 1.0,
		"meteor_speed_mult": 1.0,
		"meteor_spawn_mult": 1.0,
		"combo_cap": 5,
		"modifier_desc": "SAFE RECOVERY ZONE // STANDARD KINETIC DRIFT",
		"beacon_tag": "[ 01 // GRAVITATIONAL VORTEX ➔ ORBITAL DEBRIS ]"
	},
	"cygnus": {
		"id": "cygnus",
		"name": "CYGNUS RADIANT NEBULA",
		"code": "SECTOR 02",
		"bg_tex": "res://Graphics/Backgrounds/blue.png",
		"nebula_color": Color(0.05, 0.5, 0.75, 0.35),
		"theme_color": Color(0.2, 0.9, 1.0),
		"star_color": Color(0.4, 0.95, 1.0, 0.9),
		"wind_color": Color(0.2, 0.9, 1.0, 0.4),
		"risk_level": "MODERATE RISK",
		"reward_level": "+25% CREDITS // +15% POWERUPS",
		"credit_mult": 1.25,
		"key_chance_mult": 1.0,
		"meteor_speed_mult": 1.15,
		"meteor_spawn_mult": 1.0,
		"combo_cap": 6,
		"modifier_desc": "IONIZED DRAFT: +25% SALVAGE // ACCELERATED METEORS",
		"beacon_tag": "[ 02 // NEBULAR SPIRAL ➔ CYGNUS RADIANT NEBULA ]"
	},
	"corona": {
		"id": "corona",
		"name": "SOLAR CORONA HAZARD",
		"code": "SECTOR 03",
		"bg_tex": "res://Graphics/Backgrounds/purple.png",
		"nebula_color": Color(1.0, 0.42, 0.05, 0.4),
		"theme_color": Color(1.0, 0.55, 0.1),
		"star_color": Color(1.0, 0.8, 0.4, 0.9),
		"wind_color": Color(1.0, 0.5, 0.1, 0.35),
		"risk_level": "HIGH RISK",
		"reward_level": "+35% CREDITS // +20% KEYS",
		"credit_mult": 1.35,
		"key_chance_mult": 1.20,
		"meteor_speed_mult": 1.25,
		"meteor_spawn_mult": 1.15,
		"combo_cap": 7,
		"modifier_desc": "THERMAL RADIATION: SUPERHEATED METEORS // +35% CREDITS",
		"beacon_tag": "[ 03 // CORONAL FLARE GATE ➔ SOLAR CORONA ]"
	},
	"void": {
		"id": "void",
		"name": "SOVEREIGN CYBER VOID",
		"code": "SECTOR 04",
		"bg_tex": "res://Graphics/Backgrounds/black.png",
		"nebula_color": Color(0.35, 0.05, 0.55, 0.35),
		"theme_color": Color(0.9, 0.2, 1.0),
		"star_color": Color(0.85, 0.4, 1.0, 0.9),
		"wind_color": Color(0.7, 0.2, 1.0, 0.4),
		"risk_level": "EXTREME RISK",
		"reward_level": "+60% CREDITS // 10x COMBOS",
		"credit_mult": 1.60,
		"key_chance_mult": 1.40,
		"meteor_speed_mult": 1.30,
		"meteor_spawn_mult": 1.30,
		"combo_cap": 10,
		"modifier_desc": "SINGULARITY DANGER: +60% SALVAGE // MAX AGGRESSION",
		"beacon_tag": "[ 04 // SINGULARITY TESSERACT ➔ CYBER VOID ]"
	},
	"ghost": {
		"id": "ghost",
		"name": "PHANTOM NEBULA",
		"code": "SECTOR 05",
		"bg_tex": "res://Graphics/Backgrounds/phantom_bg.png",
		"bg_scene": "",  # Disabled - use static texture instead
		"nebula_color": Color(1.0, 1.0, 1.0, 0.0),
		"theme_color": Color(0.2, 1.0, 0.5),
		"star_color": Color(1.0, 1.0, 1.0, 0.0),
		"wind_color": Color(1.0, 1.0, 1.0, 0.0),
		"risk_level": "UNKNOWN RISK",
		"reward_level": "ILLUSION PROTOCOL",
		"credit_mult": 1.20,
		"key_chance_mult": 1.10,
		"meteor_speed_mult": 1.0,
		"meteor_spawn_mult": 1.0,
		"combo_cap": 5,
		"modifier_desc": "ILLUSION MATRIX // BEWARE THE SHADOWS",
		"beacon_tag": "[ 05 // SPECTRAL RIFT ➔ PHANTOM NEBULA ]"
	},
	"chaos": {
		"id": "chaos",
		"name": "CHAOS DIMENSION",
		"code": "SECTOR 06",
		"bg_tex": "res://Graphics/Backgrounds/purple.png",
		"nebula_color": Color(0.8, 0.1, 0.1, 0.4),
		"theme_color": Color(1.0, 0.2, 0.2),
		"star_color": Color(1.0, 0.4, 0.4, 0.9),
		"wind_color": Color(1.0, 0.2, 0.2, 0.4),
		"risk_level": "CHAOS RISK",
		"reward_level": "INVERTED REALITY",
		"credit_mult": 1.50,
		"key_chance_mult": 1.50,
		"meteor_speed_mult": 1.2,
		"meteor_spawn_mult": 1.5,
		"combo_cap": 8,
		"modifier_desc": "INVERTED LAWS // ENEMIES ARE METEORS",
		"beacon_tag": "[ 06 // DIMENSIONAL FRACTURE ➔ CHAOS DIMENSION ]"
	},
	"illusion_depth": {
		"id": "illusion_depth",
		"name": "ILLUSION NEXUS: Z-DEPTH",
		"code": "SECTOR 07",
		"bg_tex": "res://Graphics/Backgrounds/darkPurple.png",
		"nebula_color": Color(0.0, 0.6, 0.9, 0.35),
		"theme_color": Color(0.1, 0.85, 1.0),
		"star_color": Color(0.5, 0.95, 1.0, 0.9),
		"wind_color": Color(0.1, 0.85, 1.0, 0.4),
		"risk_level": "ILLUSION RISK",
		"reward_level": "Z-DEPTH PROTOCOL",
		"credit_mult": 1.30,
		"key_chance_mult": 1.20,
		"meteor_speed_mult": 1.0,
		"meteor_spawn_mult": 1.0,
		"combo_cap": 6,
		"modifier_desc": "DEPTH HAZARDS ACTIVE // SHIPS VANISH INTO THE VOID",
		"beacon_tag": "[ 07 // DEPTH RIFT ➔ ILLUSION NEXUS ]"
	},
	"illusion_horizon": {
		"id": "illusion_horizon",
		"name": "ILLUSION NEXUS: HORIZON",
		"code": "SECTOR 08",
		"bg_tex": "res://Graphics/Backgrounds/purple.png",
		"nebula_color": Color(0.5, 0.1, 0.7, 0.45),
		"theme_color": Color(0.85, 0.3, 1.0),
		"star_color": Color(0.85, 0.55, 1.0, 0.9),
		"wind_color": Color(0.7, 0.2, 1.0, 0.4),
		"risk_level": "HORIZON RISK",
		"reward_level": "FAKE 3D PROTOCOL",
		"credit_mult": 1.40,
		"key_chance_mult": 1.25,
		"meteor_speed_mult": 1.1,
		"meteor_spawn_mult": 1.1,
		"combo_cap": 7,
		"modifier_desc": "HORIZON WARP ACTIVE // PERSPECTIVE CANNOT BE TRUSTED",
		"beacon_tag": "[ 08 // HORIZON GATE ➔ ILLUSION NEXUS ]"
	},
	"mode7_hyperway": {
		"id": "mode7_hyperway",
		"name": "STARFOX TRENCH: MODE-7 HYPERWAY",
		"code": "SECTOR 09",
		"bg_tex": "res://Graphics/Backgrounds/black.png",
		"nebula_color": Color(0.1, 0.5, 0.9, 0.4),
		"theme_color": Color(0.15, 0.95, 1.0),
		"star_color": Color(0.4, 0.9, 1.0, 0.95),
		"wind_color": Color(0.15, 0.95, 1.0, 0.5),
		"risk_level": "EXTREME 3D RISK",
		"reward_level": "STARFOX PROTOCOL",
		"credit_mult": 1.50,
		"key_chance_mult": 1.35,
		"meteor_speed_mult": 1.15,
		"meteor_spawn_mult": 1.15,
		"combo_cap": 8,
		"modifier_desc": "MODE-7 RADIAL PROJECTION // 2.5D FLIGHT TRENCH",
		"beacon_tag": "[ 09 // HYPERWAY GATE ➔ STARFOX TRENCH ]"
	}
}

static func get_sector(sector_id: String) -> Dictionary:
	return SECTORS.get(sector_id, SECTORS["debris"])

static func get_random_other_sector(current_id: String) -> String:
	var pool: Array[String] = []
	for sid in SECTOR_IDS:
		if sid != current_id:
			pool.append(sid)
	if pool.is_empty():
		return "debris"
	return pool.pick_random()
