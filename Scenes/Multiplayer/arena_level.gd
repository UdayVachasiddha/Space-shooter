extends Node2D

const PLAYER_SCENE = preload("res://Scenes/Multiplayer/multiplayer_player.tscn")
const FLAG_SCENE = preload("res://Scenes/Multiplayer/flag_beacon.tscn")
const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

@onready var space_background: Node2D = get_node_or_null("SpaceBackground")
@onready var arena_bg: ColorRect = get_node_or_null("ArenaBackground")
@onready var players_container: Node2D = $PlayersContainer
@onready var projectiles_container: Node2D = $ProjectilesContainer

# HUD Nodes
@onready var red_time_label: Label = $HUD/TopBar/TimersHBox/RedBox/RedTimeLabel
@onready var red_progress: ProgressBar = $HUD/TopBar/TimersHBox/RedBox/RedProgressBar
@onready var blue_time_label: Label = $HUD/TopBar/TimersHBox/BlueBox/BlueTimeLabel
@onready var blue_progress: ProgressBar = $HUD/TopBar/TimersHBox/BlueBox/BlueProgressBar
@onready var flag_status_label: Label = $HUD/TopBar/TimersHBox/CenterBox/FlagStatusLabel
@onready var ceasefire_banner: Label = $HUD/CeasefireBanner

# Feed & Comms
@onready var feed_label: Label = $HUD/BottomFeed/FeedBox/FeedLabel
@onready var emote_bar: HBoxContainer = $HUD/EmoteBar

# Victory Modal
@onready var victory_modal: ColorRect = $HUD/VictoryModal
@onready var victory_title: Label = $HUD/VictoryModal/Panel/VBox/TitleLabel
@onready var victory_stats_label: RichTextLabel = $HUD/VictoryModal/Panel/VBox/StatsLabel
@onready var victory_prompt_label: Label = get_node_or_null("HUD/VictoryModal/Panel/VBox/PromptLabel")
@onready var return_lobby_btn: Button = $HUD/VictoryModal/Panel/VBox/BtnRow/ReturnLobbyBtn
@onready var return_menu_btn: Button = $HUD/VictoryModal/Panel/VBox/BtnRow/ReturnMenuBtn

var debrief_timer: float = -1.0
var debrief_can_advance: bool = false
var debrief_pulse_tween: Tween = null

# Escape / Pause Modal
@onready var escape_modal: ColorRect = $HUD/EscapeModal
@onready var escape_title: Label = $HUD/EscapeModal/Panel/VBox/TitleLabel
@onready var resume_btn: Button = $HUD/EscapeModal/Panel/VBox/ResumeBtn
@onready var leave_btn: Button = $HUD/EscapeModal/Panel/VBox/LeaveBtn
@onready var volume_slider: HSlider = $HUD/EscapeModal/Panel/VBox/VolumeRow/VolumeSlider
@onready var volume_val_label: Label = $HUD/EscapeModal/Panel/VBox/VolumeRow/VolValue

# BombSquad Top-Left Live HUD & Timer
@onready var bomb_squad_hud: VBoxContainer = get_node_or_null("HUD/BombSquadScoreHUD")
@onready var mode_header_label: Label = get_node_or_null("HUD/BombSquadScoreHUD/ModeHeaderLabel")
@onready var score_bars_vbox: VBoxContainer = get_node_or_null("HUD/BombSquadScoreHUD/ScoreBarsVBox")
@onready var match_timer_label: Label = get_node_or_null("HUD/MatchTimerContainer/MatchTimerLabel")

const PILOT_COLORS: Array[Color] = [
	Color(0.85, 0.35, 0.85), # Magenta / Purple
	Color(0.25, 0.85, 0.95), # Cyan
	Color(1.0, 0.82, 0.25),  # Gold / Yellow
	Color(0.3, 0.95, 0.5),   # Lime / Green
	Color(0.98, 0.55, 0.2),  # Orange
	Color(0.98, 0.4, 0.55)   # Pink / Rose
]

var match_duration_seconds: float = 1200.0
var match_elapsed_seconds: float = 0.0
var bombsquad_update_timer: float = 0.0

# Tab Scoreboard Overlay
@onready var tab_scoreboard_modal: ColorRect = get_node_or_null("HUD/TabScoreboardModal")
@onready var tab_title_label: Label = get_node_or_null("HUD/TabScoreboardModal/Panel/Margin/VBox/HeaderBox/TitleLabel")
@onready var tab_sector_label: Label = get_node_or_null("HUD/TabScoreboardModal/Panel/Margin/VBox/HeaderBox/SectorLabel")
@onready var tab_content_vbox: VBoxContainer = get_node_or_null("HUD/TabScoreboardModal/Panel/Margin/VBox/ScoreboardScroll/ContentVBox")

var tab_update_timer: float = 0.0
var max_hold_target: float = 40.0
var flag_instance: Node2D = null
var foreground_debris_list: Array[Sprite2D] = []

var powerup_spawn_timer: float = 10.0

func _ready():
	_setup_fonts()
	_apply_sector_atmosphere()
	_spawn_arena_entities()
	
	victory_modal.visible = false
	if tab_scoreboard_modal:
		tab_scoreboard_modal.visible = false
	return_lobby_btn.pressed.connect(_on_return_to_lobby_pressed)
	return_menu_btn.pressed.connect(_on_return_to_menu_pressed)
	
	# Setup Escape Modal
	if escape_modal:
		escape_modal.visible = false
		if resume_btn:
			resume_btn.pressed.connect(_on_resume_pressed)
		if leave_btn:
			leave_btn.pressed.connect(_on_leave_pressed)
		if volume_slider:
			volume_slider.value = Global.master_volume * 100.0
			if volume_val_label:
				volume_val_label.text = str(int(volume_slider.value)) + "%"
			volume_slider.value_changed.connect(_on_volume_changed)
	
	# Capture mouse pointer (hidden & locked to window like in 3D games)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Connect emote buttons
	for child in emote_bar.get_children():
		if child is Button:
			var emote_id = child.get_meta("emote_id", "")
			if not emote_id.is_empty():
				child.pressed.connect(func(): MultiplayerManager.send_emote(emote_id))
	
	# Connect multiplayer signals
	MultiplayerManager.team_hold_time_updated.connect(_on_hold_time_updated)
	MultiplayerManager.flag_status_changed.connect(_on_flag_status_changed)
	MultiplayerManager.ceasefire_status_changed.connect(_on_ceasefire_status_changed)
	MultiplayerManager.event_feed_posted.connect(_post_feed_message)
	MultiplayerManager.match_ended.connect(_on_match_ended)
	MultiplayerManager.server_disconnected.connect(_on_server_disconnected)
	MultiplayerManager.player_eliminated.connect(func(_v, _k): _render_bombsquad_score_hud())
	MultiplayerManager.player_score_updated.connect(func(_p, _s): _render_bombsquad_score_hud())
	
	max_hold_target = float(MultiplayerManager.match_settings.get("flag_hold_time", 40))
	match_duration_seconds = float(MultiplayerManager.match_settings.get("gameplay_time", 20)) * 60.0
	match_elapsed_seconds = 0.0
	red_progress.max_value = max_hold_target
	blue_progress.max_value = max_hold_target
	_update_timer_display("red", max_hold_target)
	_on_ceasefire_status_changed(MultiplayerManager.is_ceasefire_active)
	_render_bombsquad_score_hud()
	_start_prematch_countdown()

