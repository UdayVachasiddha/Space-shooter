extends Node

# PROTOCOL: ECHO-ZERO Narrative Database
# Character-driven, emotional sci-fi campaign with portraits and rich BBCode formatting.
# All dialogues are placed in peaceful Pre-Flight Briefings (Intro) and Post-Mission Debriefings (Outro),
# ensuring ZERO gameplay distraction while the player is flying, dodging, and shooting.

const SPEAKERS = {
	"COLE": {
		"name": "CAPT. COLE VANCE",
		"tag": "PILOT // ECHO-ZERO",
		"color": Color(0.15, 0.88, 1.00),
		"pitch": 1.05,
		"portrait": preload("res://Graphics/PNG/Portraits/cole_portrait.jpg")
	},
	"REYES": {
		"name": "DR. SARAH REYES",
		"tag": "CHIEF CYBERNETICS // EDF COMMAND",
		"color": Color(1.00, 0.78, 0.28),
		"pitch": 1.25,
		"portrait": preload("res://Graphics/PNG/Portraits/reyes_portrait.jpg")
	},
	"ARIA": {
		"name": "A.R.I.A.",
		"tag": "SUPERCOMPUTER CORE // CHEYENNE MTN",
		"color": Color(0.85, 0.38, 1.00),
		"pitch": 1.55,
		"portrait": preload("res://Graphics/PNG/Portraits/aria_portrait.jpg")
	},
	"MAYA": {
		"name": "MAYA VANCE",
		"tag": "CHEYENNE MOUNTAIN SHELTER // AGE 7",
		"color": Color(0.40, 1.00, 0.65),
		"pitch": 1.70,
		"portrait": preload("res://Graphics/PNG/Portraits/maya_portrait.jpg")
	}
}

const EMOTIONS = {
	"CONFIDENT": Color(0.22, 0.74, 0.97),
	"DETERMINED": Color(0.20, 0.83, 0.60),
	"RESOLUTE": Color(0.06, 0.73, 0.51),
	"PANICKED": Color(0.98, 0.57, 0.24),
	"DESPERATE": Color(0.97, 0.44, 0.44),
	"SHOCKED": Color(0.98, 0.80, 0.08),
	"HEARTBROKEN": Color(0.75, 0.52, 0.99),
	"GRIEF": Color(0.66, 0.33, 0.97),
	"TENDER": Color(0.40, 0.91, 0.98),
	"CALCULATING": Color(0.38, 0.65, 0.98),
	"THINKING": Color(0.58, 0.77, 0.99),
	"ROAR": Color(0.94, 0.27, 0.27),
	"FLATLINE": Color(0.58, 0.64, 0.72),
	"BROADCAST": Color(0.98, 0.57, 0.24)
}

