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
		"objective": "Survive the meteor storm & clear a path for the counter-attack",
		"target_score": 600,
		"intro": [
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Captain Cole, can you hear me? Our Moon base is gone. An alien mothership—the 'Sovereign Leviathan'—just blasted the Moon apart! The explosion triggered a massive rain of meteors heading straight for Earth. If that storm hits the ground, it's game over for humanity."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, you are our best fighter pilot, and this is our last chance. We've given your ship all the fuel we have left. Your mission is to fly through the falling meteors, get close to that mothership, and find a clear path for our main attack. Everything depends on you."},
			{"speaker": "COLE", "emotion": "CONFIDENT", "text": "Understood, Sarah. Engines are ready and systems are locked in. If these aliens think they can destroy our Moon and take Earth without a fight, they picked the wrong planet. Launching now!"},
			{"speaker": "COLE", "emotion": "THINKING", "text": "Breaking through the clouds... God, look at the sky. Burning fire and falling rocks everywhere. Maya... I wonder if she's looking up from her bunker right now. Knowing my little girl, she probably thinks these are just shooting stars to make a wish on. I haven't seen her since the war started. I should've hugged her one last time before getting into this ship."},
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "ALERT: Meteor impact detected near Sector 4. Heavy tremors registered at Cheyenne Mountain underground shelters."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "Wait—Sarah! Cheyenne Mountain?! That's where Maya is hiding! Did the meteors hit her shelter?!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole, calm down! Maya is safe! The underground blast doors held, and she is completely unhurt, I promise you! But you have to stay focused. Our space defenses are wiped out. Meteors are tearing the sky apart. Dodge the rocks, get to that mothership, and clear a path!"},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "Understood! The radar is glitching out, but I can see an opening through the rocks. Throttle to full power. I'm going in!"},
			{"speaker": "COLE", "emotion": "THINKING", "text": "I'm coming home, Maya. No matter what burns in this sky... Daddy is coming home to you, sweetie."}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Critical hull breach! Life support failing!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole! Pull up, pull up! Cole, answer me!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Signal carrier lost. Attempting emergency reboot..."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "THINKING", "shake": true, "text": "Wait—what is that?! An asteroid in my blind spot... NO! MAYA—!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Direct collision impact!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Critical hull breach! Cockpit integrity compromised!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Life support failing... Power grid offline."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Signal carrier lost. Transponder dropped..."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "All communication lost... [STATIC]"}
		]
	},
	2: {
		"title": "PHANTOM TRAJECTORIES",
		"epoch": "EPOCH 042",
		"subtitle": "The Glitched Déjà Vu",
		"objective": "Collect supply pods & break through the alien fighter screen",
		"target_score": 1000,
		"intro": [
			{"speaker": "REYES", "emotion": "PANICKED", "text": "Cole?! Cole, wake up! Can you hear me? Say something!"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "*Gasp*... I... I couldn't breathe!"},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "The fire... that asteroid crushed right into my cockpit! I saw the metal tear open... Am I alive?!"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole! Calm down, take a deep breath! Settle down! You took a brutal hit, but your suit's emergency shields kept you alive. You blacked out from the shockwave. You're okay, Cole. You're safe."},
			{"speaker": "COLE", "emotion": "PANICKED", "text": "My chest feels completely hollow, Sarah... I swear I felt the fire burn straight through my heart. It felt like I died out there."},
			{"speaker": "COLE", "emotion": "THINKING", "text": "(Why does my body feel so numb? My head is spinning with weird memories... like I've flown this exact route before. Did that blast mess with my head? No... I just have to survive and get back to Maya.)"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, listen to me! Alien fighters are swarming your position. They're using the meteor storm to hide, and your ship is badly damaged. But floating supply pods from our Moon base are drifting nearby. Fly close to collect them—they will repair your hull and upgrade your weapons with spread shots, shields, and bombs. You need that firepower to survive!"},
			{"speaker": "COLE", "emotion": "CONFIDENT", "text": "Supply pods... Got it! If these alien monsters think they can stop me from getting back to my daughter, they're dead wrong! Engaging thrusters!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Severe impact detected! Shields collapsed!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole! Stay with me! Medical pulse emergency... Cole, wake up!"}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "My reflexes... Sarah, something feels so strange. I was shooting those enemy ships before they even showed up on my radar. It felt like muscle memory... like I've dodged those exact lasers a hundred times before. How did I move that fast?"},
			{"speaker": "REYES", "emotion": "TENDER", "text": "That's your training and your adrenaline, Cole. Your instincts are kicking in faster than ever. You're flying better than anyone in history. Catch your breath... we have to push deeper into their lines."}
		]
	},
	3: {
		"title": "THE FLATLINE REVELATION",
		"epoch": "EPOCH 210",
		"subtitle": "The Unbroken Truth",
		"objective": "Fight through the blockade to reach the halfway point",
		"target_score": 1500,
		"intro": [
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Sarah, something is terrifyingly wrong with me! My hands... I can't feel the controls. I can't feel myself breathing. My breath isn't even fogging up the helmet glass... and my health monitor says zero pulse! Zero heartbeat! Sarah, why can't I hear my own heart?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cole... please, stop looking at the monitors! Just look ahead and survive this wave. You have to reach the halfway point. I... I can't keep lying to you. Reach the halfway mark, and I will explain everything."},
			{"speaker": "COLE", "emotion": "DETERMINED", "text": "I can't feel my own heartbeat, but I can still feel Maya's hugs. I'm not giving up on my daughter. Heading to the halfway mark—full throttle!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation failed. Recalibrating neural model..."}
		],
		"mid_event": [
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "A.R.I.A.... pause the simulation. That's enough... Cole, I'm so sorry."},
			{"speaker": "COLE", "emotion": "SHOCKED", "text": "Wait... the meteors stopped moving. The stars are frozen. Sarah... why did the whole world just freeze? Why are you crying?"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Cole... you didn't survive that asteroid in your first flight. You died out there in space."},
			{"speaker": "COLE", "emotion": "SHOCKED", "shake": true, "text": "What?! DIED?! No... that's impossible! I'm right here! I can talk, I can feel! I remember tucking Maya into bed before taking off! How can I be dead?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "When that asteroid crushed your cockpit, you were killed instantly. But your neuro-helmet had an emergency scanner. In your final seconds, it absorbed your brain waves, your memories, your instincts... and beamed them back to Cheyenne Mountain."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "You're not flying in space, Cole. You're inside our supercomputer, A.R.I.A. You are an AI copy of Captain Cole Vance."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "An AI copy...?! I'm just a ghost inside a computer?! Why would you do this to me?! Why wake me up just to make me die in space over and over?!"},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Because the alien mothership is charging a giant laser to drill straight into Earth's core! In less than twenty-four hours, Earth will be destroyed. No regular pilot can get close to it. Our only hope is a super-fast missile waiting in Cheyenne Mountain's Silo 04."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "That missile flies at Mach 20—twenty times the speed of sound. At that speed, the pressure would crush a living human body into paste. And we can't steer it by remote control because of alien jamming. We needed a pilot's mind inside the missile itself."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Then why ME?! Out of all the fighter pilots on Earth, why bring back my ghost?!"},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "We tried copying twelve other top pilots, Cole! Every single one went insane and their minds shut down after dying a couple of times in the simulation. But not you. You have died two hundred and ten times in this simulation... and you never stopped fighting."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Do you know why? Because you weren't fighting for medals or military pride. You were fighting for Maya. Your love for your little girl was the one thing in the universe so strong that even death couldn't break it."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Two hundred and ten deaths... All this time, I thought I was fighting to fly back home... but Maya is sitting in that bunker, waiting for a father who is already dead. God... this hurts worse than dying."},
			{"speaker": "REYES", "emotion": "TENDER", "text": "Cole, your real body died saving us. But your mind is the only reason Maya still has a world to wake up in tomorrow. When this simulation reaches 100% accuracy, we will upload your mind into the real missile for the final strike."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "Why did you tell me, Sarah? If I'm just an algorithm, you could have just kept using me until the end."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "Because watching you suffer through two hundred deaths was tearing me apart! You're not just code to me, Cole. You were my friend... and you deserve to know who you are and why you're making this sacrifice."},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Maya is only seven years old... She's all alone in that dark shelter holding my badge. If I have to become a missile to keep that monster away from my baby girl... then unfreeze this simulation, Sarah. Let's finish the flight."},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "Unfreezing simulation. Go get them, Cole."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "Sarah... does Maya know? Does she know her dad never made it back?"},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "No. She wears your silver pilot wings around her neck every single day. She looks up at the sky and tells everyone that her daddy is up there guarding Earth like an angel."},
			{"speaker": "COLE", "emotion": "TENDER", "text": "Guarding Earth... Then I won't let her down. Ghost or human, a father keeps his promises. Start Epoch 211, Sarah. Let's finish this."}
		]
	},
	4: {
		"title": "THE SOVEREIGN PERIMETER",
		"epoch": "EPOCH 950",
		"subtitle": "The Awakened Will",
		"objective": "Destroy the alien fleet surrounding the Mothership",
		"target_score": 2000,
		"intro": [
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "The flight simulation is at 98.4%! Cole, your reflexes are dodging their attacks before the alien computers can even target you!"},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "I remember every single way they killed me in the last nine hundred runs. I know their moves before they even make them! Sarah, tell Silo 04 to fuel the real missile. I'm tearing their fleet apart!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "WARNING: Safety limits disabled. Neural processing running at maximum capacity."}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation failed. Resetting simulation..."}
		],
		"outro": [
			{"speaker": "COLE", "emotion": "RESOLUTE", "text": "Their defense fleet is wiped out! The path to the mothership is wide open!"},
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "WARNING: The Sovereign Leviathan is charging its planet-breaker laser! Earth will be hit in three minutes!"},
			{"speaker": "REYES", "emotion": "RESOLUTE", "text": "A.R.I.A., load the mothership simulation! Cole... this is it. One thousand runs of sacrifice come down to this final fight. Bring that monster down!"},
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "Loading final simulation: Flagship Sovereign Leviathan."}
		]
	},
	5: {
		"title": "THE CONVERGENCE VECTOR",
		"epoch": "EPOCH 1000",
		"subtitle": "Showdown with the Sovereign Dreadnought",
		"objective": "Destroy the Sovereign Leviathan simulation & launch the real missile",
		"target_score": 3500,
		"intro": [
			{"speaker": "ARIA", "emotion": "BROADCAST", "text": "WARNING: Sovereign Leviathan engaged. Giant laser at 85% charge."},
			{"speaker": "REYES", "emotion": "DESPERATE", "text": "Cole, target the glowing exhaust port under the mothership! The real missile launches in two minutes! Break through their shields!"},
			{"speaker": "COLE", "emotion": "CALCULATING", "text": "For every time I died in this dark... for every second I lost with my daughter... THIS IS FOR MAYA! I'm taking this ship down!"}
		],
		"player_death": [
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation failed. Resetting simulation..."}
		],
		"boss_defeat": [
			{"speaker": "COLE", "emotion": "CALCULATING", "shake": true, "text": "Direct hit on their main core! Their shields are blowing apart!"},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation Complete: 100%. Accuracy: 99.99%."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Flight path locked. Transferring Cole's mind to the real Silo 04 missile."},
			{"speaker": "REYES", "emotion": "GRIEF", "text": "Cole... you did it! One thousand runs of sacrifice... you conquered the impossible! The real missile in Silo 04 is powering up. We're uploading your mind to the guidance system right now..."},
			{"speaker": "COLE", "emotion": "HEARTBROKEN", "text": "My job in this computer is done. Sarah... promise me you'll take care of Maya. Tell her Daddy loved her with all his heart. Tell her to watch the stars tonight."},
			{"speaker": "REYES", "emotion": "HEARTBROKEN", "text": "I swear it on my life, Cole. Thank you... for saving us all."},
			{"speaker": "ARIA", "emotion": "CALCULATING", "text": "Simulation ended. Mind transfer complete. Switching to real-world launch."}
		]
	}
}