func _start_prematch_countdown():
	var overlay = get_node_or_null("HUD/CountdownOverlay")
	if not overlay:
		MultiplayerManager.is_countdown_active = false
		return
	
	var mode_key = MultiplayerManager.match_settings.get("game_mode", "keep_the_flag")
	var cat = MultiplayerManager.match_settings.get("match_category", "ffa")
	var mode_title = MultiplayerManager.get_mode_display_name(mode_key, cat)
	var sec_num = MultiplayerManager.match_settings.get("sector", 4)
	
	var mode_lbl = overlay.get_node_or_null("CenterBox/ModeName")
	var sec_lbl = overlay.get_node_or_null("CenterBox/SectorSubtitle")
	var count_lbl = overlay.get_node_or_null("CenterBox/CountdownNumber")
	
	if mode_lbl: mode_lbl.text = mode_title
	if sec_lbl:
		if MultiplayerManager.is_playlist_active:
			var p_name = MultiplayerManager.active_playlist_data.get("name", "CUSTOM PLAYLIST").to_upper()
			var r_idx = MultiplayerManager.current_round_index + 1
			var total_r = MultiplayerManager.active_playlist_data.get("rounds", []).size()
			sec_lbl.text = "%s • ROUND %d/%d (SECTOR %d)" % [p_name, r_idx, total_r, sec_num]
		else:
			sec_lbl.text = "COMBAT SECTOR %d • TACTICAL ENGAGEMENT" % sec_num
	
	overlay.visible = true
	MultiplayerManager.is_countdown_active = true
	
	if count_lbl:
		count_lbl.text = "3"
		await get_tree().create_timer(1.0).timeout
		if not is_inside_tree(): return
		count_lbl.text = "2"
		await get_tree().create_timer(1.0).timeout
		if not is_inside_tree(): return
		count_lbl.text = "1"
		await get_tree().create_timer(1.0).timeout
		if not is_inside_tree(): return
		count_lbl.text = "ENGAGE!"
		count_lbl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.5))
		MultiplayerManager.is_countdown_active = false
		await get_tree().create_timer(0.6).timeout
		if not is_inside_tree(): return
		overlay.visible = false
	else:
		MultiplayerManager.is_countdown_active = false
		overlay.visible = false

func _setup_fonts():
	if UI_FONT:
		victory_title.add_theme_font_override("font", UI_FONT)
		victory_title.add_theme_font_size_override("font_size", 28)
		if escape_title:
			escape_title.add_theme_font_override("font", UI_FONT)
		if resume_btn:
			resume_btn.add_theme_font_override("font", UI_FONT)
		if leave_btn:
			leave_btn.add_theme_font_override("font", UI_FONT)
		if tab_title_label:
			tab_title_label.add_theme_font_override("font", UI_FONT)
			tab_title_label.add_theme_font_size_override("font_size", 16)
		if tab_sector_label:
			tab_sector_label.add_theme_font_override("font", UI_FONT)
			tab_sector_label.add_theme_font_size_override("font_size", 13)
		if mode_header_label:
			mode_header_label.add_theme_font_override("font", UI_FONT)
			mode_header_label.add_theme_font_size_override("font_size", 14)
		if match_timer_label:
			match_timer_label.add_theme_font_override("font", UI_FONT)
			match_timer_label.add_theme_font_size_override("font_size", 13)

func _apply_sector_atmosphere():
	var sec = MultiplayerManager.match_settings.get("sector", 1)
	if space_background and space_background.has_method("apply_sector_visuals"):
		space_background.apply_sector_visuals(sec)
	elif arena_bg:
		match sec:
			1: arena_bg.color = Color(0.04, 0.03, 0.10)
			2: arena_bg.color = Color(0.02, 0.08, 0.12)
			3: arena_bg.color = Color(0.10, 0.04, 0.02)
			4: arena_bg.color = Color(0.01, 0.01, 0.03)
			_: arena_bg.color = Color(0.03, 0.05, 0.10)
			
	if sec in [7, 8]:
		_spawn_foreground_debris(sec)
	else:
		for c in foreground_debris_list:
			if is_instance_valid(c): c.queue_free()
		foreground_debris_list.clear()

func _spawn_foreground_debris(sec: int) -> void:
	for c in foreground_debris_list:
		if is_instance_valid(c): c.queue_free()
	foreground_debris_list.clear()
	
	var rng = RandomNumberGenerator.new()
	var sides = [-1.0, 1.0]
	for i in range(2):
		var fg = Sprite2D.new()
		fg.name = "ArenaForegroundDebris_%d" % i
		var tex_idx = rng.randi_range(1, 4)
		fg.texture = load("res://Graphics/PNG/Meteors/%d.png" % tex_idx)
		
		var sc = randf_range(2.4, 3.8)
		fg.scale = Vector2(sc, sc)
		fg.z_index = 25 # in front of ships & lasers
		
		var side = sides[i]
		var px = 640.0 + side * randf_range(520.0, 680.0)
		var py = randf_range(540.0, 720.0)
		fg.global_position = Vector2(px, py)
		fg.modulate = Color(0.65, 0.6, 0.68, 0.9)
		
		var shader_res = load("res://Scenes/Endless/asteroid_25d.gdshader")
		if shader_res:
			var mat = ShaderMaterial.new()
			mat.shader = shader_res
			mat.set_shader_parameter("depth_haze", 0.0)
			if sec == 8:
				mat.set_shader_parameter("rim_glow_color", Color(0.85, 0.3, 1.0, 1.0))
			else:
				mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
			fg.material = mat
		add_child(fg)
		foreground_debris_list.append(fg)

