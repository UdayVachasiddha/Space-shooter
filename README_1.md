# Protocol: Echo-Zero

Protocol: Echo-Zero is a 2D sci-fi space shooter developed using Godot Engine 4.7 for GameJam26.

Players pilot a starfighter through orbital meteor storms and engage enemy ships while utilizing various power-ups. The game features a story campaign and an endless runner mode.

---

## Our Vision

Our vision for Protocol: Echo-Zero is to deliver a space shooter that combines standard arcade mechanics with a clear narrative. The goal is to provide responsive controls, dynamic visuals, and engaging physics, such as aerodynamic banking, while maintaining an integrated user interface.

## The "Illusion" Requirement (GameJam26)

To address the "Illusion" theme of the competition, we created Sector 05: The Phantom Nebula, accessible in Chaos Mode and Endless Runner mode. This map creates the illusion of a corrupted simulation by altering core game elements:

- **Visuals**: Upon entering the sector, a custom Sobel edge-detection shader transforms the standard sci-fi graphics into a black-and-white, hand-drawn aesthetic. 
- **Mechanics**: The map introduces "Ghost Meteors." These appear as standard obstacles but are structurally altered. When destroyed, they evaporate into black residue that sinks into the background rather than exploding.
- **Physics**: The ship's standard inertia and slippery movement are removed, changing how the player interacts with the environment.
- **Transitions**: Pausing or exiting the map immediately restores the standard user interface and physics, reinforcing the illusion.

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
- **Chapter 1**: A routine patrol encounters an anomaly.
- **Chapter 2**: Alien ships breach the sector.
- **Chapter 3**: The player discovers the truth behind the simulation.
- **Chapter 4**: The player executes high-speed flight maneuvers.
- **Chapter 5**: A multi-phase boss encounter against the Sovereign Leviathan.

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
