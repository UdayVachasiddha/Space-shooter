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
		"objective": "Survive the meteor barrage & calibrate thruster vectors",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, the alien flagship—the [color=#ff3366]Sovereign Leviathan[/color]—just entered high orbit! Its graviton beam shattered our lunar defense base into a cascading asteroid storm. Millions of tons of meteor debris are raining through low Earth orbit to crush our missile silos. You're our only pilot airborne!"},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Look at that burning sky... fire raining down over the entire continent. Back in Seattle, my little girl [color=#00e5ff]Maya[/color] would have thought it was a shooting star shower. Sarah, if those meteors hit the Cheyenne bunker—"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cheyenne Mountain is sealed under three miles of solid granite, Cole. Maya is safe in the underground shelter. But the alien fleet has deployed an automated drone vanguard to hunt down our remaining launch silos. You have to punch through this meteor shower and reach the outer orbital beacon!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Radar is screaming, but I've got my vector. Full throttle into the debris cloud! Hang on, Maya... Daddy's coming home!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "PANICKED", "shake": true, "text": "Wait—a rogue comet! Thrusters aren't responding! SARAH, I CAN'T TURN—"},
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
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, please... the alien vanguard fighters are descending through the meteor field. They're locking onto our ground silos. We need you in the air right now!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Every nerve in my arms is screaming with flight paths I've never flown... God help me, let's see if these phantom reflexes keep me alive."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "I destroyed that entire interceptor squadron before my conscious mind even saw their radar pings. My hands moved on their own... like involuntary muscle spasms. Sarah, what is this neuro-suit doing to my nerves?! Something is deeply wrong with me."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Synaptic latency decreased to 8ms. Combat model sync rate: [color=#00e5ff]42.8%[/color]. Tactical divergence within tolerance."},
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
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died six months ago during the fall of London. Your fighter took a direct hit from the Mothership's lance. We couldn't save your body..."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "No... no, that's a lie! I'm right here! I can feel my heart pounding! I remember Maya's laugh when I tucked her in! I remember kissing her forehead before I walked out to the tarmac!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Those were his real memories, Cole. We uploaded his synaptic neural map into Cheyenne Mountain's quantum supercomputer. You are [color=#00e5ff]Model Echo-Zero[/color]."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "I'm... dead? My daughter's smile... my home... all just copied data in a machine?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "The alien Mothership is charging an extinction lance. Earth's only hope is an unmanned hypersonic kinetic missile in Silo 04. But no human brain could calculate a flight path through Mach-20 speed, millions of falling meteors, and alien swarms. You've died over two thousand times in this simulator... because Cole Vance's love for his child was the only thing strong enough to never give up."},
			{"speaker": "COLE", "emotion": "GRIEF", "text": "...Two thousand deaths. And I'm just an echo in a server rack. Maya is waiting in that shelter for a father who is already ashes."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "The real Cole gave his life for humanity. And he gave you his soul so you would protect her. Maya looks up at the sky every night, Cole. She believes her dad is up there guarding Earth. Please... Earth needs your wings."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "My wings... My God, Sarah, it hurts. Knowing I'll never see her grow up... it hurts just like a bullet."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "TENDER", "text": "Sarah... does Maya still smile?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Every single day, Cole. She wears your pilot badge around her neck. She tells everyone her dad is the bravest man alive."},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Then it doesn't matter if my body is flesh or silicon. Cole Vance died to give that little girl a future. If I'm his echo, then I will finish what he started. Load the next run, Sarah. Let's make sure our daughter sees tomorrow."}
		]
	},
	4: {
		"title": "THE SOVEREIGN PERIMETER",
		"epoch": "EPOCH 950",
		"subtitle": "The Awakened Will",
		"objective": "Shatter the automated dreadnought vanguard surrounding the Mothership",
		"target_score": 2000,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Cheyenne Command. Predictive telemetry is synced. The alien Mothership has deployed its entire automated escort fleet to guard its planetary lance."},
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
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on the thermal core! IT'S COLLAPSING!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Convergence confirmed: [color=#00e5ff]99.999%[/color]. Master hypersonic flight vector compiled and exported."}
		]
	}
}