func _spawn_arena_entities():
	for c in players_container.get_children():
		c.queue_free()
	
	var cat = MultiplayerManager.match_settings.get("match_category", "ffa")
	var mode_key = MultiplayerManager.match_settings.get("game_mode", "")
	
	if cat == "ffa":
		var pids = []
		for pid in MultiplayerManager.players.keys():
			if MultiplayerManager.players[pid].get("team", "") != "spectator":
				pids.append(pid)
		
		for i in range(pids.size()):
			var pid = pids[i]
			var p_info = MultiplayerManager.players[pid]
			var p_inst = PLAYER_SCENE.instantiate()
			p_inst.setup(pid, p_info)
			players_container.add_child(p_inst)
			
			var angle = i * (TAU / max(1, pids.size()))
			var spawn_pos = Vector2(640, 360) + Vector2(460, 0).rotated(angle)
			p_inst.position = spawn_pos
			p_inst.rotation = (Vector2(640, 360) - spawn_pos).angle() + PI / 2.0
		
		# In FFA, only Keep The Flag ("Chosen One") spawns the flag in center! Deathmatch does NOT!
		if mode_key == "keep_the_flag":
			flag_instance = FLAG_SCENE.instantiate()
			add_child(flag_instance)
	else:
		var red_idx = 0
		var blue_idx = 0
		
		for pid in MultiplayerManager.players.keys():
			var p_info = MultiplayerManager.players[pid]
			var p_team = p_info.get("team", "spectator")
			if p_team == "spectator":
				continue
			
			var p_inst = PLAYER_SCENE.instantiate()
			p_inst.setup(pid, p_info)
			players_container.add_child(p_inst)
			
			if p_team == "red":
				var y_pos = 200.0 + (red_idx * 160.0)
				p_inst.position = Vector2(160.0, y_pos)
				p_inst.rotation = PI / 2.0
				red_idx += 1
			else:
				var y_pos = 200.0 + (blue_idx * 160.0)
				p_inst.position = Vector2(1120.0, y_pos)
				p_inst.rotation = -PI / 2.0
				blue_idx += 1
		
		# Spawn Quantum Flag if in Keep The Flag mode
		if mode_key == "keep_the_flag":
			flag_instance = FLAG_SCENE.instantiate()
			add_child(flag_instance)

func _on_hold_time_updated(team: String, remaining_time: float):
	_update_timer_display(team, remaining_time)
	_update_bombsquad_hold_bars()

func _update_bombsquad_hold_bars():
	var mode_key = MultiplayerManager.match_settings.get("game_mode", "")
	if mode_key != "keep_the_flag" or not score_bars_vbox:
		return
	var cat = MultiplayerManager.match_settings.get("match_category", "ffa")
	if cat != "ffa":
		var bars = score_bars_vbox.get_children()
		if bars.size() >= 2:
			var target_goal = int(max_hold_target)
			var red_score = int(maxf(0.0, max_hold_target - MultiplayerManager.team_remaining_hold.get("red", max_hold_target)))
			var blue_score = int(maxf(0.0, max_hold_target - MultiplayerManager.team_remaining_hold.get("blue", max_hold_target)))
			_update_bar_score(bars[0], red_score, target_goal)
			_update_bar_score(bars[1], blue_score, target_goal)

func _update_bar_score(panel: Node, current: int, goal: int):
	if not panel or not is_instance_valid(panel):
		return
	var pbar: ProgressBar = panel.get_node_or_null("ProgressBar")
	if pbar:
		pbar.value = float(current)
	var lbl: Label = panel.get_node_or_null("Margin/HBox/ScoreLabel")
	if lbl:
		lbl.text = "%d/%d" % [current, goal]

func _update_timer_display(team: String, remaining_time: float):
	var text_val = "%04.1fs" % remaining_time
	if team == "red":
		red_time_label.text = "🔴 RED WING: %s" % text_val
		red_progress.value = max_hold_target - remaining_time
	else:
		blue_time_label.text = "🔵 BLUE WING: %s" % text_val
		blue_progress.value = max_hold_target - remaining_time

func _on_flag_status_changed(data: Dictionary):
	var st = data.get("state", "neutral_center")
	match st:
		"neutral_center":
			flag_status_label.text = "🏳️ QUANTUM FLAG NEUTRAL AT CENTER"
			flag_status_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
		"carried":
			var carrier_pid = data.get("carrier_peer", 0)
			var carrier_team = data.get("team", "red")
			var p_name = MultiplayerManager.players.get(carrier_pid, {}).get("callsign", "Pilot")
			flag_status_label.text = "🚩 %s HOLDING FLAG (-15%% THRUST)" % p_name.to_upper()
			if carrier_team == "red":
				flag_status_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
			else:
				flag_status_label.add_theme_color_override("font_color", Color(0.35, 0.7, 1.0))
		"dropped":
			flag_status_label.text = "⚠️ FLAG DISLODGED IN ARENA - RE-SCOOP!"
			flag_status_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))

func _on_ceasefire_status_changed(is_active: bool):
	if is_active:
		ceasefire_banner.text = "⚠️ CEASEFIRE ACTIVE: ENTER CENTRAL RING TO ENGAGE TARGETS"
		ceasefire_banner.visible = true
	else:
		ceasefire_banner.text = "⚔️ CEASEFIRE TERMINATED! ENGAGE ALL ENEMY FIGHTERS!"
		ceasefire_banner.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
		# Fade banner after 4 seconds
		var tween = create_tween()
		tween.tween_interval(3.0)
		tween.tween_property(ceasefire_banner, "modulate:a", 0.0, 1.0)
		tween.tween_callback(func(): ceasefire_banner.visible = false)

func _post_feed_message(msg: String, col_hex: String):
	feed_label.text = msg
	feed_label.add_theme_color_override("font_color", Color.from_string(col_hex, Color.WHITE))

var illusion_trigger_timer: float = 10.0
var illusion_meteor_timer: float = 2.0

