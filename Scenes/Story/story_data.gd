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
			{"speaker": "COLE", "emotion": "PANICKED", "shake": true, "text": "What is that! A.. a giant asteroid heading towards me.."},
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
			{"speaker": "COLE", "emotion": "SERIOUS", "text": "Sarah, about that asteroid earlier... it went straight through my ship. No impact, no damage. Just static."},
			{"speaker": "REYES", "emotion": "SERIOUS", "text": "We pulled your telemetry, Captain. It was a sensor glitch. A phantom projection bouncing off the nebula's magnetic field."},
			{"speaker": "COLE", "emotion": "CONFUSED", "text": "It felt too real to be a projection. But if you say so. Nav computer is plotting the jump to the next sector."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Just keep your eyes forward, Cole. You're doing great. Initiating warp jump."}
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
			{"speaker": "COLE", "emotion": "CONFUSED", "text": "Sarah, what the hell was that?! There was another ship right next to me... and it looked exactly like mine! Is this some kind of alien cloaking tech?!"},
			{"speaker": "REYES", "emotion": "NERVOUS", "text": "Negative, Cole... it's just a sensor anomaly. A ghost echo bouncing off the nebula's magnetic field. Keep your eyes forward."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I pushed through, but my head is pounding. I keep seeing flashes of... a cockpit filling with fire. And a little girl. My daughter."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Just hold onto those memories, Cole. They're what makes you the best pilot we have. Rest for a minute... loading the next phase."}
		]
	},
	4: {
		"title": "THE SOVEREIGN PERIMETER",
		"epoch": "EPOCH 950",
		"subtitle": "The Awakened Will",
		"sector": "GRID 07-Ω // DEEP VOID PERIMETER",
		"threat": "CLASS-4 DREADNOUGHT VANGUARD",
		"intel": "Heavy forward laser arrays. Recommended Arsenal: Dimensional Scatter & Void Harmonic Shield.",
		"objective": "Shatter the dreadnought vanguard surrounding the alien Mothership",
		"target_score": 2000,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Command, all weapon subroutines are green. Shields, spread blasters, singularity bombs, and nanite repairs are locked into my ship. I have visual on the alien dreadnought vanguard guarding the perimeter."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Your flight telemetry is incredible, Cole! You're reading their attack patterns and reacting faster than any pilot in history! Keep pushing!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I can feel the ship responding before I even touch the controls... It's like my hands know every move before it happens. Sarah, tell Earth to hold the line. I'm tearing a hole right through their fleet!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Vanguard defense grid detected. Hostile interceptors inbound at maximum burn."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Their entire escort fleet is wiped out! The path to the Mothership is wide open!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Warning: the [color=#ff3333]Sovereign Leviathan[/color] has entered the sector! Its main super-laser is charging to full power! Earth has less than three minutes before it fires!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I see the beast. It's massive... but this ends today. Sarah, keep my channel open. I'm going in for the kill!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole... everything rests on you. We're tracking your signal all the way. Bring us victory."}
		]
	},
	5: {
		"title": "THE CONVERGENCE VECTOR",
		"epoch": "EPOCH 1000",
		"subtitle": "Showdown with the Sovereign Dreadnought",
		"sector": "GRID 09-CORE // MOTHERSHIP APEX",
		"threat": "CLASS-5 EXTINCTION (SOVEREIGN LEVIATHAN)",
		"intel": "Target vulnerable exhaust vents. Combine Singularity Charges with high-velocity evasive loops.",
		"objective": "Destroy the Sovereign Leviathan flagship before its planetary cannon fires",
		"target_score": 3500,
		"intro": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Sovereign Leviathan dreadnought engaged. Planetary annihilation laser charging to 100%!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Aim for the exposed exhaust port beneath its belly armor, Cole! If that super-laser fires, Earth is gone!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "I won't let them touch our world! Every mile I flew, every scar on this ship, every memory of Maya... it all comes down to this! THIS IS FOR EARTH! THIS IS FOR MAYA!"}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on their main reactor! Their shields are shattering!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Confirmed hit! Leviathan core is collapsing! Cole, you did it! The mothership is going down!"},
			{"speaker": "COLE", "emotion": "CONFUSED", "text": "Wait... what's happening to my ship?! The cockpit... the stars... they're dissolving into green light... Sarah?!"}
		]
	}
}
