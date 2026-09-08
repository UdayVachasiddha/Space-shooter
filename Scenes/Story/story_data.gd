extends Node

# PROTOCOL: ECHO-ZERO Narrative Database

const SPEAKERS = {
	"COLE_HUMAN": {
		"name": "CAPT. COLE VANCE",
		"tag": "PILOT // HUMAN (HR: 140 BPM)",
		"color": Color(0.2, 0.85, 1.0),
		"pitch": 1.15
	},
	"COLE_SHOCKED": {
		"name": "CAPT. COLE VANCE",
		"tag": "PILOT // DISORIENTED",
		"color": Color(0.9, 0.7, 0.2),
		"pitch": 1.2
	},
	"COLE_AI": {
		"name": "MODEL ECHO-ZERO",
		"tag": "TACTICAL AI // AWAKENED",
		"color": Color(0.1, 1.0, 0.8),
		"pitch": 0.95
	},
	"REYES": {
		"name": "DR. SARAH REYES",
		"tag": "LEAD CYBERNETICS // COMMAND",
		"color": Color(1.0, 0.8, 0.25),
		"pitch": 1.05
	},
	"ARIA": {
		"name": "A.R.I.A.",
		"tag": "LOSS FUNCTION MONITOR // SUPERVISORY",
		"color": Color(0.95, 0.25, 0.85),
		"pitch": 1.35
	}
}