func _process(delta: float):
	if not MultiplayerManager.is_countdown_active and MultiplayerManager.is_match_running:
		match_elapsed_seconds += delta
		if match_timer_label:
			var remaining = maxf(0.0, match_duration_seconds - match_elapsed_seconds)
			var mins = int(remaining) / 60
			var secs = int(remaining) % 60
			match_timer_label.text = "%dm %02ds" % [mins, secs]
			
		# --- ILLUSION NEXUS: host-authoritative mechanics (Sectors 7 & 8 only) ---
		if multiplayer.is_server():
			var sec = MultiplayerManager.match_settings.get("sector", 1)

			# Mechanic A: Fake Spaceship — Sectors 7 AND 8
			if sec == 7 or sec == 8:
				illusion_trigger_timer -= delta
				if illusion_trigger_timer <= 0.0:
					illusion_trigger_timer = randf_range(15.0, 25.0)
					for c in players_container.get_children():
						if c.has_method("rpc"):
							c.rpc("rpc_trigger_illusion", 6.0)
						if c.has_method("trigger_illusion"):
							c.trigger_illusion(6.0)

			# Mechanic B: Z-Depth Meteors — Sector 7 ONLY
			if sec == 7:
				illusion_meteor_timer -= delta
				if illusion_meteor_timer <= 0.0:
					illusion_meteor_timer = randf_range(1.5, 3.5)
					var spawn_pos = Vector2(
						randf_range(0.15, 0.85) * 1280.0,
						randf_range(0.15, 0.85) * 720.0
					)
					rpc("rpc_spawn_z_depth_meteor", spawn_pos)
					_spawn_z_depth_meteor(spawn_pos)

			# Multiplayer Powerup Spawner
			powerup_spawn_timer -= delta
			if powerup_spawn_timer <= 0.0:
				powerup_spawn_timer = 10.0
				
				var left_corners = [Vector2(100, 100), Vector2(100, 620)]
				var right_corners = [Vector2(1180, 100), Vector2(1180, 620)]
				
				# Spawn Left Powerup
				var pos_left = left_corners[randi() % 2]
				pos_left.x += randf_range(-30, 30)
				pos_left.y += randf_range(-30, 30)
				var pt_left = [1, 3][randi() % 2] # HEALTH or RAPID
				rpc("rpc_spawn_powerup", pt_left, pos_left)
				_spawn_powerup(pt_left, pos_left)
				
				# Spawn Right Powerup
				var pos_right = right_corners[randi() % 2]
				pos_right.x += randf_range(-30, 30)
				pos_right.y += randf_range(-30, 30)
				var pt_right = [1, 3][randi() % 2] # HEALTH or RAPID
				rpc("rpc_spawn_powerup", pt_right, pos_right)
				_spawn_powerup(pt_right, pos_right)

	
	# Protected debrief countdown & blinking prompt
	if debrief_timer > 0.0:
		debrief_timer -= delta
		if victory_prompt_label:
			victory_prompt_label.text = "REVIEWING ENGAGEMENT TELEMETRY (%ds)" % int(ceil(debrief_timer))
		if debrief_timer <= 0.0:
			debrief_can_advance = true
			if return_lobby_btn:
				return_lobby_btn.disabled = false
			if victory_prompt_label:
				victory_prompt_label.text = "✨ PRESS ANY KEY OR CLICK TO CONTINUE ✨"
				victory_prompt_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.6))
				if debrief_pulse_tween and debrief_pulse_tween.is_valid():
					debrief_pulse_tween.kill()
				debrief_pulse_tween = create_tween().set_loops()
				debrief_pulse_tween.tween_property(victory_prompt_label, "modulate:a", 0.35, 0.45)
				debrief_pulse_tween.tween_property(victory_prompt_label, "modulate:a", 1.0, 0.45)
	
	bombsquad_update_timer += delta
	if bombsquad_update_timer >= 0.12:
		bombsquad_update_timer = 0.0
		_render_bombsquad_score_hud()
	
	if tab_scoreboard_modal and tab_scoreboard_modal.visible:
		if not Input.is_key_pressed(KEY_TAB):
			_set_tab_scoreboard_visible(false)
			return
		
		tab_update_timer += delta
		if tab_update_timer >= 0.25:
			tab_update_timer = 0.0
			_render_tab_scoreboard()
			
	# Foreground Debris Parallax
	if not foreground_debris_list.is_empty():
		var p_vel = Vector2.ZERO
		var my_pid = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 1
		for c in players_container.get_children():
			if "peer_id" in c and c.peer_id == my_pid:
				p_vel = c.velocity
				break
		for fg in foreground_debris_list:
			if is_instance_valid(fg):
				fg.rotation += delta * 0.12
				fg.position -= p_vel * delta * 0.04
				fg.position.y = clampf(fg.position.y, 480.0, 750.0)

@rpc("authority", "call_remote", "reliable")
func rpc_spawn_powerup(type_idx: int, pos: Vector2):
	_spawn_powerup(type_idx, pos)

func _spawn_powerup(type_idx: int, pos: Vector2):
	var powerup_scenes = [
		preload("res://Scenes/powerup.tscn"),
		preload("res://Scenes/health_powerup.tscn"), 
		preload("res://Scenes/bomb_powerup.tscn"),
		preload("res://Scenes/rapid_powerup.tscn"),
		preload("res://Scenes/spread_powerup.tscn")
	]
	if type_idx >= 0 and type_idx < powerup_scenes.size():
		var p_inst = powerup_scenes[type_idx].instantiate()
		p_inst.global_position = pos
		if p_inst.get("speed") != null:
			p_inst.speed = 0.0
		add_child(p_inst)

@rpc("any_peer", "call_remote", "reliable")
func rpc_spawn_z_depth_meteor(target_pos: Vector2):
	_spawn_z_depth_meteor(target_pos)

