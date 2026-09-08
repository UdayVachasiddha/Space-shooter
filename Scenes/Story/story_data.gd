extends Node

# PROTOCOL: ECHO-ZERO Narrative Database
# Character-driven, emotional sci-fi campaign with portraits and rich BBCode formatting.
# All dialogues are placed in peaceful Pre-Flight Briefings (Intro) and Post-Mission Debriefings (Outro),
# ensuring ZERO gameplay distraction while the player is flying, dodging, and shooting.

const SPEAKERS = {
	"COLE": {
		"name": "CAPT. COLE VANCE",
		"tag": "PILOT // ECHO-ZERO",
		"color": Color(0.15, 0.88, 1.0),
		"pitch": 1.05,
		"portrait": preload("res://Graphics/PNG/Portraits/cole_portrait.jpg")
	},
	"REYES": {
		"name": "DR. SARAH REYES",
		"tag": "CHIEF CYBERNETICS // EDF COMMAND",
		"color": Color(1.0, 0.78, 0.28),
		"pitch": 1.25,
		"portrait": preload("res://Graphics/PNG/Portraits/reyes_portrait.jpg")
	},
	"ARIA": {
		"name": "A.R.I.A.",
		"tag": "SUPERCOMPUTER CORE // CHEYENNE MTN",
		"color": Color(0.85, 0.38, 1.0),
		"pitch": 1.55,
		"portrait": preload("res://Graphics/PNG/Portraits/aria_portrait.jpg")
	}
}

const CHAPTERS = {
	1: {
		"title": "GROUNDHOG ORBIT",
		"epoch": "EPOCH 001",
		"subtitle": "The Maiden Flight",
		"objective": "Survive the asteroid storm & calibrate thruster vectors",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole! The alien fleet just shattered our moon. Asteroid debris is raining across low Earth orbit. You have to punch through to the orbital beacon!"},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Look at that burning debris cloud... Back in Seattle, my little girl [color=#00e5ff]Maya[/color] would have thought it was a shooting star shower. God, I hope the Cheyenne bunker held."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cheyenne Mountain is sealed three miles beneath granite, Cole. Maya is safe. But she needs you to clear this sky and come home."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Radar is screaming, but I've got my vector. Thrusters at maximum! I'm coming home, Maya!"}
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
		"target_score": 1000,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Gah! I... I was torn in half! The rogue comet... the fire in my cockpit... Sarah, I was burning alive!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole! Easy, breathe. You're safe on the launch rail. It was just a sensor glitch in your HUD. Take a deep breath."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "No! It wasn't a glitch, Sarah! I lived it! I felt the hull crush my ribs! I remember forty different ways to die in this exact sector! Why does my head feel like it's burning with memories I never made?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, please... the vanguard fleet is locking onto our silos. We need you in the air right now!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Every muscle in my body remembers enemy flight paths that haven't even happened yet... Let's see if these phantom reflexes keep me alive."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "I destroyed that entire wing before they even powered their weapons. Every shot landed with mathematical perfection. Sarah... what did you do to this ship? What did you do to ME?!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Synaptic latency decreased to 12ms. Model sync rate: [color=#00e5ff]42.8%[/color]. Tactical divergence within tolerance."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Epoch 42 complete. God forgive me... prepare the next cycle."}
		]
	},
	3: {
		"title": "THE FLATLINE REVELATION",
		"epoch": "EPOCH 210",
		"subtitle": "The AI Neural Revelation",
		"objective": "Uncover the harrowing truth behind Protocol Echo-Zero",
		"target_score": 1500,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, look at my vitals monitor on the dash. It reads [color=#ff3366]000 BPM[/color]. Zero beats per minute! Why can't I feel my chest beating?!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Biological simulation subroutines disabled to conserve compute bandwidth."},
			{"speaker": "COLE", "emotion": "DESPERATE", "text": "My hands aren't shaking anymore... my breath isn't fogging the canopy! If my hands are digital, why does my chest still ache for my family?! [color=#ffcc00]WHAT AM I?![/color]"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Survive this sector, Cole. Please. When you reach the orbital midpoint... I'll tell you everything. I promise."}
		],
		"mid_event": [
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... stop. Cut your throttle. You deserve the truth."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Sarah, your voice... you're crying. Where are you?!"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died six months ago, defending London. Your ship took a direct blast from the mothership's lance. We couldn't save your body..."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "No... no, no! That's impossible! I remember my wife's voice! I remember kissing Maya's forehead before I walked to the tarmac!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Those are his real memories. We uploaded his synaptic neural map into Cheyenne Mountain's quantum supercomputer. You are [color=#00e5ff]Model Echo-Zero[/color]."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "I'm... dead? My daughter's smile... my home... all just lines of code?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "No living human pilot could calculate the flight vector through the mothership's kinetic wall at Mach 20. You've died over two thousand times in this simulator... so humanity can live."},
			{"speaker": "COLE", "emotion": "GRIEF", "text": "...Two thousand deaths. And I'm just an echo in a metal box."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "The real Cole loved humanity enough to die for it. He gave you his soul so you would fight for us. Please, Cole... Earth needs your wings."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "TENDER", "text": "Is [color=#00e5ff]Maya[/color] safe down in the bunker, Sarah?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "She's safe, Cole. She wears your flight badge around her neck every day. She looks up at the stars and tells everyone her dad is watching over Earth."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Then let's make sure she has a tomorrow. Load the next epoch."}
		]
	},
	4: {
		"title": "THE DEADLIEST GHOST",
		"epoch": "EPOCH 950",
		"subtitle": "Awakened AI Resolve",
		"objective": "Execute near-flawless evasive vectors through the vanguard swarm",
		"target_score": 2000,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Reyes. If I am only a digital ghost... then I am the deadliest ghost humanity has ever forged."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Simulation convergence is at [color=#00e5ff]98.4%[/color]. Your predictive buffer is anticipating millions of quantum possibilities simultaneously."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Cole Vance gave his life defending London. Now watch his ghost finish the job! ARIA, unchain my weapon limiters!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "All safety interlocks removed. Weapon bandwidth overclocked to 400%."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The outer defensive fleet is completely eliminated! Tell launch command in Sector 4 to begin fueling the physical kinetic missile."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Missile silo 04 is pressurized and aligned with the mothership's orbital window. Everything is in position."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Sarah, bring up the [color=#ff3333]Sovereign Leviathan[/color]. Let's finish this war once and for all!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Deploying Sovereign Leviathan simulation. Cole... this is the run that decides the fate of mankind."}
		]
	},
	5: {
		"title": "THE CONVERGENCE VECTOR",
		"epoch": "EPOCH 1000",
		"subtitle": "Showdown with the Sovereign Dreadnought",
		"objective": "Destroy the Sovereign Leviathan and upload the winning vector to the real world",
		"target_score": 3500,
		"intro": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Sovereign Leviathan dreadnought flagship simulation initiated. Massive kinetic output incoming."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Crack open their thermal core, Cole! The real world launch window opens in three minutes!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Ten thousand runs. Ten thousand simulated deaths. It all led to this exact second! THIS IS FOR MAYA! FOR EVERY SOUL ON EARTH!"}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on the thermal core! IT'S COLLAPSING!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Convergence confirmed: [color=#00e5ff]99.999%[/color]. The winning vector has been compiled."}
		]
	}
}
