# 🚀 Space Shooter: Master Roadmap & Feature Backlog (`to do.md`)

This living backlog tracks all game expansion pillars, feature concepts, and architectural roadmaps to elevate Space Shooter from an arcade prototype into a feature-rich, high-retention commercial title.

---

## 🧭 Master Pillars Overview

| Pillar | Focus Area | Status | Key Highlights |
| :--- | :--- | :--- | :--- |
| **Pillar 1** | **In-Game Economy & Subway Surfers Key Revive** | ✅ **COMPLETED** | Star Credits, Magnetic Vacuum Pull, 5s Bullet-Time Revive, EMP Screen Clear, 3.5s Shield, HUD Counters |
| **Pillar 2** | **Hangar & Starfighter Arsenal (Ships & Upgrades)** | ✅ **COMPLETED** | 4 Playable Ship Classes, 4 Upgradable Subsystems (5 Tiers), Interactive Hangar Showroom |
| **Pillar 3** | **Dynamic Sector & Map Biome System** | ✅ **COMPLETED** | 4 Distinct Celestial Sectors, 6K-Pt Wormhole Portals, 4 Geometric Silhouettes, Risk/Reward Multipliers |
| **Pillar 4** | **Multiplayer & Online Interaction** | ⚪ **BACKLOG** | Local 2-Player Shared Screen Co-op, Asynchronous Distress Beacons, Online Room-Code P2P |
| **Pillar 5** | **Dialogue Voiceover & Transceiver Audio** | ⚪ **BACKLOG** | Dedicated Voice Bus, Automatic BGM Ducking, Mono Ogg Vorbis Sync, A.R.I.A. Military Radio Filter |

---

## ✅ Pillar 1: In-Game Economy & Subway Surfers-Style Quantum Key Revive
*Status: Completed & Verified on 2026-09-16*

- [x] **Dual Currency System (`Global.gd`)**:
  - **Star Credits (Coins)**: Droppable gold energy cores gathered during flight; saved to persistent wallet in `user://save_data.cfg` under `[Economy]`.
  - **Quantum Keys**: Rare revive cores used to escape fatal destructions.
  - **Starter Veteran Gift**: 500 Star Credits + 3 Quantum Keys automatically credited to new profiles.
- [x] **Collectible Coins & Magnetic Vacuum Pull (`coin.tscn`, `coin.gd`)**:
  - Physics pop impulse on drop + gentle downward drift.
  - Smooth magnetic acceleration toward player ship when within 175px (up to 520px/s).
  - High-tech collection audio chime (`sfx_zap.ogg` pitched high) and sparkle burst.
- [x] **Meteor & Enemy Drops (`meteor.gd`, `enemy.gd`)**:
  - Meteors: 65% chance for 1–3 Star Credits, 2% rare chance for Quantum Keys.
  - Enemies: 2–5 Star Credits, 5% rare chance for Quantum Keys.
- [x] **Subway Surfers-Style Emergency Revive Flow (`revive_modal.tscn`, `revive_modal.gd`)**:
  - Intercepts lethal damage with bullet-time time dilation (`time_scale = 0.15`) and pulsing red vignette.
  - Pitched rhythmic heartbeat audio pulse (`sfx_twoTone.ogg`) and real-time 5.0-second countdown bar.
  - **Cost Escalation**: 1st Revive = 1 Key, 2nd Revive = 2 Keys, 3rd Revive = 4 Keys (max 3 per run).
  - **Revive Action (`[SPACE]` / Click)**: EMP Screen-Clearing shockwave (`sfx_shieldDown.ogg` bass boom), full 100% hull restore, and 3.5-second rotating invulnerability shield.
  - **Decline (`[ESC]` / Timeout)**: Aborts safely to Game Over debrief.
- [x] **HUD Top-Bar Economy Pod (`ui.tscn`, `story_hud.tscn`)**:
  - Top-right HUD chips displaying real-time Star Credits and Quantum Keys with animated scale-bounce on collect.
- [x] **Post-Run Debrief Earnings Tally (`control.tscn`, `control.gd`)**:
  - Game Over screen displays `SALVAGED CREDITS: +XX` and updated bank total.

---

## ✅ Pillar 2: Hangar & Starfighter Arsenal (Ship Purchase & Subsystem Upgrades)
*Status: Completed & Verified on 2026-09-16*

### 1. Starfighter Hangar Roster (4 Unique Playable Ships):
- **Vanguard Mk-I** (`playerShip1_*.png` - Default Starfighter):
  - *Profile*: Balanced standard chassis.
  - *Base Stats*: 3 HP, 500 Speed, 0.25s Fire Rate, 175px Magnet Radius.
  - *Skins*: Red, Blue, Green, Orange.
  - *Cost*: Unlocked by default (Free).
- **Phantom Striker** (`playerShip2_*.png` - Agile Interceptor):
  - *Profile*: High-speed glass cannon with rapid dual forward blasters.
  - *Base Stats*: 2 HP, 620 Speed (+24%), 0.18s Fire Rate (+28%), 190px Magnet Radius.
  - *Skins*: Blue, Red, Green, Orange.
  - *Cost*: 1,200 Star Credits.