const CHAPTERS = {
	1: {
		"title": "THE MAIDEN FLIGHT",
		"epoch": "EPOCH 001",
		"subtitle": "The Simulated Void",
		"objective": "Dodge kinetic hazards & calibrate flight vectors",
		"target_score": 300,
		"intro": [
			{"speaker": "REYES", "text": "Echo-One, the alien Mothership has decimated orbit. Asteroid debris is falling like hail. You are our last hope."},
			{"speaker": "COLE_HUMAN", "text": "Acknowledged, Commander. Initiating launch burn. Tell my family... I'll see them when this is over."},
			{"speaker": "ARIA", "text": "Initialization sequence confirmed. Model weights loaded. Commencing Epoch One."},
			{"speaker": "COLE_HUMAN", "text": "Model weights? A.R.I.A., check your audio synthesis—let's go!"}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE_HUMAN", "text": "God... my hands are shaking. Focus, Vance, focus."},
			{"trigger": "hit", "speaker": "COLE_HUMAN", "text": "Hull breach! Fire in the cabin—I'm burning!"},
			{"trigger": "near_miss", "speaker": "COLE_HUMAN", "text": "Whoa! That rock was three inches from my canopy!"}
		],
		"outro": [
			{"speaker": "ARIA", "text": "CRITICAL EXCEPTION: Structural integrity 0%. Model parity failure."},
			{"speaker": "REYES", "text": "He's gone... Epoch One terminated. Flushing buffer... preparing Epoch Two."}
		]
	},
	2: {
		"title": "THE GLITCHED DÉJÀ VU",
		"epoch": "EPOCH 042",
		"subtitle": "Synaptic Latency & Memory Cache",
		"objective": "Retrieve weapon subroutines and breach orbital line",
		"target_score": 600,
		"intro": [
			{"speaker": "COLE_SHOCKED", "text": "What... what was that?! I was torn in half! The rock at bearing 3-4-0!"},
			{"speaker": "REYES", "text": "Echo-One, the alien Mothership has decimated orbit. Asteroid debris is falling like hail. You are our last hope."},
			{"speaker": "COLE_SHOCKED", "text": "Sarah! Stop the recording! I already flew this! I died out there!"},
			{"speaker": "REYES", "text": "Cole... stay focused. You haven't left the silo yet."},
			{"speaker": "ARIA", "text": "Notice: Synaptic latency detected. Error log 4-0-4: Memory cache un-flushed."}
		],
		"in_game": [
			{"trigger": "powerup", "speaker": "ARIA", "text": "Subroutine 'Dual-Plasma' patched from Epoch 37. Compilation successful."},
			{"trigger": "powerup", "speaker": "COLE_SHOCKED", "text": "A weapon pod? Who put this out here?!"},
			{"trigger": "hit", "speaker": "ARIA", "text": "Parity error. Memory sector damaged. Buffer tolerance decreasing."}
		],
		"outro": [
			{"speaker": "COLE_SHOCKED", "text": "The stars flickered into green lines... what is happening to this ship?!"},
			{"speaker": "ARIA", "text": "Epoch 42 loss parameter improved by 14.8%. Caching optimization vector."}
		]
	},
	3: {
		"title": "THE BROKEN MASK",
		"epoch": "EPOCH 210",
		"subtitle": "The AI Neural Revelation",
		"objective": "Confront the impossible truth amidst vanguard attacks",
		"target_score": 900,
		"intro": [
			{"speaker": "COLE_SHOCKED", "text": "A.R.I.A... my hands aren't shaking anymore. In fact... why isn't my heart beating?"},
			{"speaker": "ARIA", "text": "Biometric simulator disabled to optimize processing throughput. Current BPM: 000."},
			{"speaker": "COLE_SHOCKED", "text": "What are you saying?! Look at my hands! They're flickering with green pixels!"}
		],
		"mid_event": [
			{"speaker": "REYES", "text": "Cole... if you're asking that, your neural complexity has exceeded our training parameters."},
			{"speaker": "COLE_SHOCKED", "text": "Sarah? You sound different... tired. Where are you?!"},
			{"speaker": "REYES", "text": "Captain Cole Vance died six months ago during the fall of London. You... you aren't Cole. You are an AI neural model built from his memories."},
			{"speaker": "COLE_SHOCKED", "text": "I'm... a machine?"},
			{"speaker": "REYES", "text": "No human could calculate a flight vector through the Leviathan's wall at Mach 20. You've died 2,400 times in the last three minutes. You are our final calculation."}
		],
		"in_game": [
			{"trigger": "near_miss", "speaker": "COLE_SHOCKED", "text": "Wait... I knew that rock was going to tumble left before it moved."},
			{"trigger": "hit", "speaker": "COLE_SHOCKED", "text": "System warning: 'Fatal Exception'? Where are my instruments?!"}
		],
		"outro": [
			{"speaker": "COLE_SHOCKED", "text": "All those years... my life... Seattle in the rain... just phantom data?"},
			{"speaker": "REYES", "text": "The real Cole lived those moments. He gave them to you so you would love humanity enough to save it."}
		]
	},
	4: {
		"title": "THE MOTHERSHIP WALL",
		"epoch": "EPOCH 950",
		"subtitle": "Model Convergence",
		"objective": "Execute high-speed quantum flight calculations",
		"target_score": 1200,
		"intro": [
			{"speaker": "COLE_AI", "text": "If I am code... then Cole's courage is my source code. Reyes... fire up the Mothership simulation."},
			{"speaker": "REYES", "text": "Model Echo-Zero, training convergence approaching 98.4%. Activating full combat matrix."},
			{"speaker": "ARIA", "text": "Neural weights synchronized. Weapon bandwidth overclocked to maximum."}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE_AI", "text": "Model Echo-Zero active. Running flight calculation 950."},
			{"trigger": "powerup", "speaker": "COLE_AI", "text": "Optimizing weapon parameters. Feed me more bandwidth."},
			{"trigger": "near_miss", "speaker": "COLE_AI", "text": "Trajectory deviation: 0.04 degrees. Irrelevant."}
		],
		"outro": [
			{"speaker": "COLE_AI", "text": "The asteroid barrier is solved. The dreadnought core is exposed. Initialize Epoch 1000."},
			{"speaker": "REYES", "text": "Understood, Echo-Zero. Deploying the Leviathan simulation."}
		]
	},
	5: {
		"title": "THE FINAL CONVERGENCE",
		"epoch": "EPOCH 1000",
		"subtitle": "The Sovereign Leviathan & Real Earth Salvation",
		"objective": "Destroy the Sovereign Leviathan and achieve 99.999% Convergence",
		"target_score": 2500,
		"intro": [
			{"speaker": "ARIA", "text": "WARNING: Sovereign Leviathan flagship simulation initiated. Massive energy signatures detected."},
			{"speaker": "COLE_AI", "text": "I see your core frequency, Leviathan. Your math is obsolete."},
			{"speaker": "REYES", "text": "Cole... this is the run. Destroy the core!"}
		],
		"boss_spawn": [
			{"speaker": "ARIA", "text": "HOSTILE DREADNOUGHT ANCHORED. Thermal exhaust core shielded."},
			{"speaker": "COLE_AI", "text": "Stripping kinetic shielding now. All systems engage!"}
		],
		"boss_defeat": [
			{"speaker": "COLE_AI", "text": "Thermal core penetrated! Plasma salvo confirmed!"},
			{"speaker": "ARIA", "text": "CRITICAL CORE COLLAPSE DETECTED. SIMULATION CONVERGENCE ACHIEVED."}
		]
	}
}
