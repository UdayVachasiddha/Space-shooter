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
	},
	"MAYA": {
		"name": "MAYA VANCE",
		"tag": "CHEYENNE MOUNTAIN SHELTER // AGE 7",
		"color": Color(0.4, 1.0, 0.65),
		"pitch": 1.7,
		"portrait": preload("res://Graphics/PNG/Portraits/maya_portrait.jpg")
	}
}

const CHAPTERS = {
	1: {
		"title": "GROUNDHOG ORBIT",
		"epoch": "EPOCH 001",
		"subtitle": "The Maiden Flight",
		"sector": "GRID 01-A // LOW EARTH ORBIT",
		"threat": "CLASS-1 KINETIC METEOR BARRAGE",
		"intel": "Focus on thruster evasion and kinetic deflection. Hostile combat craft offline.",
		"objective": "Survive the meteor barrage & calibrate thruster vectors",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, the alien mothership—the [color=#ff3366]Sovereign Leviathan[/color]—just blasted our Moon base! A massive storm of falling meteors and burning rock is crashing down through Earth's orbit. You are our last pilot in the sky!"},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Look at that sky... it's pure fire. Back home in Seattle, my seven-year-old girl [color=#00e5ff]Maya[/color] would think it's just shooting stars. Sarah, if these meteors hit the underground shelter—"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Maya is safe deep inside the mountain shelter, Cole. But the alien fleet has knocked out our orbital defense grid. We need you to punch through this falling meteor shower, reach the orbital beacon, and clear a path for Earth's counter-attack!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Targeting radar is going crazy, but I see the way through. Full throttle straight into the storm! Hang on, Maya... Daddy's coming home!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "PANICKED", "shake": true, "text": "Wait—a giant asteroid! Thrusters aren't responding! SARAH, I CAN'T TURN—"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Critical kinetic impact. Cockpit breached. Signal lost... Re-calibrating neural matrix."}
		]
	},
	2: {
		"title": "PHANTOM TRAJECTORIES",
		"epoch": "EPOCH 042",
		"subtitle": "The Glitched Déjà Vu",
		"sector": "GRID 03-D // STRATOSPHERIC PERIMETER",
		"threat": "CLASS-2 HUNTER-KILLER SCOUTS",
		"intel": "Recommended Arsenal: Rapid Fire and Dimensional Scatter for rapid target acquisition.",
		"objective": "Collect weapon subroutines & break the alien hunter-killer perimeter",
		"target_score": 1000,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Gah! I... I couldn't breathe! The fire... that giant asteroid smashing right into my cockpit! Sarah, I just died! I felt my ship rip apart!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole, breathe! Take a deep breath! You're in your cockpit. You experienced high-G sensory blackout during engine ignition. You're okay."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "It wasn't a blackout! I felt the metal crush my ribs! I swear I remember dying forty times in this exact sector! My head is burning with memories I never lived... Is this new neuro-helmet messing with my brain?! Am I losing my mind?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, listen to me! Alien scout fighters are dropping in behind the meteors. To help your ship survive, Command deployed [color=#00e5ff]5 experimental combat power-ups[/color] into your sector. Look for glowing tactical capsules falling through the debris!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Tactical weapon modules online: [color=#ffd700]Rapid Fire[/color] (double shooting speed), [color=#26ff99]Spread Shot[/color] (3-way laser fan), [color=#00e5ff]Energy Shield[/color] (blocks one hit), [color=#ff3366]Singularity Bomb[/color] (screen-clearing EMP blast), and [color=#55ff88]Nano Repair[/color] (patches hull armor)."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Experimental weapon pods... got it. My hands are twitching with reflexes I didn't know I had. Let's see what these upgrades can do!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Those power-up modules saved my life... That [color=#ff3366]Singularity Bomb[/color] blew away the entire swarm with one shot! But Sarah... my hands fired before my eyes even saw the radar pings. It felt like involuntary muscle spasms. What is this flight suit doing to my nerves?!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "The neuro-link helmet is designed to boost your nervous system reflexes, Cole. It reacts faster than normal human thought. You're doing incredible out there. Catch your breath... we have to push deeper into the sector."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Pilot reaction speed: 8 milliseconds. Neural model sync rate: [color=#00e5ff]42.8%[/color]. Combat modules successfully assimilated."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Round 42 complete. God forgive me... loading next run."}
		]
	},
	3: {
		"title": "THE FLATLINE REVELATION",
		"epoch": "EPOCH 210",
		"subtitle": "The Unbroken Truth",
		"sector": "GRID 05-M // ORBITAL MIDPOINT",
		"threat": "CLASS-3 HEAVY ESCORT SWARM",
		"intel": "Recommended Arsenal: Void Harmonic Shield and Singularity Bomb for cluster clearing.",
		"objective": "Fight through the vanguard blockade to the orbital midpoint",
		"target_score": 1500,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, something is seriously wrong with my ship! My hands are numb as ice... I can't feel my chest breathing! Look at my cockpit screen—all the life-support numbers are showing error codes!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Life-support sensor alert: No biological pulse detected. Heart rate: zero. Pilot breathing: offline."},
			{"speaker": "COLE", "emotion": "DESPERATE", "text": "My breath isn't even fogging up the glass... I can't hear my heartbeat in my helmet! Am I dying?! Did my oxygen run out?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cole... listen to my voice! Don't look at the warning screen! Just keep flying and survive this wave. Reach the halfway mark... I promise I will explain everything once you're safe."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I can barely feel the controls... but I refuse to crash. Maya needs me. I'm breaking through!"}
		],
		"mid_event": [
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... stop. Cut your throttle. You deserve the truth."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Sarah? Why did the whole sky just freeze? Where did the alien ships go? Wait... why are you crying?!"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died six months ago during the battle over London. Your fighter jet was blown up defending the city. We couldn't save your body..."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "No... no, that's impossible! I'm right here! I remember tucking [color=#00e5ff]Maya[/color] into bed! I remember her hugging me before I walked out to my jet! How can I be dead?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Those were his real memories, Cole. Before you died, we copied your brain's memories and reflexes into our supercomputer. You are an AI copy of Cole... [color=#00e5ff]Model Echo-Zero[/color]."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Why, Sarah?! Why turn a dead man into computer code?! Why make me suffer like this?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Because the alien Mothership is about to fire a world-destroying laser! Earth's only weapon is an unmanned missile in Silo 04 flying at twenty times the speed of sound—[color=#ffd700]Mach 20[/color]! A human pilot would pass out instantly from the crushing G-forces. But regular robot autopilots freeze up in the chaos of falling meteors. We needed a pilot's human bravery and gut instinct running at computer speed!"},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Then why ME?! Out of all the ace pilots on Earth, why bring back my ghost?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "We tried twelve other top fighter pilots, Cole. Every single one went crazy and shut down after dying twenty times in the simulator. You were the ONLY pilot whose mind refused to break—even after two thousand deaths! Because you weren't flying for medals or glory... you were fighting to get home to your little girl [color=#00e5ff]Maya[/color]. Your love for your daughter was the only thing in the universe strong enough to never give up."},
			{"speaker": "COLE", "emotion": "GRIEF", "text": "...Two thousand deaths. Dying over and over again... just to realize Maya is sitting in that bunker waiting for a dad who is already gone."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "The real Cole gave his life saving millions. But his love inside you is the only thing keeping Maya alive right now. Once your simulated flight is 100% perfected, we will upload your mind directly into the real missile in Silo 04. You will steer the weapon that saves humanity. Please, Cole... Maya needs her guardian angel."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Her guardian angel... God, Sarah, it hurts. Knowing I'll never get to hug her again... it hurts worse than dying."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "TENDER", "text": "Sarah... does Maya know I'm dead?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "No. She wears your silver flight badge around her neck every day. She looks up at the sky and tells everyone her daddy is the guardian angel of Earth."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Then I won't let her down. It doesn't matter if my heart is flesh or computer code. Cole Vance made a promise to protect his daughter. If I'm his echo, I'm keeping that promise. Start the next run, Sarah. Let's finish the flight that saves our little girl."}
		]
	},
	4: {
		"title": "THE SOVEREIGN PERIMETER",
		"epoch": "EPOCH 950",
		"subtitle": "The Awakened Will",
		"sector": "GRID 07-Ω // DEEP VOID PERIMETER",
		"threat": "CLASS-4 DREADNOUGHT VANGUARD",
		"intel": "Heavy forward laser arrays. Recommended Arsenal: Dimensional Scatter & Void Harmonic Shield.",
		"objective": "Shatter the automated dreadnought vanguard surrounding the Mothership",
		"target_score": 2000,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Cheyenne Command, systems are green. All five combat power-ups—shields, spread blasters, singularity bombs, and nanite repairs—are locked into my ship. The alien Mothership has deployed its entire war fleet to protect its main cannon."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Flight training is at [color=#00e5ff]98.4%[/color]! You are dodging and reacting millions of times faster than their targeting computers. You're flying circles around them, Cole!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I remember every single way they tried to kill me across two thousand flights. I know every move they're going to make! Sarah, tell launch control to start fueling the real missile in Silo 04. I'm wiping out their fleet!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Safety limits disabled. Combat simulation boosted to maximum speed."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Their entire escort fleet is wiped out! The path to the Mothership is wide open!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Warning: the [color=#ff3333]Sovereign Leviathan[/color] is charging its main super-laser! Earth has less than three minutes before it fires!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The real missile is waiting on the launch pad. Load the Mothership boss simulation, Reyes. Let's finish this fight once and for all."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Loading the Sovereign Leviathan boss fight. Cole... this is the run that decides the fate of our world."}
		]
	},
	5: {
		"title": "THE CONVERGENCE VECTOR",
		"epoch": "EPOCH 1000",
		"subtitle": "Showdown with the Sovereign Dreadnought",
		"sector": "GRID 09-CORE // MOTHERSHIP APEX",
		"threat": "CLASS-5 EXTINCTION (SOVEREIGN LEVIATHAN)",
		"intel": "Target vulnerable exhaust vents. Combine Singularity Charges with high-velocity evasive loops.",
		"objective": "Destroy the Sovereign Leviathan simulation & export the winning vector to the real world",
		"target_score": 3500,
		"intro": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Sovereign Leviathan flagship loaded. Alien super-laser charging to full power!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Aim for the glowing exhaust port under its belly armor, Cole! The real missile launch window opens in two minutes!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Every meteor in this sky... every time I died... every memory of Maya... it all comes down to this! THIS IS FOR MAYA! FOR EVERYONE ON EARTH!"}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on their main core! Their shields are blowing apart!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation 100% complete! [color=#00e5ff]99.999%[/color] accuracy reached. The winning flight path is locked into the missile."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... you did it! The simulator is closing. We're uploading your mind to the real [color=#ffd700]Mach-20 missile[/color] in Silo 04 right now!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The cockpit... the stars... it's all turning into golden light. Sarah... tell the launch crew I'm ready. Let me fly for my little girl."}
		]
	}
}
