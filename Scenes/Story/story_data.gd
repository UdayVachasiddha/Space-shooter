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
		"sector": "GRID 01-A // LOW EARTH ORBIT",
		"threat": "CLASS-1 KINETIC METEOR BARRAGE",
		"intel": "Focus on thruster evasion and kinetic deflection. Hostile combat craft offline.",
		"objective": "Survive the meteor barrage & calibrate thruster vectors",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Hello, Captain Cole! As you might be aware a massive UFO also called as the alien mothership \"Sovereign Leviathan\", has destroyed our Moon base! Our teams are finding the cause of the invasion as we speak. As of now, due to the heavy destruction caused by the attack, a massive storm of falling meteors is heading towards us. If the storm continues, the Earth might become an uninhabitable planet! "},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "You're one of our fine pilots who has been chosen for the final flight. Your skills and tactics are highly remarkable. Your mission is to reach the mothership, using your extraordinary flying talent. You are our only ray of hope, Captain. Good Luck!"},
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
			{"speaker": "COLE", "emotion": "THINKING", "shake": true, "text": "What is that? Is that a giant asteroid!.. heading towards me!.."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Critical Collision impact! "},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Spacecraft connection lost..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Re-establishing connection..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Re-establishment Failed! Lost Connection!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Initiating... Protocol RRR"}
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
			{"speaker": "REYES", "emotion": "PANICKED", "text": "Captain.. Captain Cole! Wake Up!"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "I... I couldn't breathe!"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Th.. The fire... that asteroid crash! \nWhat's.. happening here?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole, calm down!.. Take a deep breath! You're safe, the blackout and hard squeeze that you felt on your chest, was due to the collision with the meteor. You're fine. Don't worry."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "It wasn't just a blackout! I felt the heat crushing through my nerves!"},
			{"speaker": "COLE", "emotion": "THINKING", "text": "This.. this was not the first time.. My head.. feels dizzy a lot.. lots of memories that I never lived... Is this new neuro-helmet messing with my brain?.. Am I losing my mind?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Captain! The alien jets are headed your way, they are taking cover of the meteors. And your spacecraft health is critical. Thankfully the craft is equipped with our latest technology. You can gather the fallen items of our moon base which are headed your way and use them as an upgrade or heal for you craft. Fly close to the falling parts to acquire them, they might come handy, in dealing with those aliens! Good Luck!"},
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
		"sector": "GRID 05-M // ORBITAL MIDPOINT",
		"threat": "CLASS-3 HEAVY ESCORT SWARM",
		"intel": "Recommended Arsenal: Void Harmonic Shield and Singularity Bomb for cluster clearing.",
		"objective": "Fight through the vanguard blockade to the orbital midpoint",
		"target_score": 1500,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Dr. Sarah, something is seriously wrong! I don't feel my hands, its.. its like they are numb. I can't feel my breathing as well! What's happening?.. My breath is not even fogging up the glass. I can't hear my heartbeat! Am I DEAD?"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cole! Do not stress out, just keep moving and survive the wave, you must reach the halfway mark. I will explain everything once you safely reach the halfway mark."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I.. i can barely feel the controls, but i will not crash, Maya needs me... Heading towards the halfway mark! Full throttle ahead!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "INFO: Loss threshold exceeded. Recalibrating process begins..."}
		],
		"mid_event": [
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "I can't... You, must know the truth."},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "The truth? Sarah.. are you crying?"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "What.. The whole space and time just froze... How?"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Captain Cole Vance died last month during actual the battle. A giant asteroid hit the craft and it got blown up. We were aware of this and we had made the neuro-helmet and neuro-link suit for this exact moment, but.. suit's ejection system failed due to the radiation of the Radio Explosive Bombs."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "DIED! No.. no, that's impossible! I'm right here! I remember tucking Maya into bed at home and then.. then the hugs she gave me every time, I walked out of my craft. How.. can I be dead? I have all my memories. What are you saying, Sarah?"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Haaah..... The memories that you have is a result of... Protocol RRR."},
			{"speaker": "REYES", "emotion": "GRIEF", "shake": true, "text": "Protocol RRR, Retrieve-Recover-Recalibrate. The neuro-helmet operates separately from the suit, hence we were successful in retrieving back you brain along with our memories, recover it back to our earth's research lab, and recalibrate it via an advance neural model training process."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "These were the real memories of Cole. After he died we copied his memories, reflexes, and thinking into you, our super-computer."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Why.. Why turn dead, into an artificial calculating tool? Why make the brain cells suffer, more after its host has completed its process."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Because.. the aliens want to extract the core energy of earth, for which they are about to fire a deadly laser that would destroy the earth surface completely and expose its core, which will make it easier for energy extraction. The only way to deal with it, is to send an unmanned Silo-o4 spacecraft. One of our advance flying craft, at present operated by you. It can fly at Mac 20 speeds, which is twenty times the speed of sound."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "A normal human pilot would pass out instantly from the gravitational pull generate during initial engine ignition, without the neuro-link suit, helmet and our special spacecraft. "},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Then why ME?! Out of all other elite pilots, why bring me back?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "We tried twelve other of our top fighter pilots, but.. Cole was the only pilot skilled to operate Silo-o4. Training another pilot with that level of skills is a huge.. and time taking task.. The other twelve of them went wrong, failed and shut down after dying few times in the simulation. You were the ONLY pilot whose mind refused to break even after many series of deaths!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cause... you were not flying for medals or glory... but for your little girl Maya. Your love for your daughter was the only thing in the universe strong enough for you to never give up and keep going, even after multiple failure."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "...So much for dying over and over again... just to realize Maya is sitting in the bunker waiting for her dad... who will never return."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole gave his life to save are generation, his love for Maya is the only thing keeping keep you alive. Once your simulated flight is perfect, we will combine you with the flight system of Silo-o4."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "But... i.. i don'i get it. Why did you reveal me the truth? You could have not tell me."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "The reason i told you the truth.. cause.. now i know how much, Captain Cole must have struggle to keep going even after having grief, in is heart that he may not see his daughter if he failed. And seeing it for many time i could not control my self, to say the truth."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "So i am just a bot been trained to save humanity... it hurts, knowing I'll never get to hug Maya again... this is worse than dying."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "I will continue with my mission as Captain Cole... as i can't let Maya get hurt."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Btw Sarah... Does Maya know, I am dead?"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "No... She wears your silver flight badge around her neck every day. She looks up at the sky and tells everyone, that her dad is the guarding Earth from above. She calls you as, the guardian angel of Earth."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Guardian angel of Earth... Can't let her down, it doesn't matter if i have a heart of flesh or calculated matrix, as Cole Vance i made a promise to protect her. Start the next run, Sarah. Let me finish the path calculation for the final flight."}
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
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Flight training is at 98.4%! You are dodging and reacting millions of times faster than their targeting computers. Great work, Cole!"},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "I remember every single way they tried to kill me across all my runs. I know every move they're going to make! Sarah, inform command control to start with the loading of the real missile in Silo-o4. I will wipe out their fleets.. even before they can blink!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Safety limits has been disabled! Combat simulation at full speed!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "INFO: Loss threshold exceeded. Recalibrating process begins..."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Their entire fleet line-ups has been wiped out! The path to the Mothership is wide open!"},
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "Warning: The Sovereign Leviathan is charging its main super-laser! Earth has less than three minutes before it fires!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Request to Load the Sovereign Leviathan boss fight. Cole... this is it.. the last run that decides the fate of our world. I believe in you!"},
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "Loading the Sovereign Leviathan boss fight..."}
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
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "WARNING: Sovereign Leviathan flagship loaded. Super-laser charging..."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Aim for the glowing exhaust port under the mothership, Cole! The missile launch window opens in two minutes!"},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "For every meteor in this sky... every time I died... for every memory with Maya... it all comes down to this! THIS IS FOR MAYA! FOR EVERYONE ON EARTH!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "INFO: Loss threshold exceeded. Recalibrating process begins..."}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "CALCULATING", "shake": true, "text": "Direct hit on their main core! Their shields are blowing apart!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation Completed: 100%"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "99.95% accuracy reached, flight path is ready to load."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Fantastic work! Cole... you did it! The simulator is closing.. We're uploading the flight path to the real Mach-20 missile in Silo-o4.."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "I am grateful that my mind still serves to save mankind... Sarah.. take very good care of Maya. I LOVED HER!....."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "COLE!..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "The simulation was successful... Loading path logic..."}
		]
	}
}
