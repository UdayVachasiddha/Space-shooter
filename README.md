# 🚀 Protocol: Echo-Zero (Space Shooter)

> *"The calculation was never about survival. It was about love."*

Welcome to **Protocol: Echo-Zero**, an intense, high-octane 2D sci-fi space shooter built in **Godot Engine 4.7** for **GameJam26**. 

Take the helm of an experimental starfighter, weave through deadly orbital meteor storms, unleash devastating quantum power-ups, and battle the colossal alien dreadnought **Sovereign Leviathan** in a story campaign packed with mystery, action, and emotional heart.

---

## 📥 How to Run the Game (For Players)

If you downloaded the game package from the Google Drive / Game Jam release, you will have the following files:

```
GameJam26/
├── Protocol.exe          # Main game executable
├── Protocol.pck          # Game asset and scene package
└── Protocol.console.exe  # (Optional) Debug console launcher
```

### ⚡ Quick Start:
1. **Keep files together**: Make sure **`Protocol.exe`** and **`Protocol.pck`** are placed in the **same folder**.
2. **Launch**: Double-click **`Protocol.exe`** to start playing!
3. *(Optional)*: If you experience any issues or wish to see debug telemetry logs, run **`Protocol.console.exe`**.

> [!IMPORTANT]
> Do **not** separate or delete `Protocol.pck`. The `.exe` needs the `.pck` file in the same directory to load the game's audio, textures, and levels.

---

## 🎮 Game Modes

### 1. 📖 Story Campaign ("Protocol: Echo-Zero")
Experience a full narrative journey spanning **5 chapters**:
- **Chapter 1: The Gathering Storm** — Deep space routine patrol turns into a catastrophe.
- **Chapter 2: Anomalous Incursion** — Alien interceptors breach the sector.
- **Chapter 3: The Flatline Revelation** — Uncover the shocking truth behind the flight simulator.
- **Chapter 4: The Convergence Push** — Perfecting the impossible Mach-20 flight vector.
- **Chapter 5: Sovereign Leviathan** — Epic 3-phase boss fight against the colossal alien dreadnought, followed by a blockbuster 5-act cinematic finale.

### 2. ♾️ Endless Simulation Mode
Unlocked upon finishing the campaign (or accessible from the main menu):
- Face endless, escalating waves of asteroids and alien attack squadrons.
- Build up high-scoring kill combos (`x1` up to `x5`).
- Compete for the ultimate personal high score, saved persistently.

---

## ⌨️ Controls & Input

| Action | Primary Input | Alternative Input |
| :--- | :--- | :--- |
| **Move Up (Forward Thrust)** | `W` | `Up Arrow` |
| **Move Down (Brake / Reverse)** | `S` | `Down Arrow` |
| **Move Left (Bank Left)** | `A` | `Left Arrow` |
| **Move Right (Bank Right)** | `D` | `Right Arrow` |
| **Fire Primary Lasers** | `Left Mouse Button` | `Hold to Auto-Fire` |
| **Detonate Singularity EMP Bomb** | `E` | — |
| **Advance Dialogue / Skip Typing** | `Spacebar` | `Left Mouse Click` |
| **Restart (Game Over Screen)** | `Spacebar` | — |

> [!TIP]
> **Flight Physics**: When you strafe left or right, your ship dynamically banks into the turn, and aerodynamic wingtip wind slipstreams deflect realistically with your flight vector! Holding `W` accelerates your wind trails and background speed into warp overdrive!

---

## ⚡ Arsenal & Power-ups (Subroutines)

Collect glowing power-up capsules dropped by destroyed meteors and enemy ships:

| Icon | Power-Up | Subroutine Name | Effect |
| :---: | :--- | :--- | :--- |
| 🛡️ | **Shield** | `Void Harmonic Shield` | Deploys an electric-cyan hexagonal energy barrier that absorbs an impact without damaging your hull. |
| 💚 | **Repair Nanites** | `Hull Integrity Nanobots` | Repairs 1 lost health cell on your hull status pod (up to 3 max). |
| 💣 | **EMP Bomb** | `Singularity Charge` | Stocks an EMP nuke (`E` key). Detonates a massive dual-stage vector shockwave that vaporizes all on-screen hazards. |
| ⚡ | **Rapid Fire** | `Temporal Accelerator` | Overclocks weapon systems into a blistering high-velocity red plasma stream. |
| 🔱 | **Spread Shot** | `Dimensional Scatter` | Fires a wide green tri-laser fanning barrage to obliterate swarms across the entire screen. |

---

## 🌌 Lore & Story Overview (Spoiler-Free)

> *Cheyenne Mountain Underground Facility // Colorado Springs, Earth*

Earth is under immediate orbital threat from an alien flagship dreadnought and a catastrophic meteor storm. Standard human reflexes cannot survive the 20G maneuvers required to navigate the falling debris and intercept the mothership's thermal core.

EDF Command has activated **Protocol: Echo-Zero** — a high-speed neural training simulation to compile a single, flawless Mach-20 hypersonic kinetic flight vector. 

You pilot the simulation as **Captain Cole Vance**, supported by **Dr. Sarah Reyes** and quantum tactical AI **A.R.I.A.**, fighting to protect those waiting in the shelters below — including Cole's young daughter, **Maya**.

---

## 🛠️ Running from Source (For Developers & Judges)

If you have the source repository and want to run or inspect the project in the engine:

1. Download and install **[Godot Engine 4.7](https://godotengine.org/)** (Standard or .NET / Forward+).
2. Launch Godot, click **Import**, and browse to this project directory to select `project.godot`.
3. Press **F5** (or click the **Play** button in the top right corner) to run the game.

### Headless Syntax Validation
You can run automated checks without opening the editor window:
```powershell
& "<path_to_godot_console.exe>" --headless --editor --quit
```

---

## 🏆 Credits & Acknowledgments

- **Game Engine**: [Godot Engine 4.7](https://godotengine.org/)
- **Event**: Built for **GameJam26**
- **Music & Audio**: 
  - Soundtrack: *Endgame* by chiphead64
  - Sound FX: Kenney Space Audio & Custom Layered SFX
- **Visual Assets**: 
  - Kenney Space Shooter Redux
  - Custom 256×256 Vector Power-up Icons & Character Avatars
  - Font: *Inter* (by Rasmus Andersson, OFL License) & *KenVector Future*

---

*Thank you for playing **Protocol: Echo-Zero**! Good luck out there, Captain.* 🚀
