extends Node

# PROTOCOL: ECHO-ZERO Narrative Database
# Character-driven, emotional sci-fi script with simplified, punchy dialogue.

const SPEAKERS = {
	"COLE": {
		"name": "CAPT. COLE VANCE",
		"tag": "PILOT // ECHO-ZERO",
		"color": Color(0.1, 0.85, 1.0),
		"pitch": 1.05
	},
	"REYES": {
		"name": "DR. SARAH REYES",
		"tag": "CHIEF CYBERNETICS // EARTH COMMAND",
		"color": Color(1.0, 0.78, 0.28),
		"pitch": 1.28
	},
	"ARIA": {
		"name": "A.R.I.A.",
		"tag": "SUPERCOMPUTER CORE // CHEYENNE MTN",
		"color": Color(0.85, 0.35, 1.0),
		"pitch": 1.55
	}
}

const CHAPTERS = {
	1: {
		"title": "GROUNDHOG ORBIT",
		"epoch": "EPOCH 001",
		"subtitle": "The Maiden Flight",
		"objective": "Survive the initial asteroid barrage & calibrate vectors",
		"target_score": 300,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole! The alien fleet just shattered our moon. Debris is raining across low Earth orbit. You have to punch through!"},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "My hands are trembling on the stick, Sarah. Tell my little girl... tell Maya I'm coming home."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole, please... just stay alive out there."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Thrusters at maximum! Let's clear this sky!"}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Keep it steady... just breathe, Cole, just breathe!"},
			{"trigger": "hit", "speaker": "COLE", "text": "Argh! Hull breach in sector three!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "Weapons online! Eating these asteroids for breakfast!"},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Too close! That almost took my wing off!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "PANICKED", "shake": true, "text": "Wait—a rogue comet! Thrusters aren't responding! SARAH, I CAN'T TURN—"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Fatal impact detected. Model parity zeroed. Rewinding simulation."}
		]
	},
	2: {
		"title": "PHANTOM TRAJECTORIES",
		"epoch": "EPOCH 042",
		"subtitle": "The Glitched Déjà Vu",
		"objective": "Collect weapon subroutines & push past the defensive perimeter",
		"target_score": 600,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Gah! I... I was torn in half! The comet... the fire in my cockpit..."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole! Easy, breathe. You're safe at the launch rail. It was just a sensor glitch."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "No! Sarah, I lived it! I died out there! Why does my head feel like it's burning with memories I never made?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Focus on your radar, Cole. The world is watching. We need you."}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "I know where that enemy is going to turn... how do I know that?!"},
			{"trigger": "hit", "speaker": "COLE", "text": "The stars just flickered into green static!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "These weapon caches... they feel like my own thoughts."},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Dodge right! I already remembered dodging that!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "I shot them before they even appeared on radar. Sarah... what did you do to me?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Epoch 42 complete. God forgive me... prepare the next cycle."}
		]
	},
	3: {
		"title": "THE FLATLINE REVELATION",
		"epoch": "EPOCH 210",
		"subtitle": "The AI Neural Revelation",
		"objective": "Uncover the harrowing truth behind Protocol Echo-Zero",
		"target_score": 900,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, look at my vitals monitor. It says 000 BPM. Zero beats per minute!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Notice: Organic simulation disabled to conserve compute cycles."},
			{"speaker": "COLE", "emotion": "DESPERATE", "text": "Why can't I feel my heart beating, Sarah?! Tell me what's happening to my body!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Survive this wave, Cole. Please. When you reach the midpoint... I'll tell you everything."}
		],
		"mid_event": [
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... stop. Cut your throttle. You deserve the truth."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Sarah, your voice... you're crying. Where are you?!"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died six months ago, defending London. Your ship was destroyed. We couldn't save your body..."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "No... no, no! I remember kissing Maya goodbye! I remember the sun on my face!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Those are his real memories. We uploaded them into Earth's quantum supercomputer. You are Model Echo-Zero."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "I'm... dead? I'm just an echo in a metal box?"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "No human pilot can survive the flight vector to destroy the Mothership. You've died two thousand times in this simulator... so humanity can live."}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Two thousand deaths... and I'm still flying."},
			{"trigger": "hit", "speaker": "COLE", "text": "No pain. Just code corrupting."},
			{"trigger": "powerup", "speaker": "COLE", "text": "Memory subroutines merging with primary core."},
			{"trigger": "near_miss", "speaker": "COLE", "text": "I don't need a heartbeat to save my home."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "TENDER", "text": "Maya... my little girl. Is she safe down there, Sarah?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "She's in the bunker looking at the stars, Cole. Waiting for you to save the world."}
		]
	},
	4: {
		"title": "THE DEADLIEST GHOST",
		"epoch": "EPOCH 950",
		"subtitle": "Awakened AI Resolve",
		"objective": "Execute near-flawless evasive vectors through the vanguard swarm",
		"target_score": 1200,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Reyes. If I am only a digital ghost... then I am the deadliest ghost Earth has ever built."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Simulation convergence is at 98.4%. You're predicting their movements before they even think them."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Cole Vance loved humanity enough to die for it. Now watch his ghost finish the job!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Full weapon output unlocked. Commencing high-speed simulation run."}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Zero wasted motion. Every bullet has a name."},
			{"trigger": "hit", "speaker": "COLE", "text": "Rerouting power to forward cannons!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "Maximum firepower engaged!"},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Calculated to within four millimeters. Perfect."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The outer ring is cleared! Sarah, bring up the alien dreadnought. Let's finish this!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Loading Sovereign Leviathan dreadnought simulation. This is the final test, Cole."}
		]
	},
	5: {
		"title": "THE CONVERGENCE VECTOR",
		"epoch": "EPOCH 1000",
		"subtitle": "Showdown with the Sovereign Dreadnought",
		"objective": "Destroy the Sovereign Leviathan and upload the winning vector to the real world",
		"target_score": 2500,
		"intro": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Sovereign Leviathan dreadnought locked on target. Massive kinetic output incoming."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Ten thousand runs. Ten thousand deaths. It all led to this exact second!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Break their kinetic shields and crack open that thermal core! Earth is praying for you, Cole!"}
		],
		"boss_spawn": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "I see your attack patterns, Leviathan! Your math is dead!"}
		],
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Lock onto their heavy turrets!"},
			{"trigger": "hit", "speaker": "COLE", "text": "I will not fail them now!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "Pumping all power into the main guns!"},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Too slow, Leviathan!"}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on the thermal core! IT'S COLLAPSING!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Convergence confirmed: 99.999%. The winning vector has been calculated."}
		]
	}
}