func _spawn_z_depth_meteor(target_pos: Vector2):
	var sprite = Sprite2D.new()
	var rng = RandomNumberGenerator.new()
	sprite.texture = load("res://Graphics/PNG/Meteors/%d.png" % rng.randi_range(1, 4))
	sprite.global_position = target_pos
	sprite.scale = Vector2(0.1, 0.1)
	sprite.z_index = -8
	sprite.modulate = Color(0.65, 0.85, 1.0, 0.4)
	
	var shader_res = load("res://Scenes/Endless/asteroid_25d.gdshader")
	if shader_res:
		var mat = ShaderMaterial.new()
		mat.shader = shader_res
		mat.set_shader_parameter("depth_haze", 0.6)
		mat.set_shader_parameter("rim_glow_color", Color(0.1, 0.85, 1.0, 1.0))
		sprite.material = mat
		
	var area = Area2D.new()
	area.add_to_group("meteors")
	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 40.0
	col.shape = shape
	col.disabled = true
	area.add_child(col)
	sprite.add_child(area)
	add_child(sprite)
	
	var shadow = Sprite2D.new()
	shadow.texture = sprite.texture
	shadow.modulate = Color(0.01, 0.01, 0.04, 0.35)
	shadow.position = Vector2(-16.0, 24.0)
	shadow.scale = Vector2(0.88, 0.88)
	shadow.z_index = -1
	sprite.add_child(shadow)
	
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(sprite, "scale", Vector2(1.2, 1.2), 2.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(sprite, "modulate:a", 1.0, 2.0)
	if sprite.material is ShaderMaterial:
		tw.tween_method(func(v: float): sprite.material.set_shader_parameter("depth_haze", v), 0.6, 0.0, 2.5)
	
	var tw2 = create_tween()
	tw2.tween_interval(2.0)
	tw2.tween_callback(func():
		col.disabled = false
		sprite.z_index = 10
	)
	tw2.tween_interval(0.5)
	tw2.tween_callback(func():
		col.disabled = true
	)
	tw2.tween_property(sprite, "scale", Vector2(3.6, 3.6), 1.0)
	tw2.parallel().tween_property(sprite, "modulate:a", 0.0, 1.0)
	tw2.tween_callback(sprite.queue_free)

func _render_bombsquad_score_hud():
	if not score_bars_vbox:
		return
	
	var mode_key = MultiplayerManager.match_settings.get("game_mode", "keep_the_flag")
	var cat = MultiplayerManager.match_settings.get("match_category", "ffa")
	
	if mode_header_label:
		if MultiplayerManager.is_playlist_active:
			var r_idx = MultiplayerManager.current_round_index + 1
			var total_r = MultiplayerManager.active_playlist_data.get("rounds", []).size()
			mode_header_label.text = "[R%d/%d] %s" % [r_idx, total_r, MultiplayerManager.get_mode_display_name(mode_key, cat)]
		else:
			mode_header_label.text = MultiplayerManager.get_mode_display_name(mode_key, cat)
	
	for c in score_bars_vbox.get_children():
		score_bars_vbox.remove_child(c)
		c.queue_free()
	
	if cat == "ffa":
		var target_goal = 25
		if mode_key == "deathmatch":
			target_goal = int(MultiplayerManager.match_settings.get("ffa_target_kills", 25))
		elif mode_key == "keep_the_flag":
			target_goal = int(MultiplayerManager.match_settings.get("flag_target_points", 25))
		
		var pids = []
		for pid in MultiplayerManager.players.keys():
			if MultiplayerManager.players[pid].get("team", "") != "spectator":
				pids.append(pid)
		
		# Sort pilots by live score descending
		pids.sort_custom(func(a, b):
			var sa = MultiplayerManager.players[a].get("score", 0)
			var sb = MultiplayerManager.players[b].get("score", 0)
			if sa != sb:
				return sa > sb
			return MultiplayerManager.players[a].get("kills", 0) > MultiplayerManager.players[b].get("kills", 0)
		)
		
		for i in range(pids.size()):
			var pid = pids[i]
			var p_info = MultiplayerManager.players[pid]
			var callsign = p_info.get("callsign", "Pilot")
			var score_val = p_info.get("score", 0)
			var col = PILOT_COLORS[i % PILOT_COLORS.size()]
			score_bars_vbox.add_child(_create_bombsquad_bar(callsign, col, score_val, target_goal))
	else:
		# Team Match: Red Wing vs Blue Wing
		var target_goal = 25
		var red_score = 0
		var blue_score = 0
		
		if mode_key == "team_battle":
			target_goal = int(MultiplayerManager.match_settings.get("team_target_kills", 25))
			red_score = MultiplayerManager.get_team_total_kills("red")
			blue_score = MultiplayerManager.get_team_total_kills("blue")
		elif mode_key == "keep_the_flag":
			target_goal = int(max_hold_target)
			red_score = int(maxf(0.0, max_hold_target - MultiplayerManager.team_remaining_hold.get("red", max_hold_target)))
			blue_score = int(maxf(0.0, max_hold_target - MultiplayerManager.team_remaining_hold.get("blue", max_hold_target)))
		else:
			target_goal = int(MultiplayerManager.match_settings.get("team_target_kills", 25))
			red_score = MultiplayerManager.get_team_total_kills("red")
			blue_score = MultiplayerManager.get_team_total_kills("blue")
		
		score_bars_vbox.add_child(_create_bombsquad_bar("RED WING", Color(0.95, 0.25, 0.25), red_score, target_goal))
		score_bars_vbox.add_child(_create_bombsquad_bar("BLUE WING", Color(0.25, 0.6, 1.0), blue_score, target_goal))

func _create_bombsquad_bar(label_text: String, col: Color, current: int, goal: int) -> PanelContainer:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(195, 24)
	
	var sb_bg = StyleBoxFlat.new()
	sb_bg.bg_color = Color(col.r * 0.12, col.g * 0.12, col.b * 0.12, 0.88)
	sb_bg.border_color = Color(col.r, col.g, col.b, 0.55)
	sb_bg.set_border_width_all(1)
	sb_bg.corner_radius_top_left = 4
	sb_bg.corner_radius_top_right = 4
	sb_bg.corner_radius_bottom_left = 4
	sb_bg.corner_radius_bottom_right = 4
	panel.add_theme_stylebox_override("panel", sb_bg)
	
	# Horizontal progress bar inside
	var pbar = ProgressBar.new()
	pbar.name = "ProgressBar"
	pbar.show_percentage = false
	pbar.anchor_right = 1.0
	pbar.anchor_bottom = 1.0
	pbar.max_value = maxf(1.0, float(goal))
	pbar.value = float(current)
	
	var pbar_bg = StyleBoxFlat.new()
	pbar_bg.bg_color = Color(0, 0, 0, 0)
	var pbar_fill = StyleBoxFlat.new()
	pbar_fill.bg_color = Color(col.r, col.g, col.b, 0.72)
	pbar_fill.corner_radius_top_left = 3
	pbar_fill.corner_radius_bottom_left = 3
	if current >= goal:
		pbar_fill.corner_radius_top_right = 3
		pbar_fill.corner_radius_bottom_right = 3
	pbar.add_theme_stylebox_override("background", pbar_bg)
	pbar.add_theme_stylebox_override("fill", pbar_fill)
	panel.add_child(pbar)
	
	var margin = MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 2)
	margin.add_theme_constant_override("margin_bottom", 2)
	panel.add_child(margin)
	
	var hbox = HBoxContainer.new()
	hbox.name = "HBox"
	margin.add_child(hbox)
	
	var name_lbl = Label.new()
	name_lbl.name = "NameLabel"
	name_lbl.text = label_text
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.add_theme_color_override("font_color", col)
	name_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	name_lbl.add_theme_constant_override("shadow_offset_x", 1)
	name_lbl.add_theme_constant_override("shadow_offset_y", 1)
	name_lbl.add_theme_font_size_override("font_size", 11)
	if UI_FONT:
		name_lbl.add_theme_font_override("font", UI_FONT)
	hbox.add_child(name_lbl)
	
	var score_lbl = Label.new()
	score_lbl.name = "ScoreLabel"
	score_lbl.text = "%d/%d" % [current, goal]
	score_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.5) if current >= goal else Color.WHITE)
	score_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	score_lbl.add_theme_constant_override("shadow_offset_x", 1)
	score_lbl.add_theme_constant_override("shadow_offset_y", 1)
	score_lbl.add_theme_font_size_override("font_size", 11)
	if UI_FONT:
		score_lbl.add_theme_font_override("font", UI_FONT)
	hbox.add_child(score_lbl)
	
	return panel

func _unhandled_input(event: InputEvent):
	if victory_modal and victory_modal.visible:
		if debrief_can_advance:
			if (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed):
				_on_return_to_lobby_pressed()
				get_viewport().set_input_as_handled()
		return
	
	if event is InputEventKey and event.keycode == KEY_TAB and not event.echo:
		if not (escape_modal and escape_modal.visible) and not (victory_modal and victory_modal.visible):
			_set_tab_scoreboard_visible(event.pressed)
			get_viewport().set_input_as_handled()
			return
	
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		if victory_modal and victory_modal.visible:
			return
		_toggle_escape_menu()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not (escape_modal and escape_modal.visible) and not (victory_modal and victory_modal.visible):
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _toggle_escape_menu():
	if not escape_modal:
		return
	var show_menu = not escape_modal.visible
	escape_modal.visible = show_menu
	if show_menu:
		_set_tab_scoreboard_visible(false)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _set_tab_scoreboard_visible(is_vis: bool):
	if not tab_scoreboard_modal:
		return
	if tab_scoreboard_modal.visible == is_vis:
		return
	tab_scoreboard_modal.visible = is_vis
	if is_vis:
		tab_update_timer = 0.0
		_render_tab_scoreboard()

