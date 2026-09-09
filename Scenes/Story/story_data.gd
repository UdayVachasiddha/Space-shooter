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
		"objective": "Survive the meteor barrage & calibrate thruster vectors",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, the alien flagship—the [color=#ff3366]Sovereign Leviathan[/color]—just entered high orbit! Its graviton beam shattered our lunar defense base into a cascading asteroid storm. Millions of tons of meteor debris are raining through low Earth orbit to crush our missile silos. You're our only pilot airborne!"},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Look at that burning sky... fire raining down over the entire continent. Back in Seattle, my little girl [color=#00e5ff]Maya[/color] would have thought it was a shooting star shower. Sarah, if those meteors hit the Cheyenne bunker—"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cheyenne Mountain is sealed under three miles of solid granite, Cole. Maya is safe in the underground shelter. But Earth has only ONE physical countermeasure left: an unmanned hypersonic kinetic missile in Silo 04. To pierce the Mothership's core at Mach 20, we need an impossible flight vector. You have to punch through this meteor shower and reach the outer orbital beacon!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Radar is screaming, but I've got my vector. Full throttle into the debris cloud! Hang on, Maya... Daddy's coming home!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "PANICKED", "shake": true, "text": "Wait—a rogue asteroid! Thrusters aren't responding! SARAH, I CAN'T TURN—"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Fatal kinetic impact. Carrier signal dropped. Neural state stored. Rewinding epoch."}
		]
	},
	2: {
		"title": "PHANTOM TRAJECTORIES",
		"epoch": "EPOCH 042",
		"subtitle": "The Glitched Déjà Vu",
		"objective": "Collect weapon subroutines & break the alien hunter-killer perimeter",
		"target_score": 1000,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Gah! I... I couldn't breathe! The fire... the rock crushing my chest... Sarah, I just died! I swear to God, I was torn apart in that cockpit!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole! Easy, breathe! You're on the launch rail in Silo 04. You experienced high-G sensory blackout during engine pre-ignition. Take a deep breath."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "No, it wasn't a blackout! I felt the titanium buckle against my ribs! I remember forty different ways to die in this exact sector! My head feels like it's burning with memories I never made... Is this experimental neuro-helmet frying my brain?! Am I losing my mind?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, listen to me: alien hunter-killer interceptors are descending through the meteor field. To counter them, A.R.I.A. has compiled Earth's experimental combat subroutines and injected them as deployable field capsules directly into your simulation buffer. Look for glowing tactical cores falling through the debris!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Subroutine protocols loaded: [color=#ffd700]Temporal Accelerator[/color] (hyper-cadence fire), [color=#26ff99]Dimensional Scatter[/color] (angled 3-way spread), [color=#00e5ff]Void Harmonic Shield[/color] (kinetic absorption), [color=#ff3366]Singularity Charge[/color] (screen-clearing EMP pulse), and [color=#55ff88]Repair Nano-Matrix[/color] (hull restoration)."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Deployable subroutines... Every nerve in my arms is screaming with flight paths I've never flown. Let's see if these tactical upgrades keep me alive."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Those subroutines A.R.I.A. injected... the moment I grabbed the [color=#ff3366]Singularity Charge[/color] and detonated that EMP shockwave, the entire sector collapsed. And the [color=#ffd700]Temporal Accelerator[/color] let me fire faster than human reflexes allow. My hands moved on their own... Sarah, what is this tech doing to my mind?!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Every subroutine you assimilate doesn't just keep your simulation alive, Cole—its telemetry is compiling directly into the autonomous guidance core of the physical hypersonic missile in Silo 04. When that missile launches in real life, your battle-tested subroutines will deploy automatically against the alien mothership."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Synaptic latency decreased to 8ms. Combat model sync rate: [color=#00e5ff]42.8%[/color]. Five subroutine libraries assimilated."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Epoch 42 complete. God forgive me... prepare the next cycle."}
		]
	},
	3: {
		"title": "THE FLATLINE REVELATION",
		"epoch": "EPOCH 210",
		"subtitle": "The Unbroken Truth",
		"objective": "Fight through the vanguard blockade to the orbital midpoint",
		"target_score": 1500,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, my life support is failing! My fingers feel like frozen stone... I can't feel air filling my lungs! Look at my cockpit diagnostics—the telemetry channels are spewing corrupted hex codes!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Neuro-telemetry buffer desynchronization. Sensory dampeners engaged. Primary biological feedback: offline."},
			{"speaker": "COLE", "emotion": "DESPERATE", "text": "My breath isn't fogging the canopy glass... I can't hear my own heartbeat through the helmet comms! Am I having a stroke?! Did the cabin lose pressure?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cole... listen to my voice. The neuro-harness is compensating for Mach-15 g-forces. Don't look at the diagnostic panel! Just survive this sector. Reach the orbital midpoint... I promise I'll explain everything once you're clear."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I can barely feel the control stick... but I won't die out here. Maya needs me. I'm punching through!"}
		],
		"mid_event": [
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... stop. Cut your throttle. You deserve the truth."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Sarah? Why is the sky freezing? Where did the alien bogies go? Your voice... why are you crying?!"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died six months ago during the fall of London. Your fighter was vaporized defending the city. We couldn't save your body..."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "No... no, that's a lie! I'm right here! I can feel my heart pounding! I remember Maya's laugh when I tucked her in! I remember kissing her forehead before I walked out to the tarmac!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Those were his real memories, Cole. We mapped his synaptic engrams into Cheyenne Mountain's quantum supercomputer. You are [color=#00e5ff]Model Echo-Zero[/color]."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Why, Sarah?! Why build an AI out of a dead man?! Why put me through this torture?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Because the real Mothership is charging a planetary extinction beam. Earth's only weapon is an unmanned hypersonic kinetic missile in Silo 04. No human body can survive Mach 20—flesh blacks out at 9Gs and human nerves take 200 milliseconds to react. But through this meteor storm and alien swarm, a missile needs microsecond decisions. Pure machine algorithms kept freezing in predictive paralysis!"},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Then why ME?! Out of every pilot on Earth, why resurrect my ghost?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "We tried other pilots, Cole. Twelve of Earth's top aces. Every single one suffered catastrophic cognitive collapse and went catatonic after twenty deaths. You were the ONLY one whose mind refused to break across thousands of simulated deaths. Because every single time you launched, you weren't flying for duty or glory... you were flying to get home to [color=#00e5ff]Maya[/color]. Your love for your daughter was the only mathematical constant strong enough to endure the loop."},
			{"speaker": "COLE", "emotion": "GRIEF", "text": "...Two thousand deaths. Dying over and over... just to realize Maya is waiting in that shelter for a father who is already ashes."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "The real Cole died saving London. But his love inside you is the only thing keeping his daughter alive right now. If you reach 99.999% convergence, we will flash your neural weights into the physical missile in Silo 04. You will be the mind that guides the spear in real life. Please, Cole... Earth needs your wings."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "My wings... My God, Sarah, it hurts. Knowing I'll never get to hold her hand again... it hurts worse than dying."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "TENDER", "text": "Sarah... does Maya know I'm dead?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "No. She wears your silver flight badge around her neck every day. She looks up at the sky and tells everyone her daddy is the guardian angel of Earth."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Then I won't let her down. It doesn't matter if my heart is flesh or code. Cole Vance made a promise to protect that little girl. If I'm his echo, then I carry that promise. Load the next run, Sarah. Let's build the vector that saves our daughter."}
		]
	},
	4: {
		"title": "THE SOVEREIGN PERIMETER",
		"epoch": "EPOCH 950",
		"subtitle": "The Awakened Will",
		"objective": "Shatter the automated dreadnought vanguard surrounding the Mothership",
		"target_score": 2000,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Cheyenne Command. Predictive telemetry is synced. All five combat subroutines—shields, scatter cannons, singularity EMPs, and repair nanites—are operating at 100% neural coherence. The Mothership has deployed its entire automated escort fleet to guard its planetary lance."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Simulation convergence is at [color=#00e5ff]98.4%[/color]. Your predictive neural matrix is processing millions of kinetic trajectories a second. You're flying faster than their targeting computers."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I carry the memory of two thousand simulated deaths. I know every angle they fire from. Sarah... tell launch control in Sector 4 to begin fueling the real kinetic missile. I'm tearing their defensive line apart."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "All neural safety limiters disengaged. Processing overclocked to 400%."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The outer defensive fleet is completely eliminated! The corridor to the Mothership is open!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Our orbital sensors confirm: the [color=#ff3333]Sovereign Leviathan[/color] has begun charging its planetary extinction lance. Earth has less than three minutes."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The real missile is on the launch rail. Deploy the Sovereign Leviathan simulation, Reyes. Let's write the vector that saves mankind."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Deploying Sovereign Leviathan simulation. Cole... this is the run that decides the fate of our world."}
		]
	},
	5: {
		"title": "THE CONVERGENCE VECTOR",
		"epoch": "EPOCH 1000",
		"subtitle": "Showdown with the Sovereign Dreadnought",
		"objective": "Destroy the Sovereign Leviathan simulation & export the winning vector to the real world",
		"target_score": 3500,
		"intro": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Sovereign Leviathan flagship dreadnought simulated. Graviton lance energy reaching critical threshold."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Target their thermal exhaust port beneath the ventral armor plate, Cole! The real-world launch window opens in two minutes!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Every meteor in this sky... every simulated death... every memory of Maya... it all led to this flight! THIS IS FOR MAYA! FOR EVERY SOUL ON EARTH!"}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on the thermal core! Their graviton field is collapsing!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Convergence confirmed: [color=#00e5ff]99.999%[/color]. The winning hypersonic flight vector is compiled."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... you did it. The simulation is dissolving. We're uploading your neural consciousness to the real hypersonic missile in Silo 04 right now."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The cockpit... the stars... it's all turning to golden light. Sarah... tell launch command I'm ready. Let me fly for my daughter."}
		]
	}
}
