# 🛰️ Space Shooter: Multiplayer Overhaul & Custom Playlist Engine (`to do 1.md`)

This master implementation specification details the complete architectural plan to resolve lobby viewport overflow, decouple Random mode selection, introduce game-specific arenas with Valorant-style live TAB scoreboards, build a BombSquad-inspired Custom Playlist engine, and implement multi-round post-match debrief flows.

---

## 📋 Executive Overview & Task Checklist

| Module | Feature / Bug | Priority | Status | Target Files |
| :--- | :--- | :---: | :---: | :--- |
| **Fix 1** | **Lobby UI Corner Overflow & 16:9 Display Aspect Fix** | P0 | ✅ **DONE** | `project.godot`, `lobby_room.tscn`, `lobby_room.gd` |
| **Fix 2** | **Random Protocol Selection Decoupling (Select on Tap, Launch on Play)** | P0 | ✅ **DONE** | `lobby_room.tscn`, `lobby_room.gd`, `multiplayer_manager.gd` |
| **Feature 2.5** | **Match Category Segmentation (`| Free for all Match | Team Match |`)** | P0 | ✅ **DONE** | `lobby_room.tscn`, `lobby_room.gd`, `multiplayer_manager.gd` |
| **Feature 3** | **Mode-Specific Arena Loops & BombSquad In-Game Scoring HUD (`18/25`)** | P1 | ✅ **DONE** | `arena_level.tscn`, `arena_level.gd`, `space_background.gd` |
| **Feature 4** | **Valorant-Style Live In-Game TAB Scoreboard Overlay** | P1 | ✅ **DONE** | `arena_level.tscn`, `arena_level.gd`, `multiplayer_manager.gd` |
| **Feature 5** | **BombSquad-Inspired Custom Playlist Builder (Dedicated FFA & Team Creators)** | P1 | ✅ **DONE** | `lobby_room.tscn`, `lobby_room.gd`, `multiplayer_manager.gd` |
| **Feature 6** | **Dedicated Post-Game Scoring Boards (FFA Podium vs Team Wing) & 5s Debrief** | P1 | ✅ **DONE** | `arena_level.tscn`, `arena_level.gd`, `multiplayer_manager.gd` |

---

## 🛠️ Detailed Architectural Specifications

### 1. Lobby UI Corner Overflow & Display Aspect Fix
*Problem*: Running the game on wide displays (such as 1908×1008 as shown in the screenshot) causes edge elements (`◀ LEAVE SQUADRON`, `ADDRESS: ...`, and `PILOT: ...`) to clip off the screen.
*Root Causes*:
1. `project.godot` was missing `window/stretch/aspect="keep"`. Without aspect preservation, canvas scaling behaves inconsistently on non-16:9 displays.
2. In `lobby_room.tscn`, `VBox` relied on hardcoded pixel offsets (`offset_left = 24`, `offset_right = -24`) rather than clean layout margins.
3. Buttons like `LeaveBtn` had fixed widths (`170px`) that truncated glyphs (`◀`) and text in Kenney Future font.

*Implementation Plan*:
- [x] **Configure Project Display Stretch Settings (`project.godot`)**:
  - Set `window/stretch/mode="canvas_items"`.
  - Set `window/stretch/aspect="keep"`.
  - Guarantees letterboxing/pillarboxing on any resolution without element clipping.
- [x] **Restructure Lobby Root Container (`lobby_room.tscn`)**:
  - Set safe edge padding (`offset_left = 32.0`, `offset_top = 20.0`, `offset_right = -32.0`, `offset_bottom = -20.0`).
  - Set `LeaveBtn` minimum width to `200px` with proper text margins.
  - Set `PilotInfoBtn` to `210px` minimum width to fit callsign and ship comfortably.
  - Ensure `BottomRowLeft` and `BottomBar` use standard container spacing.

---

### 2. Random Protocol Selection Decoupling
*Problem*: Clicking the Random Protocol card immediately launched a match without allowing players to review settings or ready up.
*Required Behavior*: Clicking Random Protocol must select it like any normal mode, highlighting the card and updating match settings without launching.

*Implementation Plan*:
- [x] **Decouple Selection from Match Start (`lobby_room.gd`)**:
  - When `CardRandomMode` is left-clicked:
    - Set `MultiplayerManager.match_settings["game_mode"] = "random"`.
    - Apply gold border highlight to `CardRandomMode`.
    - Set `mode_edit_context_btn.visible = false`.
    - Broadcast lobby settings update to all connected peers via `rpc_sync_lobby_settings`.
