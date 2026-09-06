# 🚀 Space Shooter

A fast-paced, top-down 2D arcade space shooter built with **Godot Engine 4.7**. Pilot your starship through a dangerous asteroid field, collect power-ups, unleash screen-clearing bombs, and beat your high score!

---

## 🎮 Gameplay & Features

- **Player Controls & Movement**: Smooth 2D spaceship handling with viewport boundary clamping so you never fly off-screen.
- **Weapon System**:
  - **Standard Laser**: Blue primary laser cannon.
  - **Rapid Fire Powerup**: Red high-velocity rapid blaster.
  - **Spread Fire Powerup**: Green tri-cannon wing spread shot.
- **Defensive & Utility Powerups**:
  - **Shield**: Energy barrier that absorbs an impact without taking hull damage.
  - **Health Repair**: Restores lost ship hull integrity (up to 3 max).
  - **Bomb**: Stockpile an EMP nuke and detonate it anytime to obliterate all on-screen meteors.
- **Dynamic Meteors**: Randomly selected asteroid sizes, textures, and angular velocities with mathematically balanced drift vectors.
- **Persistent High Score**: Saves your personal best across play sessions to `user://save_data.cfg`.
- **Game Over & Restart**: Instant restart loop to jump straight back into the action.

---

## ⌨️ Controls

| Action | Input |
| :--- | :--- |
| **Move Up** | `W` or `Up Arrow` |
| **Move Down** | `S` or `Down Arrow` |
| **Move Left** | `A` or `Left Arrow` |
| **Move Right** | `D` or `Right Arrow` |
| **Fire Lasers** | `Left Mouse Button` |
| **Detonate Bomb** | `E` |
| **Restart (Game Over)** | `Spacebar` |

---

## 📁 Project Architecture

```
Space-shooter/
├── Assets/           # Additional UI and powerup graphics
├── Audio/            # Background music (BGM) and sound effects (SFX)
├── Global/           # Autoload Singletons (Global.gd for scores and save data)
├── Graphics/         # PNG sprites for ships, meteors, lasers, backgrounds
├── Scenes/           # All Godot scene files (.tscn) and GDScripts (.gd)
│   ├── player.tscn   # Player ship entity, collision, weapons, particle thrusters
│   ├── level.tscn    # Main gameplay arena, spawners, boundaries, background
│   ├── meteor.tscn   # Meteor obstacle with physics detection & audio
│   ├── laser.tscn    # Laser projectile with automated despawning
│   ├── control.tscn  # Game over screen with scores and restart handling
│   ├── ui.tscn       # HUD displaying current hull health and elapsed score
│   ├── explosion.tscn# Bomb explosion screen effects
│   └── powerup.tscn  # Powerup collectibles (Shield, Health, Bomb, Rapid, Spread)
├── project.godot     # Godot engine configuration and input mappings
├── CHANGES.md        # Comprehensive log of all codebase modifications
├── MEMORY.md         # Active development roadmap and task status
└── README.md         # Game overview and setup documentation
```

---

## 🛠️ How to Run the Game

### In Godot Editor
1. Install **Godot Engine 4.7** (Standard or .NET / Mono).
2. Open the Godot Project Manager and click **Import**.
3. Select the `project.godot` file in this repository.
4. Press **F5** (or the Play button in the top right) to run the game.

### From Command Line (Headless Validation)
To syntax-check the project without opening the full editor window:
```powershell
& "<path_to_godot_console.exe>" --headless --quit
```

---

## 👥 Version Control Guidelines for Developers

> [!WARNING]
> **CRITICAL RULE FOR ALL COLLABORATORS & AGENTS:**
> - **DO NOT GITIGNORE `*.import` FILES**: These files preserve texture compression settings and resource UIDs.
> - **DO NOT GITIGNORE `*.uid` FILES**: In Godot 4.4+, `.uid` files ensure script and scene references remain valid across computers.
> - **The `.godot/` folder IS ignored**: Local shader caches and editor layout configs should never be committed to Git.
> - **Record all changes**: Any modifications must be recorded into [CHANGES.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/CHANGES.md) and tracked in [MEMORY.md](file:///d:/Ansh/Git_Repos/SpaceShooter/Space-shooter/MEMORY.md).