func _render_tab_scoreboard():
	if not tab_content_vbox:
		return
	
	for child in tab_content_vbox.get_children():
		child.queue_free()
	
	var mode_key = MultiplayerManager.match_settings.get("game_mode", "keep_the_flag")
	var mode_title = MultiplayerManager.MODE_NAMES.get(mode_key, "TACTICAL ENGAGEMENT").to_upper()
	var sector_num = MultiplayerManager.match_settings.get("sector", 1)
	
	if tab_title_label:
		tab_title_label.text = "TACTICAL TELEMETRY • %s" % mode_title
	if tab_sector_label:
		tab_sector_label.text = "SECTOR %d • LIVE ENGAGEMENT" % sector_num
	
	if MultiplayerManager.players.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = "NO TELEMETRY RECORDED • STANDBY FOR SQUADRON DEPLOYMENT"
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_color_override("font_color", Color(0.6, 0.7, 0.85))
		if UI_FONT:
			empty_lbl.add_theme_font_override("font", UI_FONT)
		tab_content_vbox.add_child(empty_lbl)
		return
	
	var my_peer_id = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 1
	
	if mode_key == "deathmatch":
		_render_tab_ffa_scoreboard(my_peer_id)
	elif mode_key == "coop_survival":
		_render_tab_coop_scoreboard(my_peer_id)
	else:
		_render_tab_team_scoreboard(my_peer_id, mode_key)

func _render_tab_ffa_scoreboard(my_peer_id: int):
	var headers: Array = ["RANK", "PILOT", "VESSEL", "KILLS", "DEATHS", "K/D", "STATUS", "PING"]
	var widths: Array[int] = [70, 200, 130, 65, 65, 65, 120, 65]
	
	tab_content_vbox.add_child(_create_tab_row(headers, widths, true, false, ""))
	
	var pids = MultiplayerManager.players.keys()
	pids.sort_custom(func(a, b):
		var ka = MultiplayerManager.players[a].get("kills", 0)
		var kb = MultiplayerManager.players[b].get("kills", 0)
		if ka != kb:
			return ka > kb
		var da = MultiplayerManager.players[a].get("deaths", 0)
		var db = MultiplayerManager.players[b].get("deaths", 0)
		return da < db
	)
	
	for i in range(pids.size()):
		var pid = pids[i]
		var p = MultiplayerManager.players[pid]
		var is_local = (pid == my_peer_id)
		
		var rank_str = "#%d" % (i + 1)
		var rank_col = Color(0.8, 0.85, 0.95)
		if i == 0:
			rank_str = "👑 1ST"
			rank_col = Color(1.0, 0.85, 0.3)
		elif i == 1:
			rank_str = "🥈 2ND"
			rank_col = Color(0.9, 0.9, 0.95)
		elif i == 2:
			rank_str = "🥉 3RD"
			rank_col = Color(0.9, 0.7, 0.5)
		
		var name_str = p.get("callsign", "Pilot")
		if is_local:
			name_str += " (YOU)"
		var name_col = Color(0.35, 0.85, 1.0) if is_local else Color.WHITE
		if i == 0:
			name_col = Color(1.0, 0.9, 0.4)
		
		var ship_str = "%s [%s]" % [p.get("ship_id", "vanguard").capitalize(), p.get("skin_id", "red").to_upper()]
		var k = p.get("kills", 0)
		var d = p.get("deaths", 0)
		var kd_ratio = "%.1f" % (float(k) / float(max(1, d)))
		var st = _get_player_status_string(pid)
		var ping_str = _get_player_ping_str(pid)
		
		var row_vals = [
			{"text": rank_str, "color": rank_col},
			{"text": name_str, "color": name_col},
			ship_str,
			str(k),
			str(d),
			kd_ratio,
			st,
			ping_str
		]
		
		tab_content_vbox.add_child(_create_tab_row(row_vals, widths, false, is_local, ""))

func _render_tab_team_scoreboard(my_peer_id: int, mode_key: String):
	var is_flag_mode = (mode_key == "keep_the_flag")
	var headers: Array = []
	var widths: Array[int] = []
	if is_flag_mode:
		headers = ["PILOT", "VESSEL", "KILLS", "DEATHS", "FLAG TIME", "STATUS", "PING"]
		widths = [210, 130, 65, 65, 90, 115, 65]
	else:
		headers = ["PILOT", "VESSEL", "KILLS", "DEATHS", "K/D", "STATUS", "PING"]
		widths = [220, 140, 70, 70, 70, 120, 65]
	
	var red_pids = []
	var blue_pids = []
	var red_kills = 0
	var blue_kills = 0
	
	for pid in MultiplayerManager.players.keys():
		var p = MultiplayerManager.players[pid]
		var t = p.get("team", "unassigned")
		if t == "red":
			red_pids.append(pid)
			red_kills += p.get("kills", 0)
		elif t == "blue":
			blue_pids.append(pid)
			blue_kills += p.get("kills", 0)
	
	red_pids.sort_custom(func(a, b):
		return MultiplayerManager.players[a].get("kills", 0) > MultiplayerManager.players[b].get("kills", 0)
	)
	blue_pids.sort_custom(func(a, b):
		return MultiplayerManager.players[a].get("kills", 0) > MultiplayerManager.players[b].get("kills", 0)
	)
	
	# Red Wing Section
	var red_score_text = ""
	if is_flag_mode:
		var red_hold = MultiplayerManager.team_remaining_hold.get("red", 40.0)
		red_score_text = "HOLD: %04.1fs • %d KILLS" % [red_hold, red_kills]
	else:
		red_score_text = "TOTAL KILLS: %d" % red_kills
	
	tab_content_vbox.add_child(_render_tab_team_header("🔴 RED WING SQUADRON", red_score_text, Color(1.0, 0.4, 0.4)))
	tab_content_vbox.add_child(_create_tab_row(headers, widths, true, false, "red"))
	
	if red_pids.is_empty():
		var no_red = _create_tab_row(["NO ACTIVE RED WING PILOTS", "", "", "", "", "" if not is_flag_mode else "", ""], widths, false, false, "red")
		tab_content_vbox.add_child(no_red)
	else:
		for pid in red_pids:
			_add_tab_player_row(pid, my_peer_id, widths, is_flag_mode, "red")
	
	# Spacer between teams
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	tab_content_vbox.add_child(spacer)
	
	# Blue Wing Section
	var blue_score_text = ""
	if is_flag_mode:
		var blue_hold = MultiplayerManager.team_remaining_hold.get("blue", 40.0)
		blue_score_text = "HOLD: %04.1fs • %d KILLS" % [blue_hold, blue_kills]
	else:
		blue_score_text = "TOTAL KILLS: %d" % blue_kills
	
	tab_content_vbox.add_child(_render_tab_team_header("🔵 BLUE WING SQUADRON", blue_score_text, Color(0.4, 0.75, 1.0)))
	tab_content_vbox.add_child(_create_tab_row(headers, widths, true, false, "blue"))
	
	if blue_pids.is_empty():
		var no_blue = _create_tab_row(["NO ACTIVE BLUE WING PILOTS", "", "", "", "", "" if not is_flag_mode else "", ""], widths, false, false, "blue")
		tab_content_vbox.add_child(no_blue)
	else:
		for pid in blue_pids:
			_add_tab_player_row(pid, my_peer_id, widths, is_flag_mode, "blue")