- **Titan Dreadnought** (`playerShip3_*.png` - Heavy Battlecruiser):
  - *Profile*: Heavy armored warship built for kinetic brawling.
  - *Base Stats*: 4 HP (+33%), 420 Speed (-16%), 0.32s Fire Rate, 220px Magnet Radius.
  - *Skins*: Red, Blue, Green, Orange.
  - *Cost*: 2,500 Star Credits.
- **Sovereign Interceptor** (`ufo*.png` - Alien Matrix Starfighter):
  - *Profile*: Experimental reverse-engineered Sovereign craft with wide collection aura.
  - *Base Stats*: 3 HP, 540 Speed, 0.22s Fire Rate, 250px Magnet Radius.
  - *Skins*: Blue, Red, Green, Yellow.
  - *Cost*: 4,000 Star Credits + 5 Quantum Keys.

### 2. Independent Per-Ship Subsystem Hardware Upgrades:
Each starfighter retains its **own isolated hardware progression** (upgrading Hull or Cannons on Vanguard does not boost Phantom):
- **Hull Armor Plating** (`hull`): Boosts maximum ship HP (with dynamically scaling HUD health bars and cells).
- **Overclocked Cannons** (`cannons`): Reduces weapon cycle delay (-8% per tier down to 0.08s).
- **Ion Thrusters** (`thrusters`): Increases impulse flight velocity (+35 px/s per tier).
- **Magneto-Collector** (`magnet`): Expands magnetic vacuum suction radius (+45 px per tier).
- **Tier Escalation Costs**:
  - Tier 1: Installed by default.
  - Tier 2: 150 Star Credits.
  - Tier 3: 350 Star Credits.
  - Tier 4: 750 Star Credits.
  - Tier 5 (MAX): 1,500 Star Credits.

### 3. Interactive Hangar Showroom (`Scenes/hangar.tscn`, `Scenes/hangar.gd`):
- **Main Menu Integration**: Dedicated `STARFIGHTER HANGAR` button with amber/gold styling (`#F3B24D`) positioned directly below `ENDLESS SIMULATION`.
- **Interactive Turntable Showroom**: Smooth floating sine-wave preview of active starfighter with class badges, lore descriptions, and dynamic statistics progress bars.
- **Instant Skin Swapping**: Interactive color swatches for each starfighter with immediate preview updates and persistent storage.
- **Modular Upgrade Matrix**: 4 dedicated upgrade cards with real-time stat delta previews (`Current ➔ Next`), 5-pip visual gauges, and sound-effect-backed purchasing.
- **Fleet Persistence**: Auto-saves and loads `[Hangar]` data in `user://save_data.cfg`.
- **Dynamic In-Flight & Menu Integration**: Main menu title ship, in-flight player ship, and coin magnets dynamically synchronize with equipped ship and hardware tier stats.

---

## ✅ Pillar 3: Dynamic Sector & Map Biome System & Revive Bug Fix
*Status: Completed & Verified on 2026-09-17*

### 1. Bug Fix: Revive Countdown Re-Entrance Protection:
- **Root Cause**: Secondary meteor collisions occurring during the slow-motion bullet-time window were re-invoking `show_revive_prompt()`, resetting `time_left` back to 5.0 seconds.
- **Resolution**:
  - `revive_modal.gd`: Added strict `if is_active: return` re-entrance guard.
  - `level.gd` & `story_level.gd`: Flagged `is_revive_pending = true` and `player.is_invulnerable = true` immediately on fatal hit to lock out damage events during slow motion.
  - Fully verified via automated test suite.

### 2. Celestial Biomes & Environmental Hazard Multipliers (`Scenes/Sectors/sector_data.gd`):
- **Sector 1: Orbital Debris Field (`debris`)**:
  - *Visuals*: Deep purple void and starfield (`darkPurple.png`, cold violet nebula `Color(0.25, 0.1, 0.4, 0.2)`).
  - *Risk / Reward*: Low Risk // Baseline (1.0x credits, 1.0x speed, 5x combo cap) — safe haven to recover hull.
- **Sector 2: Cygnus Radiant Nebula (`cygnus`)**:
  - *Visuals*: Electric aqua interstellar gas clouds (`blue.png`, aqua nebula `Color(0.05, 0.5, 0.75, 0.35)`).
  - *Risk / Reward*: Moderate Risk // +25% Credits, +15% Power-ups, +15% meteor speed, 6x combo cap.
- **Sector 3: Solar Corona Hazard (`corona`)**:
  - *Visuals*: Superheated plasma backdrop (`purple.png`, fiery amber nebula `Color(1.0, 0.42, 0.05, 0.4)`).
  - *Risk / Reward*: High Risk // +35% Credits, +20% Keys, +25% meteor speed, thermal meteor tint, 7x combo cap.