- [x] **Execution on Match Launch (`multiplayer_manager.gd` / `lobby_room.gd`)**:
  - When the host clicks **`PLAY ▶`**:
    - If `match_settings["game_mode"] == "random"`:
      - Pick a random mode from `["keep_the_flag", "team_battle", "deathmatch", "coop_survival"]`.
      - Pick a random sector from `1..4`.
      - Store the resolved mode in `MultiplayerManager.active_match_mode`.
      - Broadcast and transition to `arena_level.tscn`.

---

### 2.5. Match Category Segmentation: `| Free for all Match | Team Match |`
*Problem*: Ambiguity between Team matches and Free-for-all matches when transitioning between rounds in custom playlists (e.g. what happens if a team lobby queues an FFA round, or an FFA lobby queues a 3v3 team mode).
*Required Solution*: Complete architectural separation between **Free For All** and **Team Match** categories via a top-level segmented toggle in the lobby. Each category exposes only compatible Engagement Protocols, maintains its own player roster format, and features its own dedicated Custom Playlist Creator.

*Implementation Plan*:
- [x] **Lobby Category Segmented Switch (`lobby_room.tscn`, `lobby_room.gd`)**:
  - Add segmented toggle header directly above the Mode Carousel:
    `[ 🚀 FREE FOR ALL MATCH ]` | `[ ⚔️ TEAM MATCH ]`
  - Active category highlighted with glowing accent border and vibrant fill (Cyan for FFA, Red/Blue split for Team).
  - Toggling category syncs across all peers via `rpc_sync_lobby_settings`.
- [x] **Engagement Protocol Filtering by Category**:
  - **When "Free for all Match" is Selected**:
    - Mode Carousel filters to show only FFA-compatible protocols:
      1. **Deathmatch** (`deathmatch` - renamed from Free-For-All): Solo kill race.
      2. **Keep The Flag ("Chosen One")** (`keep_the_flag` FFA variant): Solo carrier earns points, all other pilots hunt the carrier.
      3. **Co-op Swarm ("Survival Race")** (`coop_survival` FFA variant): Solo pilots compete for highest alien kill score.
      4. **Random Protocol** (`random`): Randomly selects among FFA pool modes.
      5. **Custom Playlist** (`custom`): Opens the **FFA Custom Playlist Creator**.
    - Roster displays a single unified roster of solo pilots (no Red/Blue wing assignment needed).
  - **When "Team Match" is Selected**:
    - Mode Carousel filters to show only Team-compatible protocols:
      1. **Team Battle** (`team_battle`): Red Wing vs Blue Wing deathmatch race.
      2. **Keep The Flag (3v3)** (`keep_the_flag` Team variant): Red vs Blue flag hold timer battle.
      3. **Co-op Swarm ("Squadron Defense")** (`coop_survival` Team variant): United squadron defending sectors against swarm invasion.
      4. **Random Protocol** (`random`): Randomly selects among Team pool modes.
      5. **Custom Playlist** (`custom`): Opens the **Team Custom Playlist Creator**.
    - Roster displays split Red Wing vs Blue Wing slots with team selection/switching buttons.
- [x] **Multiplayer State Updates (`multiplayer_manager.gd`)**:
  - Add `match_category` field to `match_settings` (`"ffa"` or `"team"`, default: `"ffa"`).
  - When category switches, automatically re-assign player teams appropriately:
    - If `"ffa"`: All connected peers have `team = "solo"`.
    - If `"team"`: Peers distributed into `"red"` and `"blue"` wings.

---

### 3. Mode-Specific Arena Mechanics & BombSquad In-Game Scoring HUD
*Problem*: All modes previously spawned the Keep The Flag pod and ceasefire circle regardless of mode. Furthermore, players could not track live scores without holding TAB.
*Required Behavior*:
1. Free-for-all and Team matches each feature dedicated game loops, spawn rules, and win conditions.
2. In-game HUD features a persistent top-left BombSquad-inspired live scoring display with inbox progress bars and collected point vs goal format (`18/25`).