func _add_tab_player_row(pid: int, my_peer_id: int, widths: Array[int], is_flag_mode: bool, team_name: String):
	var p = MultiplayerManager.players[pid]
	var is_local = (pid == my_peer_id)
	
	var name_str = p.get("callsign", "Pilot")
	if is_local:
		name_str += " (YOU)"
	var name_col = Color(1.0, 0.9, 0.4) if is_local else (Color(1.0, 0.6, 0.6) if team_name == "red" else Color(0.6, 0.85, 1.0))
	
	var ship_str = "%s [%s]" % [p.get("ship_id", "vanguard").capitalize(), p.get("skin_id", "red").to_upper()]
	var k = p.get("kills", 0)
	var d = p.get("deaths", 0)
	var st = _get_player_status_string(pid)
	var ping_str = _get_player_ping_str(pid)
	
	var row_vals = []
	if is_flag_mode:
		var flag_t = "%03.1fs" % p.get("flag_hold_time", 0.0)
		row_vals = [
			{"text": name_str, "color": name_col},
			ship_str,
			str(k),
			str(d),
			flag_t,
			st,
			ping_str
		]
	else:
		var kd_ratio = "%.1f" % (float(k) / float(max(1, d)))
		row_vals = [
			{"text": name_str, "color": name_col},
			ship_str,
			str(k),
			str(d),
			kd_ratio,
			st,
			ping_str
		]
	
	tab_content_vbox.add_child(_create_tab_row(row_vals, widths, false, is_local, team_name))

func _render_tab_coop_scoreboard(my_peer_id: int):
	var headers: Array = ["PILOT", "VESSEL", "KILLS", "DEATHS", "STATUS", "PING"]
	var widths: Array[int] = [230, 150, 80, 80, 130, 70]
	
	tab_content_vbox.add_child(_render_tab_team_header("🛡️ SQUADRON ALLIED WING", "CO-OP SWARM DEFENCE", Color(0.35, 0.95, 0.6)))
	tab_content_vbox.add_child(_create_tab_row(headers, widths, true, false, ""))
	
	var pids = MultiplayerManager.players.keys()
	pids.sort_custom(func(a, b):
		return MultiplayerManager.players[a].get("kills", 0) > MultiplayerManager.players[b].get("kills", 0)
	)
	
	for pid in pids:
		var p = MultiplayerManager.players[pid]
		var is_local = (pid == my_peer_id)
		var name_str = p.get("callsign", "Pilot")
		if is_local:
			name_str += " (YOU)"
		var name_col = Color(0.35, 0.85, 1.0) if is_local else Color.WHITE
		var ship_str = "%s [%s]" % [p.get("ship_id", "vanguard").capitalize(), p.get("skin_id", "red").to_upper()]
		var k = p.get("kills", 0)
		var d = p.get("deaths", 0)
		var st = _get_player_status_string(pid)
		var ping_str = _get_player_ping_str(pid)
		var row_vals = [
			{"text": name_str, "color": name_col},
			ship_str,
			str(k),
			str(d),
			st,
			ping_str
		]
		tab_content_vbox.add_child(_create_tab_row(row_vals, widths, false, is_local, ""))

func _render_tab_team_header(team_title: String, score_text: String, team_color: Color) -> PanelContainer:
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(team_color.r * 0.25, team_color.g * 0.25, team_color.b * 0.25, 0.75)
	style.border_color = team_color
	style.set_border_width_all(1)
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_right = 6
	style.corner_radius_bottom_left = 6
	panel.add_theme_stylebox_override("panel", style)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	panel.add_child(margin)
	
	var hbox = HBoxContainer.new()
	margin.add_child(hbox)
	
	var t_lbl = Label.new()
	t_lbl.text = team_title
	if UI_FONT:
		t_lbl.add_theme_font_override("font", UI_FONT)
	t_lbl.add_theme_font_size_override("font_size", 13)
	t_lbl.add_theme_color_override("font_color", team_color)
	hbox.add_child(t_lbl)
	
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)
	
	var s_lbl = Label.new()
	s_lbl.text = score_text
	if UI_FONT:
		s_lbl.add_theme_font_override("font", UI_FONT)
	s_lbl.add_theme_font_size_override("font_size", 12)
	s_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	hbox.add_child(s_lbl)
	
	return panel

func _create_tab_row(values: Array, widths: Array[int], is_header: bool = false, is_local: bool = false, row_team: String = "") -> PanelContainer:
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	
	if is_header:
		style.bg_color = Color(0.10, 0.16, 0.26, 0.85)
		style.border_width_bottom = 2
		style.border_color = Color(0.25, 0.45, 0.7, 0.9)
	elif is_local:
		if row_team == "red":
			style.bg_color = Color(0.40, 0.12, 0.16, 0.85)
			style.border_color = Color(1.0, 0.45, 0.45, 1.0)
		elif row_team == "blue":
			style.bg_color = Color(0.12, 0.28, 0.50, 0.85)
			style.border_color = Color(0.45, 0.75, 1.0, 1.0)
		else:
			style.bg_color = Color(0.14, 0.28, 0.45, 0.85)
			style.border_color = Color(0.35, 0.85, 1.0, 1.0)
		style.set_border_width_all(2)
	else:
		if row_team == "red":
			style.bg_color = Color(0.18, 0.06, 0.08, 0.55)
			style.border_color = Color(0.35, 0.12, 0.15, 0.4)
		elif row_team == "blue":
			style.bg_color = Color(0.06, 0.12, 0.22, 0.55)
			style.border_color = Color(0.15, 0.28, 0.45, 0.4)
		else:
			style.bg_color = Color(0.07, 0.10, 0.16, 0.55)
			style.border_color = Color(0.16, 0.24, 0.38, 0.35)
		style.set_border_width_all(1)
	
	panel.add_theme_stylebox_override("panel", style)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	panel.add_child(margin)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	margin.add_child(hbox)
	
	for i in range(values.size()):
		var val = values[i]
		var w = widths[i] if i < widths.size() else 80
		
		var lbl = Label.new()
		lbl.custom_minimum_size = Vector2(w, 0)
		if UI_FONT:
			lbl.add_theme_font_override("font", UI_FONT)
		
		var txt = ""
		var col = Color.WHITE
		var align = HORIZONTAL_ALIGNMENT_CENTER if i > 1 else HORIZONTAL_ALIGNMENT_LEFT
		if i == 0 and not is_header:
			align = HORIZONTAL_ALIGNMENT_CENTER
		
		if val is Dictionary:
			txt = str(val.get("text", ""))
			col = val.get("color", Color.WHITE)
			if val.has("align"):
				align = val["align"]
		else:
			txt = str(val)
			if is_header:
				col = Color(0.65, 0.82, 1.0)
			elif is_local:
				col = Color(1.0, 1.0, 1.0)
			else:
				col = Color(0.85, 0.9, 0.95)
		
		lbl.text = txt
		lbl.horizontal_alignment = align
		lbl.add_theme_color_override("font_color", col)
		lbl.add_theme_font_size_override("font_size", 10 if is_header else 11)
		hbox.add_child(lbl)
	
	return panel