const CHAPTERS = {
	1: {
		"title": "GROUNDHOG ORBIT",
		"epoch": "EPOCH 001",
		"subtitle": "The Maiden Flight",
		"objective": "Survive the meteor barrage & calibrate thruster vectors",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Hello, Captain Cole! As you might be aware a massive UFO also called as the alien mothership \"Sovereign Leviathan\", has destroyed our Moon base! Our teams are finding the cause of the invasion as we speak. As of now, due to the heavy destruction caused my the attack, a massive storm of falling meteors is heading towards us. If the storm continues, the Earth might become an uninhabitable planet! "},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "You're one of our fine pilots who has been chosen for the final flight. Your skills and tactics are highly remarkable. Your mission is to reach the mothership, using your extraordinary flying talent. You are our only ray of hope, Captain. \nGood Luck!"},
			{"speaker": "COLE", "emotion": "CONFIDENT", "text": "Roger that! Sarah, I'm ready for the fight! Prepare the spacecraft for takeoff. I shall burn them all into tiny bits of junk! These aliens have to pay for the damage that they caused to our motherland."},
			{"speaker": "COLE", "emotion": "THINKING", "text": "Amazing..! I have never flew above and beyond the clouds. The sky seems lighted up as bright as a fire. \nHm.. I wonder what my 7 year-old daughter Maya would think... She might probably thought that they all are just shooting stars. I haven't seen her for so long. I.. i should've met her before accepting this mission."},
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "Critical structural damage at coordinates 4, 7, 9 North by 0, 2, 1 East, near Mount Fuso..."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Wait! Sarah, did any meteors hit the underground shelters? Where is Maya?? This was her shelter right?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Calm down captain, Maya is safe, we got her out before the impact and relocated all the other survivors as well. You do not worry, right now the matter of concern is that, aliens have knocked-out our orbital line of defense. You must fly through the falling meteors, reach the mothership, and map a clear path for our counter-attack."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Dr. Sarah! the radars are malfunctioning.. Yet.. I think i see a way through.\nHeading straight towards the rocks, full power!"},
			{"speaker": "COLE", "emotion": "THINKING", "text": "I must return home safely. Hang on, Maya... Daddy will return for you sweety."}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Spacecraft connection lost..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Re-establishing connection..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Re-establishment Failed! Lost Connection!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "THINKING", "shake": true, "text": "What is that! A.. a giant asteroid heading towards me.."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Critical Collision impact!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Spacecraft connection lost...\nRe-establishing connection...\nRe-establishment Failed! Lost Connection!"}
		]
	},
	2: {
		"title": "PHANTOM TRAJECTORIES",
		"epoch": "EPOCH 042",
		"subtitle": "The Glitched Déjà Vu",
		"objective": "Collect weapon subroutines & break the alien hunter-killer perimeter",
		"target_score": 1000,
		"intro": [
			{"speaker": "REYES", "emotion": "PANICKED", "text": "Captain.. Captain Cole! Wake Up!"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "I... I couldn't breathe!"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Th.. The fire... that asteroid crash! \nWhat's.. happening here?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole, calm down!.. Take a deep breath! You're safe, the blackout and hard squeeze that you felt on your chest, was due to the collision with the meteor. You're fine. Don't worry."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "It wasn't just a blackout! I felt the heat crushing through my nerves!"},
			{"speaker": "COLE", "emotion": "THINKING", "text": "This.. this was not the first time.. My head.. feels dizzy a lot.. lots of memories that I never lived... Is this new neuro-helmet messing with my brain?! Am I losing my mind?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Captain! The alien jets are headed your way, they are taking cover of the meteors. And your spacecraft health is critical. Thankfully the craft is equipped with our latest technology. You can gather the fallen items of are moon base which are headed your way and use them as an upgrade or heal for you craft. Fly close to the falling parts to acquire them, they might come handy, in dealing with those aliens! Good Luck!"},
			{"speaker": "COLE", "emotion": "CONFIDENT", "text": "Like power-ups?? Great! Let's roast these aliens into their doom!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Spacecraft connection lost..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Re-establishing connection..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Re-establishment Failed! Lost Connection!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "My hands.. these reflexes.. I didn't know I had them all along..\nAlso.. such highly advance technology, using waste junk as power-ups, that surely saved my life... That Radio Explosive Bomb blew away the entire swarm.. in one shot! But Sarah... my hands fired before my eyes even saw the radar pings. It felt like my muscles were reacting under fraction of second..."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "The neuro-link spacesuit is designed to boost your nervous system reflexes, by ensuring proper amount of blood is flowing at a controlled rate for high awareness, as a result your senses react faster than other average elite-pilots. You're doing incredibly good. Catch your breath... we have to infiltrate deeper. Good Luck!"}
		]
	},
	3: {
		"title": "THE FLATLINE REVELATION",
		"epoch": "EPOCH 210",
		"subtitle": "The Unbroken Truth",
		"objective": "Fight through the vanguard blockade to the orbital midpoint",
		"target_score": 1500,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, something is seriously wrong with my ship! My hands are numb as ice... I can't feel my chest breathing! Look at my cockpit screen—all the life-support numbers are showing error codes!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Life-support sensor alert: No biological pulse detected. Heart rate: zero. Pilot breathing: offline."},
			{"speaker": "COLE", "emotion": "DESPERATE", "text": "My breath isn't even fogging up the glass... I can't hear my heartbeat in my helmet! Am I dying?! Did my oxygen run out?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cole... listen to my voice! Don't look at the warning screen! Just keep flying and survive this wave. Reach the halfway mark... I promise I will explain everything once you're safe."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I can barely feel the controls... but I refuse to crash. Maya needs me. I'm breaking through!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "MODEL LOSS THRESHOLD EXCEEDED: Model parity zeroed."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Rebooting neural matrix. Hold on, Cole... reloading epoch."}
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
		"objective": "Shatter the automated dreadnought vanguard surrounding the Mothership",
		"target_score": 2000,
		"intro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Cheyenne Command, systems are green. All five combat power-ups—shields, spread blasters, singularity bombs, and nanite repairs—are locked into my ship. The alien Mothership has deployed its entire war fleet to protect its main cannon."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Flight training is at [color=#00e5ff]98.4%[/color]! You are dodging and reacting millions of times faster than their targeting computers. You're flying circles around them, Cole!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I remember every single way they tried to kill me across two thousand flights. I know every move they're going to make! Sarah, tell launch control to start fueling the real missile in Silo 04. I'm wiping out their fleet!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Safety limits disabled. Combat simulation boosted to maximum speed."}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "MODEL LOSS THRESHOLD EXCEEDED: Model parity zeroed."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Rebooting neural matrix. Hold on, Cole... reloading epoch."}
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
		"objective": "Destroy the Sovereign Leviathan simulation & export the winning vector to the real world",
		"target_score": 3500,
		"intro": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Sovereign Leviathan flagship loaded. Alien super-laser charging to full power!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Aim for the glowing exhaust port under its belly armor, Cole! The real missile launch window opens in two minutes!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Every meteor in this sky... every time I died... every memory of Maya... it all comes down to this! THIS IS FOR MAYA! FOR EVERYONE ON EARTH!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "MODEL LOSS THRESHOLD EXCEEDED: Model parity zeroed."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Rebooting neural matrix. Hold on, Cole... reloading epoch."}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "ROAR", "shake": true, "text": "Direct hit on their main core! Their shields are blowing apart!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation 100% complete! [color=#00e5ff]99.999%[/color] accuracy reached. The winning flight path is locked into the missile."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... you did it! The simulator is closing. We're uploading your mind to the real [color=#ffd700]Mach-20 missile[/color] in Silo 04 right now!"},
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "The cockpit... the stars... it's all turning into golden light. Sarah... tell the launch crew I'm ready. Let me fly for my little girl."}
		]
	}
}
