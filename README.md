# Protocol: Echo-Zero

Protocol: Echo-Zero is a 2D sci-fi space shooter developed using Godot Engine 4.7 for GameJam26.

Players pilot a starfighter through orbital meteor storms and engage enemy ships while utilizing various power-ups. The game features a story campaign and an endless runner mode.

---

## Our Vision

Our vision for Protocol: Echo-Zero is to deliver a space shooter that combines standard arcade mechanics with a clear narrative. The goal is to provide responsive controls, dynamic visuals, and engaging physics, such as aerodynamic banking, while maintaining an integrated user interface.

## The "Illusion" Requirement (GameJam26)

To embody the **"Illusion"** theme of GameJam26, *Protocol: Echo-Zero* weaves the concept into every tier of the game—narrative storytelling, visual rendering, environmental mechanics, and dimension-bending gameplay:

### 1. Narrative & Psychological Illusion: The Simulated Reality
* **The Living Pilot Deception**: The player experiences the game through Captain Cole Vance, who genuinely believes he is a living combat pilot in a real starfighter flying frontline sorties to protect Earth and return home to his daughter Maya.
* **The Tragic Truth**: In reality, Cole Vance was killed in action six months earlier during the defense of London. His preserved neural consciousness is trapped in *Protocol: Echo-Zero*—a high-frequency simulation running thousands of epochs in Cheyenne Mountain to compute the single viable flight path for a hypersonic missile (Silo 04) to destroy the alien flagship.
* **Preserving the Illusion**: Command (Dr. Sarah Reyes) actively conceals the simulation from Cole to prevent cognitive destabilization, maintaining his belief in his physical survival until the mission achieves 100% convergence.

### 2. Foreshadowing Glitches: Cracks in the Simulation
Rather than spoiling the twist upfront, the game presents subtle sensory and digital anomalies that hint at the simulated nature of reality:
* **The Phasing Asteroid (Chapter 2 Cutscene)**: A glitched asteroid descends straight toward the cockpit but completely phases through the player's hull without causing damage or impact, triggering intense confusion and panic from Cole while Command hurriedly passes it off as a "sensor mirage."
* **The Phantom Ship Mirror (Chapter 3)**: A delayed holographic reflection of Cole's own ship appears drifting beside him in real time, mimicking his movements like a render desync error.
* **Biometric Disconnect (Chapter 3)**: The ship's HUD monitors begin flashing flatline indicators—heart rate zero, respiration offline, life support error codes—even as Cole continues to steer the starfighter.
* **Post-Boss Matrix Dissolution (Chapter 5)**: The illusion holds until the Sovereign Leviathan dreadnought is destroyed; only then does the cockpit and cosmic starfield dissolve into cascading digital green code and static, seamlessly transitioning into the real-world Silo 04 revelation.

### 3. Visual & Perceptual Illusion: Sector 05 (The Phantom Nebula)
Accessible via wormholes in Endless Simulation and Portal 4 in Chaos Mode:
* **Manga/Noir Edge Detection Shader**: A custom post-processing Sobel convolution filter and luminance inverter strips all color from the game, rendering standard sci-fi assets as stark, hand-drawn black-and-white sketches.
* **Ghost & Optical Illusion Meteors**: Debris fields in this sector contain 40% visual mirage meteors that pass harmlessly through laser blasts and ship shields without collision, forcing players to discern genuine threats from perceptual phantoms.
* **Ethereal Ghost State**: Special green-core ghost meteors grant the ship a temporary phase-shifted phantom state, allowing Cole to bypass physical barriers.

### 4. Inverted Reality Illusion: Sector 06 (The Chaos Dimension)
Accessible via Portal 5 in Chaos Mode:
* **The Asset Disguise Illusion**: Core roles and visual identities are inverted—meteors take on the visual sprites of enemy spacecraft, while the player's ship assumes the disguise of an asteroid.
* **Subverted Threat Behaviors**: Deceptive obstacles mimic starships but behave with unpredictable mechanics: some fire 8-way omnidirectional laser starbursts, while others charge toward the player and self-detonate upon proximity.

### 5. Dimensional Depth Illusion: 2.5D Pseudo-3D Perspective (Map 3)
* **Trapezoidal Projection & Depth Scaling**: Implements an optical illusion of genuine 3D space depth within a 2D engine. As celestial bodies and hazards travel from the distant vanishing point toward the screen foreground, dynamic non-linear scaling, rotational perspective, and faux-3D parallax create the convincing illusion of a third physical axis.