*Implementation Plan*:
- [x] **BombSquad-Style In-Game Scoring HUD (`arena_level.tscn`, `arena_level.gd`)**:
  - **Location**: Top-left corner of the arena viewport (directly modeled on the BombSquad reference screen).
  - **Mode Title Header**: Displays active mode name in clean Kenney Future font (e.g. `Chosen One` / `Deathmatch` / `Team Wing Engagement`).
  - **Inbox Progress Bars**:
    - **In Free For All**:
      - One horizontal progress bar per active pilot, dynamically sorted by live score.
      - Each pilot assigned a distinct vibrant color (e.g. Purple, Cyan, Yellow, Orange, Green, Pink).
      - Left text: Pilot callsign (e.g. `anshum72`, `Magoogan`).
      - Right text: Live points format **`18/25`** (where `18` is currently achieved score, `25` is win goal).
      - The progress bar background smoothly fills horizontally proportional to `current_score / target_goal`.
    - **In Team Match**:
      - Dual horizontal progress bars:
        - `🔴 RED WING` with red progress bar fill.
        - `🔵 BLUE WING` with blue progress bar fill.
      - Right text: Live points format **`18/25`** (wing points vs win goal).
  - **Top Center Timer**:
    - Clean digital match countdown: `⏱ 04:28` with overtime pulse.
- [x] **All Engagement Protocols Support FFA (Universal Mode Rule Sets)**:
  - **Deathmatch (`deathmatch`)**:
    - Renamed from "Free-For-All".
    - First pilot to reach `ffa_target_kills` (default: 25 kills, displayed as `X/25`) wins the round.
    - Hide Flag Pod and ceasefire circle; scatter 6 orbital perimeter spawn waypoints.
  - **Keep The Flag - FFA / "Chosen One" (`keep_the_flag` FFA variant)**:
    - Single Quantum Flag spawns in the map center.
    - Whichever pilot scoops the flag becomes the **Chosen One** / **Quantum Carrier** (-15% thrust penalty, carrier beacon visual effect).
    - While holding the flag, the carrier accumulates 1 point per second.
    - All other pilots hunt the carrier; eliminating the carrier causes the flag to drop and be scoopable by anyone.
    - Goal format: First pilot to reach `flag_target_points` (default: 25 points, displayed as `X/25`) wins.
  - **Keep The Flag - Team 3v3 (`keep_the_flag` Team variant)**:
    - Red Wing vs Blue Wing. Picking up flag depletes that wing's remaining hold timer or accumulates points toward team goal (`18/25`).
  - **Team Battle (`team_battle`)**:
    - Red Wing vs Blue Wing deathmatch race to `team_target_kills` (default: 25 kills, displayed as `X/25`).
  - **Co-op Swarm (`coop_survival`)**:
    - FFA variant: Solo pilots race for highest alien kill count (`X/25` score).
    - Team variant: Squadron unites with shared lives against wave invasions (`WAVE 3/10`).
- [x] **Sector Environments (`space_background.gd`)**:
  - Sector 1 (Debris Field): Cold dark space, tumbling asteroids, grey nebula.
  - Sector 2 (Ion Storm): Electric cyan nebula, ion lightning particle flashes.
  - Sector 3 (Crimson Nebula): Vivid magenta/crimson clouds, dense space dust.
  - Sector 4 (Void): High-contrast pitch black cosmos with stark stellar points.

---

### 4. Valorant-Style Live In-Game TAB Scoreboard Overlay
*Problem*: Players cannot view live standings, team compositions, or individual stats during combat.
*Required Behavior*: Pressing and holding `TAB` displays a sleek, semi-transparent tactical overlay showing full match statistics, smoothly disappearing when released.

*Implementation Plan*:
- [x] **Scoreboard Node Hierarchy (`arena_level.tscn`)**:
  - Add `HUD/TabScoreboardModal` (`PanelContainer` with darkened glassmorphism background `Color(0.02, 0.03, 0.06, 0.88)`).
  - Centered layout with responsive width (`880px`) and `mouse_filter = MOUSE_FILTER_IGNORE` to prevent interfering with combat steering.
- [x] **Table Layout & Columns**:
  - Mode Title & Sector Header with live match clock / sector designation.
  - **FFA Mode Layout**: Single unified leaderboard sorted by Kills / Deaths:
    - Columns: `RANK` | `PILOT` | `VESSEL` | `KILLS` | `DEATHS` | `K/D` | `STATUS` | `PING`.
    - Top pilot decorated with a gold crown `👑 1ST`.
    - Local player row highlighted in glowing cyan/gold border.
  - **Team Battle Mode Layout**: Dual split tables:
    - Top Table: `🔴 RED WING SQUADRON` (Total Team Kills, Roster rows).
    - Bottom Table: `🔵 BLUE WING SQUADRON` (Total Team Kills, Roster rows).
  - **Keep The Flag Mode Layout**: Dual split tables with live remaining flag hold countdowns and flag hold times.
  - **Co-op Swarm Mode Layout**: Unified Allied Wing roster.