func _get_player_status_string(pid: int) -> Dictionary:
	for child in players_container.get_children():
		if "peer_id" in child and child.peer_id == pid:
			var alive = child.get("is_alive")
			if alive == null or alive == true:
				return {"text": "ALIVE", "color": Color(0.3, 1.0, 0.5), "align": HORIZONTAL_ALIGNMENT_CENTER}
			else:
				var r_time = child.get("respawn_timer")
				var r_val = float(r_time) if r_time != null else 0.0
				return {"text": "RESPAWN %.1fs" % max(0.0, r_val), "color": Color(1.0, 0.45, 0.4), "align": HORIZONTAL_ALIGNMENT_CENTER}
	return {"text": "ACTIVE", "color": Color(0.7, 0.7, 0.8), "align": HORIZONTAL_ALIGNMENT_CENTER}

func _get_player_ping_str(pid: int) -> String:
	if pid == 1:
		return "HOST"
	if pid == multiplayer.get_unique_id() and MultiplayerManager.is_host:
		return "0 ms"
	if MultiplayerManager.enet_peer:
		var target_id = pid if MultiplayerManager.is_host else 1
		var peer_obj = MultiplayerManager.enet_peer.get_peer(target_id)
		if peer_obj:
			var rtt = peer_obj.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)
			if rtt > 0:
				return "%d ms" % rtt
	return "24 ms"

func _on_resume_pressed():
	if escape_modal:
		escape_modal.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_volume_changed(val: float):
	if volume_val_label:
		volume_val_label.text = str(int(val)) + "%"
	Global.save_settings(val / 100.0, Global.is_fullscreen)

func _on_leave_pressed():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	MultiplayerManager.request_return_to_lobby()

func _on_match_ended(winner_team: String, stats: Dictionary):
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_tab_scoreboard_visible(false)
	if escape_modal:
		escape_modal.visible = false
	
	var cat = MultiplayerManager.match_settings.get("match_category", "ffa")
	var roster = stats.get("roster", MultiplayerManager.players)
	
	if cat == "ffa":
		victory_title.text = "👑 %s TAKES THE PODIUM!" % winner_team.to_upper()
		victory_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
		
		# Sort pilots by score descending, then kills, then least deaths
		var pids = roster.keys()
		pids.sort_custom(func(a, b):
			var sa = roster[a].get("score", 0)
			var sb = roster[b].get("score", 0)
			if sa != sb: return sa > sb
			var ka = roster[a].get("kills", 0)
			var kb = roster[b].get("kills", 0)
			if ka != kb: return ka > kb
			return roster[a].get("deaths", 0) < roster[b].get("deaths", 0)
		)
		
		var bb = "[center][b]SOLO ACE STANDINGS & DEBRIEF[/b][/center]\n\n"
		bb += "[table=5]"
		bb += "[cell][b]RANK[/b][/cell][cell][b]PILOT[/b][/cell][cell][b]SCORE[/b][/cell][cell][b]K / D[/b][/cell][cell][b]FLAG TIME[/b][/cell]"
		var medals = ["👑 1ST", "🥈 2ND", "🥉 3RD", "4TH", "5TH", "6TH"]
		for i in range(pids.size()):
			var pid = pids[i]
			var p = roster[pid]
			var medal = medals[i] if i < medals.size() else ("%dTH" % (i + 1))
			var name_str = p.get("callsign", "Pilot")
			var score_val = str(p.get("score", 0))
			var kd_str = "%d / %d" % [p.get("kills", 0), p.get("deaths", 0)]
			var flag_t = "%03.1fs" % p.get("flag_hold_time", 0.0)
			bb += "[cell]%s[/cell][cell]%s[/cell][cell]%s[/cell][cell]%s[/cell][cell]%s[/cell]" % [medal, name_str, score_val, kd_str, flag_t]
		bb += "[/table]"
		victory_stats_label.text = bb
	else:
		var is_red = (winner_team == "red")
		victory_title.text = "🔴 RED WING VICTORIOUS!" if is_red else "🔵 BLUE WING VICTORIOUS!"
		victory_title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35) if is_red else Color(0.35, 0.7, 1.0))
		
		var red_kills = MultiplayerManager.get_team_total_kills("red")
		var blue_kills = MultiplayerManager.get_team_total_kills("blue")
		var bb = "[center][b]SQUADRON COMBAT DEBRIEF (RED %d - %d BLUE)[/b][/center]\n\n" % [red_kills, blue_kills]
		bb += "[table=4]"
		bb += "[cell][b]PILOT[/b][/cell][cell][b]WING[/b][/cell][cell][b]K / D[/b][/cell][cell][b]FLAG TIME[/b][/cell]"
		for p in roster.values():
			var name_str = p.get("callsign", "Pilot")
			var team_str = p.get("team", "unassigned").to_upper()
			var kd_str = "%d / %d" % [p.get("kills", 0), p.get("deaths", 0)]
			var flag_t = "%03.1fs" % p.get("flag_hold_time", 0.0)
			bb += "[cell]%s[/cell][cell]%s[/cell][cell]%s[/cell][cell]%s[/cell]" % [name_str, team_str, kd_str, flag_t]
		bb += "[/table]"
		victory_stats_label.text = bb
	
	if MultiplayerManager.is_playlist_active:
		var total_rounds = MultiplayerManager.active_playlist_data.get("rounds", []).size()
		var next_idx = MultiplayerManager.current_round_index + 1
		if next_idx < total_rounds:
			return_lobby_btn.text = "NEXT ROUND (%d/%d) ▶" % [next_idx + 1, total_rounds]
		else:
			return_lobby_btn.text = "RETURN TO LOBBY"
	else:
		return_lobby_btn.text = "RETURN TO LOBBY"
	
	debrief_timer = 5.0
	debrief_can_advance = false
	if return_lobby_btn:
		return_lobby_btn.disabled = true
	if victory_prompt_label:
		victory_prompt_label.text = "REVIEWING ENGAGEMENT TELEMETRY (5s)"
		victory_prompt_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
		victory_prompt_label.modulate.a = 1.0
	
	victory_modal.visible = true

func _on_return_to_lobby_pressed():
	if debrief_pulse_tween and debrief_pulse_tween.is_valid():
		debrief_pulse_tween.kill()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	MultiplayerManager.request_advance_round()

func _on_return_to_menu_pressed():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	MultiplayerManager.disconnect_game()
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_server_disconnected():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://Scenes/Multiplayer/multiplayer_menu.tscn")

func _exit_tree():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