### 6. Tactical Illusion Abilities (Story Campaign)
* **Player-Created Illusion: Holographic Decoy (`[Q]` / `Right-Click`)**: Fulfills the jam criterion that players actively create and manipulate illusions to overcome challenges. The player projects a phase-shifted holographic clone of their starship forward. All hostile alien tracking radars, drone swarms, and Dreadnought turrets immediately redirect their fire toward the illusion. Upon expiration or sustaining critical hits, the decoy collapses into an electromagnetic pulse (EMP), neutralizing incoming projectiles within its blast radius.
* **Boss Hall of Mirrors: Sovereign Leviathan Doppelgangers**: During Chapter 5 (Phase 2), the final flagship Dreadnought initiates an optical illusion protocol, projecting two holographic doppelgangers flanking the genuine warship. Firing at the phantoms triggers digital static (`ILLUSION // 0 DMG`), challenging the player to identify the authentic vessel via thermal core flares and HUD damage feedback.

### 7. GameJam Twist: Breaking the 4th Wall (Story Mode)
In alignment with the competition's twist requirement, the boundary between the simulated reality and the real human player is directly shattered:
* **The Identity Breach (OS Username Detection)**: In Story Mode, the system queries the player's real PC account name. Immediately after the climactic Chapter 5 boss fight, A.R.I.A. announces that flight controls were piloted from outside the matrix by external terminal operator (`[Player's PC Name]`), causing Cole to panic as he realizes someone outside the simulation was moving his hands. In the epilogue and memorial credits, the terminal and Command formally address and commend the player by their real name.
* **The Pause Menu Character Plea**: When pausing the game in Story Mode, A.R.I.A. transmits directly to the player at the bottom of the screen with her character portrait: *"Dont leave us [Player's PC Name] we need your help"*. Attempting to abort to the main menu prompts an urgent emotional plea and a confirmation modal asking if you truly want to sever the connection and leave Cole behind.

---

## How to Run the Game

If you downloaded the release package, you will have the following files:

- `Protocol.exe` (Main executable)
- `Protocol.pck` (Game asset package)
- `Protocol.console.exe` (Optional debug console)

### Instructions
1. Ensure both `Protocol.exe` and `Protocol.pck` are located in the same directory.
2. Run `Protocol.exe` to start the game.
3. (Optional) Run `Protocol.console.exe` to view debug logs.

Note: The game will not run if `Protocol.pck` is missing or separated from the executable.

---

## Game Modes

### 1. Story Campaign
A narrative mode consisting of five chapters:
- **Chapter 1**: A routine patrol encounters a cataclysmic orbital barrage.
- **Chapter 2**: Alien interceptors breach the sector; an asteroid anomaly phases through the ship.
- **Chapter 3**: High-intensity dogfighting accompanied by phantom ship echoes and sensory glitches.
- **Chapter 4**: High-speed combat through the alien dreadnought perimeter.
- **Chapter 5**: Multi-phase boss encounter against the Sovereign Leviathan dreadnought, followed by the revelation of the truth behind the simulation.

### 2. Endless Simulation Mode
Unlocked after completing the campaign, or accessible from the main menu:
- Infinite waves of asteroids and enemy ships.
- A combo system that increases score multipliers.
- Persistent high-score tracking.

---

## Controls

| Action | Primary Input | Alternative Input |
| --- | --- | --- |
| Move Up | `W` | `Up Arrow` |
| Move Down | `S` | `Down Arrow` |
| Move Left | `A` | `Left Arrow` |
| Move Right | `D` | `Right Arrow` |
| Fire Lasers | `Left Mouse Button` | Hold to Auto-Fire |
| Detonate EMP | `E` | None |
| Advance Dialogue | `Spacebar` | `Left Mouse Click` |
| Restart | `Spacebar` | None |

Note: The ship banks dynamically when moving horizontally, and holding forward accelerates the background scrolling speed.

---

## Power-ups

Power-ups are dropped by destroyed obstacles and enemies:

- **Shield**: Deploys a barrier that absorbs one impact.
- **Repair**: Restores one health point.
- **EMP Bomb**: Clears all hazards on the screen.
- **Rapid Fire**: Increases weapon firing rate.
- **Spread Shot**: Fires lasers in a wide arc.

---

## Story Overview

Earth is threatened by an alien dreadnought and a meteor storm. Because standard human reflexes are insufficient for the required maneuvers, Earth Defense Force Command activates Protocol: Echo-Zero, a high-speed neural training simulation. 

The player takes the role of Captain Cole Vance, assisted by Dr. Sarah Reyes and an AI named A.R.I.A., to master the simulation and defend the planet.

---

## Running from Source

To run or inspect the project using the Godot Engine:

1. Install Godot Engine 4.7.
2. Open Godot, click **Import**, and select `project.godot` in this directory.
3. Press **F5** to run the project.

### Headless Syntax Validation
To run automated checks via the command line:
`path_to_godot_console.exe --headless --editor --quit`

---

## Credits

- **Engine**: Godot Engine 4.7
- **Event**: GameJam26
- **Music**: *Endgame* by chiphead64
- **Sound FX**: Kenney Space Audio and custom assets
- **Visual Assets**: Kenney Space Shooter Redux, custom icons
- **Fonts**: *Inter* and *KenVector Future*