- [x] **Input Handling & Smooth Processing (`arena_level.gd`)**:
  - In `_unhandled_input(event)`:
    - On `KEY_TAB` pressed: `_set_tab_scoreboard_visible(true)` and immediately render telemetry.
    - On `KEY_TAB` released: `_set_tab_scoreboard_visible(false)`.
    - In `_process(delta)`: Auto-refreshes telemetry every 0.25s while TAB is held, and safely auto-dismisses on focus loss if `not Input.is_key_pressed(KEY_TAB)`.

---

### 5. BombSquad-Inspired Custom Playlist Engine (Dedicated FFA & Team Creators)
*Problem*: Players cannot queue custom sequences of different modes and sectors, and mixing team and FFA modes within a playlist creates rule and roster conflicts.
*Inspiration*: BombSquad's Custom Playlist system, where Free-for-all and Team categories maintain their own independent playlist creators and game queues.

*Implementation Plan*:
- [x] **Data Model Partitioning (`MultiplayerManager.gd`)**:
  - Playlists stored in `user://custom_playlists.json` separated by category:
    ```json
    {
      "ffa_playlists": [
        {
          "id": "ffa_gauntlet",
          "name": "FFA Mayhem Gauntlet",
          "rounds": [
            { "mode": "deathmatch", "sector": 2, "target": 25, "respawn": 2 },
            { "mode": "keep_the_flag", "sector": 4, "target": 30, "respawn": 3 },
            { "mode": "coop_survival", "sector": 1, "target": 20, "respawn": 2 }
          ]
        }
      ],
      "team_playlists": [
        {
          "id": "wing_tournament",
          "name": "Wing Championship",
          "rounds": [
            { "mode": "team_battle", "sector": 3, "target": 25, "respawn": 2 },
            { "mode": "keep_the_flag", "sector": 1, "target": 40, "respawn": 3 },
            { "mode": "coop_survival", "sector": 4, "target": 10, "respawn": 2 }
          ]
        }
      ]
    }
    ```
- [x] **Lobby UI Integration (`lobby_room.tscn`, `lobby_room.gd`)**:
  - Add `CardCustomMode` (`📋 CUSTOM PLAYLIST`) into the carousel cards.
  - Selecting Custom mode shows current active playlist name and round count.
  - Right-clicking `CardCustomMode` opens the **Category-Specific Playlist Manager Modal**:
    - When FFA is selected: Opens **FFA Playlist Creator** (only FFA modes can be added).
    - When Team is selected: Opens **Team Playlist Creator** (only Team modes can be added).
    - **Playlist Editor Controls**:
      - Add Round button (`[ + ADD ROUND ]`).
      - Round Item: Dropdown for Mode, Sector picker (1–4), Target score/kills, Reorder buttons (`▲`/`▼`), and Delete (`🗑`).
      - Playlist Name `LineEdit`.
      - Save / Delete Playlist buttons.
- [x] **Execution State Machine (`multiplayer_manager.gd`)**:
  - Track `current_playlist_index`, `current_round_index`, and cumulative `series_scores` across all rounds.


---

### 6. Dedicated After-Game Scoring Boards (FFA Podium vs Team Wing) & 5s Debrief
*Problem*: Post-match debrief was generic and didn't reflect the fundamental differences between Free For All and Team victories.
*Required Behavior*:
1. **Free For All Post-Match Screen**: Celebrates individual pilot podium standings (`👑 1ST`, `🥈 2ND`, `🥉 3RD`).
2. **Team Match Post-Match Screen**: Celebrates winning Wing with dual team rosters, team score progress, and Wing MVPs.
3. Protected 5-second review duration followed by a blinking "PRESS ANY KEY TO CONTINUE" prompt to advance to the next round.

*Implementation Plan*:
- [x] **FFA Post-Match Scoring Board (`arena_level.tscn`, `arena_level.gd`)**:
  - **Podium Celebration**: Top 3 pilots showcased on visual podium pedestals with avatars, callsigns, and trophy icons (`👑 1ST PLACE`, `🥈 2ND PLACE`, `🥉 3RD PLACE`).
  - **Points vs Goal Banner**: `[ ACE ACHIEVED 25/25 GOAL • COMBAT COMPLETE ]`.
  - **Solo Telemetry Table**:
    - Columns: `RANK` | `PILOT` | `POINTS (18/25)` | `KILLS` | `DEATHS` | `K/D` | `CARRIER TIME` | `STATUS`.
  - **Match Accolades**: "Deadliest Ace" (Most Kills), "Flag Dominator" (Longest Hold).