- **Sector 4: Sovereign Cyber Void (`void`)**:
  - *Visuals*: Deep obsidian cyber void with neon violet lattice (`black.png`, cyber matrix `Color(0.35, 0.05, 0.55, 0.35)`).
  - *Risk / Reward*: Extreme Risk // +60% Credits, +40% Keys, +30% meteor speed, +30% spawn density, double combo cap (up to 10x!).

### 3. Wormhole Portal Mechanics & Distinct Geometric Silhouettes (`wormhole.tscn`, `wormhole.gd`):
- **Spawn Cadence**: Periodically spawns every **6,000 points** in Endless Simulation.
- **Player Agency**: Drifts downward at 85 px/s; players freely choose whether to fly into the portal to warp or navigate around it to stay in the current sector.
- **Randomized Sector Transfer**: Transports the player to a randomly selected *different* sector (no rigid sequence).
- **4 Completely Distinct Geometric Visual Silhouettes**:
  1. *Sector 1 (Debris Field)*: Gravitational Asteroid Singularity with 5 orbiting micro-debris rocks revolving around a cold violet accretion disk.
  2. *Sector 2 (Cygnus Nebula)*: Interstellar Gas Cloud with electric aqua double-armed rotating spiral nebula arms and bioluminescent wisps.
  3. *Sector 3 (Solar Corona)*: Blazing Solar Prominence Sun-Gate with 12 pulsating solar prominence heat spikes and fiery arcs.
  4. *Sector 4 (Cyber Void)*: Sovereign Hyper-Tesseract Matrix with nested counter-rotating hexagonal wireframes and magenta hypercube lattice.
- **Tactical HUD Beacon**: Each portal displays an aerospace telemetry chip above it showing destination sector code, name, and risk/reward breakdown.

### 4. Hyperspace Warp Sequence & Background Transition (`space_background.gd`):
- **3-Phase Cinematic Jump**:
  - *Phase 1 (Spool-Up 0.5s)*: Starfield and wind streaks accelerate by 14.0x.
  - *Phase 2 (Hyperspace Jump 0.7s)*: Screen flash burst, background texture crossfade, nebula color tween, and `sfx_shieldUp.ogg` warp boom.
  - *Phase 3 (Deceleration 0.6s)*: Smooth relativistic speed drop back to 1.0x with an EMP shockwave clearing screen meteors.

### 5. In-Game HUD Telemetry & Warp Announcement Banner (`ui.tscn`, `ui.gd`, `story_hud.tscn`, `story_hud.gd`):
- **Sector Telemetry Pod**: Top-right glassmorphic telemetry badge displaying current sector name and hazard level.
- **Hyperspace Warp Banner**: Slide-in cinematic notification announcing target sector, threat profile, and credit multiplier upon entering wormholes.
- **Story Mode Chapter Alignment**: Chapter 1 ➔ Debris Field, Chapter 2 ➔ Cygnus Nebula, Chapter 3 ➔ Solar Corona, Chapter 4/5 ➔ Cyber Void.

---

## ⚪ Pillar 4: Multiplayer & Online Player Interaction
*Status: Backlog*

### Phase 1: Local 2-Player Shared Screen Co-op (Immediate Couch Co-op)
- Two pilots flying on the same screen cooperatively against hordes:
  - **Player 1 (Red Starfighter)**: `W/A/S/D` + `Space` to shoot + `Shift` for bomb.
  - **Player 2 (Blue Starfighter)**: `Arrow Keys` + `Numpad 0 / Enter` to shoot + `Numpad . / R-Ctrl` for bomb (or Dual Gamepad auto-detection).
- **Team Mechanics**:
  - Combined score counter.
  - **Pod Tether Revive**: When P1 is destroyed, their escape capsule floats on screen; P2 flying over the pod revives them with 1 HP!

### Phase 2: Asynchronous Online Features
- **Distress Beacon Salvage**: When any player dies in a sector, an encrypted Distress Beacon drops at that coordinate. Rescuing the beacon in a future run rewards both players bonus Star Credits & Quantum Keys.
- **Ghost Rivals**: Replay silhouette showing a friend's personal best run dodging obstacles alongside you.
- **Global Leaderboard**: Cross-platform high-score rankings.

### Phase 3: Real-Time Online Co-op (Godot 4 ENet)
- Direct P2P Room-Code lobby system (`Host Room` -> 6-digit Code -> `Join Room`).
- Synchronized meteor RNG seed and joint boss battles.

---

## ⚪ Pillar 5: Dialogue Voiceover & Transceiver Audio
*Status: Backlog*

- **Dedicated Voice Bus**: Separate `Voice` audio bus in `default_bus_layout.tres` with volume slider in Settings.
- **Sidechain BGM Ducking**: Automatically ducks music by `-6 dB to -8 dB` during dialogue speech.
- **Mono Ogg Vorbis Compression**: High-quality, low-memory 64–96 kbps voice recordings.
- **Military Transceiver Processing**: Bandpass filter (400Hz–3.5kHz) for A.R.I.A. artificial intelligence and distress comms.
