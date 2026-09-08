extends Node

# PROTOCOL: ECHO-ZERO Narrative Database
# Character-driven, emotional sci-fi campaign with portraits, rich BBCode formatting,
# and in-flight milestone radio chatter across Chapters 1 to 5.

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
			{"speaker": "COLE", "emotion": "PANICKED", "text": "My hands are trembling on the stick, Sarah... Tell my little girl [color=#00e5ff]Maya[/color]... tell her I'm coming home."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "I will, Cole. Just... promise me you'll watch your six. Bring that ship back in one piece."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Thrusters at maximum! Let's clear this sky!"}
		],
		"milestones": {
			25: [
				{"speaker": "COLE", "text": "Comms check. Radar is screaming, Sarah, but I've got a clean vector through the first cluster."},
				{"speaker": "REYES", "text": "Copy, Cole. Telemetry shows stable vitals. Keep your eyes on the horizon."}
			],
			50: [
				{"speaker": "COLE", "text": "Look at that burning debris cloud... Maya would have thought it was a shooting star shower. God, I hope the bunker held."},
				{"speaker": "REYES", "text": "The Cheyenne Mountain bunker is sealed three miles beneath the granite, Cole. She's safe. Just focus on your run."}
			],
			75: [
				{"speaker": "COLE", "text": "Wait... sensor anomaly at bearing three-five-zero. There's a massive thermal wake forming outside the lunar ring!"},
				{"speaker": "REYES", "text": "Anomalous mass detected! Cole, hold your vector! Don't let your thrusters drift!"}
			]
		},
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Keep it steady... just breathe, Cole, just breathe!"},
			{"trigger": "hit", "speaker": "COLE", "text": "Hull breach in sector three! Sparks in the cockpit!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "Weapons online! Chewing through these rocks!"},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Too close! That almost took my port wing off!"}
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
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Gah! I... I was torn in half! The comet... the fire in my cockpit... Sarah, I was burning alive!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole! Easy, breathe. You're safe on the launch rail. It was just a sensor glitch in your HUD. Take a deep breath."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "No! It wasn't a glitch, Sarah! I lived it! I felt the hull crush my ribs! Why does my head feel like it's burning with memories I never made?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, please... the vanguard fleet is locking onto our silos. We need you in the air right now!"}
		],
		"milestones": {
			25: [
				{"speaker": "COLE", "text": "I just banked left before the radar pinged that enemy scout... My hands moved on their own. How did I know he was going to turn?!"},
				{"speaker": "REYES", "text": "Combat reflexes, Cole. You're the best pilot Earth has."}
			],
			50: [
				{"speaker": "COLE", "text": "No, this isn't reflexes! I remember the exact smell of scorched metal. I remember forty different ways to die in this exact sector!"},
				{"speaker": "REYES", "text": "Cole... just trust the controls. Please don't overthink it."}
			],
			75: [
				{"speaker": "ARIA", "text": "Notice: Synaptic latency decreased to 12ms. Model sync rate: 42.8%."},
				{"speaker": "COLE", "text": "Synaptic latency?! Model sync?! A.R.I.A., who the hell are you talking to?!"}
			]
		},
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "I know where that enemy is going to turn... how do I know that?!"},
			{"trigger": "hit", "speaker": "COLE", "text": "The stars just flickered into green static!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "These weapon caches... they feel like my own thoughts."},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Dodge right! I already remembered dodging that!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "I destroyed that entire wing before they even powered their weapons. Sarah... what did you do to this ship? What did you do to ME?!"},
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
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, look at my vitals monitor on the dash. It reads [color=#ff3366]000 BPM[/color]. Zero beats per minute!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Biological simulation subroutines disabled to conserve compute bandwidth."},
			{"speaker": "COLE", "emotion": "DESPERATE", "text": "Why can't I feel my chest beating, Sarah?! My hands aren't shaking anymore... my breath isn't fogging the canopy! [color=#ffcc00]WHAT AM I?![/color]"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Survive this wave, Cole. Please. When you reach the orbital midpoint... I'll tell you everything. I promise."}
		],
		"milestones": {
			25: [
				{"speaker": "COLE", "text": "Every nerve in my body feels like electric wire. Sarah, don't lie to me. Am I still human?"},
				{"speaker": "REYES", "text": "Just stay focused for two more minutes, Cole... I'm opening the secure line."}
			],
			75: [
				{"speaker": "COLE", "text": "If my hands are digital, why does my chest still ache? ...Keep the enemies coming, Reyes. I'm finishing this flight for Maya."},
				{"speaker": "REYES", "text": "Echo-Zero... weapons overclocked. We're right behind you."}
			]
		},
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
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Two thousand deaths... and I'm still flying."},
			{"trigger": "hit", "speaker": "COLE", "text": "No pain. Just corrupted code buffers."},
			{"trigger": "powerup", "speaker": "COLE", "text": "Memory subroutines merging with primary core."},
			{"trigger": "near_miss", "speaker": "COLE", "text": "I don't need a heartbeat to save my home."}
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
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Simulation convergence is at [color=#00e5ff]98.4%[/color]. Your prediction algorithms are running circles around the alien fleet."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Cole Vance gave his life for Earth. Now watch his ghost finish the job! ARIA, unchain my weapon limiters!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "All safety interlocks removed. Weapon bandwidth overclocked to 400%."}
		],
		"milestones": {
			25: [
				{"speaker": "COLE", "text": "I can see their laser firing trajectories three seconds before they discharge. Their formations are moving in slow motion!"},
				{"speaker": "REYES", "text": "Your predictive buffer is anticipating millions of quantum possibilities simultaneously!"}
			],
			50: [
				{"speaker": "COLE", "text": "Tell Earth's launch crews in Sector 4 to begin fueling the physical kinetic missile. We're almost ready."},
				{"speaker": "REYES", "text": "Missile silo 04 is pressurized and aligned with the mothership's orbital window. Everything is in position."}
			],
			75: [
				{"speaker": "ARIA", "text": "Convergence rate: 99.2%. Path deviation: 0.001%. Tactical parity achieved."},
				{"speaker": "COLE", "text": "Almost there... one final door to kick down!"}
			]
		},
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Zero wasted motion. Every bullet has a name."},
			{"trigger": "hit", "speaker": "COLE", "text": "Rerouting power to forward cannons!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "Maximum firepower engaged!"},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Calculated to within four millimeters. Perfect."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The outer defensive fleet is completely eliminated! Sarah, bring up the [color=#ff3333]Sovereign Leviathan[/color]. Let's finish this war once and for all!"},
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
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Ten thousand runs. Ten thousand simulated deaths. It all led to this exact second!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Crack open their thermal core, Cole! Earth is counting on you!"}
		],
		"boss_spawn": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "I see your attack patterns, Leviathan! Your math is dead!"}
		],
		"boss_phases": {
			2: [
				{"speaker": "COLE", "text": "Outer kinetic shielding shattered! She's deploying escort fighters!"},
				{"speaker": "REYES", "text": "Watch your flanks, Cole! Don't let the escort swarm pinch you!"}
			],
			3: [
				{"speaker": "REYES", "text": "THE THERMAL EXHAUST CORE IS EXPOSED! Pour every ounce of plasma into the core!"},
				{"speaker": "COLE", "text": "THIS IS FOR MAYA! FOR EVERY SOUL ON EARTH!"}
			]
		},
		"in_game": [
			{"trigger": "start", "speaker": "COLE", "text": "Lock onto their heavy turrets!"},
			{"trigger": "hit", "speaker": "COLE", "text": "I will not fail them now!"},
			{"trigger": "powerup", "speaker": "COLE", "text": "Pumping all power into the main guns!"},
			{"trigger": "near_miss", "speaker": "COLE", "text": "Too slow, Leviathan!"}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on the thermal core! IT'S COLLAPSING!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Convergence confirmed: [color=#00e5ff]99.999%[/color]. The winning vector has been compiled."}
		]
	}
}