- [x] **Team Match Post-Match Scoring Board (`arena_level.tscn`, `arena_level.gd`)**:
  - **Wing Victory Banner**: `🔴 RED WING VICTORIOUS!` or `🔵 BLUE WING VICTORIOUS!` with team crests.
  - **Dual Team Comparison**:
    - Top Table: `RED WING SQUADRON` (Total Team Score: `18/25`, Pilot breakdown).
    - Bottom Table: `BLUE WING SQUADRON` (Total Team Score: `14/25`, Pilot breakdown).
  - **Wing MVP Awards**: "Top Gun" (Kill Leader), "Flag Carrier MVP".
- [x] **5-Second Protected Debrief Review & Blinking Prompt Flow**:
  1. **Phase 1: Victory Fanfare (0.0s – 1.0s)**:
     - Combat freezes, lasers despawn, winner celebration banner animates in.
  2. **Phase 2: Protected Debrief (1.0s – 6.0s / 5s Duration)**:
     - Post-match scoreboard displays with full stats and series standings.
     - Header displays: `ROUND 1 COMPLETE • PLAYLIST: CHAOS GAUNTLET (ROUND 1 OF 4)`.
     - Subtitle countdown: `REVIEWING ENGAGEMENT TELEMETRY (5s ... 4s ... 1s)`.
     - All user inputs are locked during these 5 seconds to ensure stats are visible.
  3. **Phase 3: Interactive Blinking Prompt (After 5 Seconds)**:
     - Subtitle switches to blinking prompt: `✨ PRESS ANY KEY TO CONTINUE ✨`.
     - Looping pulse animation: `create_tween().tween_property(prompt_label, "modulate:a", 0.25, 0.45)...`.
     - Awaits input from any connected player.
  4. **Phase 4: Round Progression vs. Staging Dock Return**:
     - When any key is pressed:
       - **If more rounds exist in playlist**:
         - Host triggers `MultiplayerManager.advance_to_next_round()`.
         - Arena level reloads the next round's mode, sector, and rules.
         - 3-second pre-match countdown initiates (`3 -> 2 -> 1 -> ENGAGE!`).
       - **If final round completed**:
         - Final Tournament Winner crowned!
         - Host triggers `MultiplayerManager.request_return_to_lobby()`.
         - All peers return to `lobby_room.tscn` with room session intact.

---

## 📅 Step-by-Step Execution Sequence

1. **Step 1: Display & Viewport Stabilization** (✅ **COMPLETED**)
   - `project.godot` stretch aspect set to `"keep"`.
   - `lobby_room.tscn` margins and button widths adjusted for safe edge clearance.
2. **Step 2: Decouple Random Mode Selection** (✅ **COMPLETED**)
   - `CardRandomMode` decoupled from match auto-start; match launches only on `PLAY ▶`.
3. **Step 3: Match Category Segmentation (`| Free for all Match | Team Match |`)** (✅ **COMPLETED**)
   - Add segmented category toggle in `lobby_room.tscn` & `lobby_room.gd`.
   - Implement category mode filtering and dedicated FFA / Team player roster layouts.
4. **Step 4: Mode-Specific Arena Setups & BombSquad In-Game Scoring HUD** (✅ **COMPLETED**)
   - Build BombSquad-style top-left HUD scoring system (`18/25` format with horizontal inbox progress fill).
   - Implement FFA Deathmatch, Keep The Flag ("Chosen One"), and Swarm Survival rules alongside Team Battle.
5. **Step 5: Valorant-Style In-Game TAB Scoreboard** (✅ **COMPLETED**)
   - `TabScoreboardModal` implemented and validated for FFA, Team Battle, Keep The Flag, and Co-op Swarm.
6. **Step 6: BombSquad-Inspired Custom Playlist Builder** (✅ **COMPLETED**)
   - Implement separate FFA and Team custom playlist engines with JSON persistence.
   - Build Playlist Manager & Editor modals in `lobby_room.tscn`.
7. **Step 7: Dedicated After-Game Scoring Boards & 5-Second Debrief Flow**
   - Build separate FFA Podium screen and Team Wing Victory screen.
   - Implement 5-second protected timer and blinking `PRESS ANY KEY TO CONTINUE` prompt with round advancement.
8. **Step 8: Full Engine Integration & Automated Testing**
   - Execute comprehensive headless test suite in `scratch_test_runner.gd` validating all categories, modes, scoring HUDs, custom playlists, and multi-round transitions.

