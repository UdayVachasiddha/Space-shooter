extends Node2D

const PLAYER_SCENE = preload("res://Scenes/Multiplayer/multiplayer_player.tscn")
const FLAG_SCENE = preload("res://Scenes/Multiplayer/flag_beacon.tscn")
const UI_FONT = preload("res://Graphics/Fonts/kenney_future.ttf")

@onready var arena_bg: ColorRect = $ArenaBackground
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
@onready var return_lobby_btn: Button = $HUD/VictoryModal/Panel/VBox/BtnRow/ReturnLobbyBtn
@onready var return_menu_btn: Button = $HUD/VictoryModal/Panel/VBox/BtnRow/ReturnMenuBtn

var max_hold_target: float = 40.0
var flag_instance: Node2D = null

func _ready():
	_setup_fonts()
	_apply_sector_atmosphere()
	_spawn_arena_entities()
	
	victory_modal.visible = false
	return_lobby_btn.pressed.connect(_on_return_to_lobby_pressed)
	return_menu_btn.pressed.connect(_on_return_to_menu_pressed)
	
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
	
	max_hold_target = float(MultiplayerManager.match_settings.get("flag_hold_time", 40))
	red_progress.max_value = max_hold_target
	blue_progress.max_value = max_hold_target
	_update_timer_display("red", max_hold_target)
	_update_timer_display("blue", max_hold_target)
	
	_on_ceasefire_status_changed(MultiplayerManager.is_ceasefire_active)

func _setup_fonts():
	if UI_FONT:
		victory_title.add_theme_font_override("font", UI_FONT)
		victory_title.add_theme_font_size_override("font_size", 28)

func _apply_sector_atmosphere():
	var sec = MultiplayerManager.match_settings.get("sector", 1)
	match sec:
		1:
			arena_bg.color = Color(0.04, 0.03, 0.10) # Cold Violet
		2:
			arena_bg.color = Color(0.02, 0.08, 0.12) # Interstellar Aqua
		3:
			arena_bg.color = Color(0.10, 0.04, 0.02) # Solar Flares
		4:
			arena_bg.color = Color(0.01, 0.01, 0.03) # Abyss Event Horizon
		_:
			arena_bg.color = Color(0.03, 0.05, 0.10)

func _spawn_arena_entities():
	for c in players_container.get_children():
		c.queue_free()
	
	var red_idx = 0
	var blue_idx = 0
	
	for pid in MultiplayerManager.players.keys():
		var p_info = MultiplayerManager.players[pid]
		var p_team = p_info.get("team", "spectator")
		if p_team == "spectator":
			continue
		
		var p_inst = PLAYER_SCENE.instantiate()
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
		
		p_inst.setup(pid, p_info)
	
	# Spawn Quantum Flag if in Keep The Flag mode
	if MultiplayerManager.match_settings.get("game_mode", "") == "keep_the_flag":
		flag_instance = FLAG_SCENE.instantiate()
		add_child(flag_instance)

func _on_hold_time_updated(team: String, remaining_time: float):
	_update_timer_display(team, remaining_time)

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

func _on_match_ended(winner_team: String, stats: Dictionary):
	victory_title.text = "%s WING VICTORIOUS!" % winner_team.to_upper()
	if winner_team == "red":
		victory_title.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	else:
		victory_title.add_theme_color_override("font_color", Color(0.3, 0.7, 1.0))
	
	var bb = "[center][b]TACTICAL ENGAGEMENT DEBRIEF[/b][/center]\n\n"
	bb += "[table=4]"
	bb += "[cell][b]PILOT[/b][/cell][cell][b]WING[/b][/cell][cell][b]KILLS/DEATHS[/b][/cell][cell][b]FLAG TIME[/b][/cell]"
	
	var roster = stats.get("roster", MultiplayerManager.players)
	for p in roster.values():
		var name_str = p.get("callsign", "Pilot")
		var team_str = p.get("team", "unassigned").to_upper()
		var kd_str = "%d / %d" % [p.get("kills", 0), p.get("deaths", 0)]
		var flag_t = "%03.1fs" % p.get("flag_hold_time", 0.0)
		bb += "[cell]%s[/cell][cell]%s[/cell][cell]%s[/cell][cell]%s[/cell]" % [name_str, team_str, kd_str, flag_t]
	bb += "[/table]"
	
	victory_stats_label.text = bb
	victory_modal.visible = true

func _on_return_to_lobby_pressed():
	if MultiplayerManager.is_host:
		get_tree().change_scene_to_file("res://Scenes/Multiplayer/lobby_room.tscn")
	else:
		get_tree().change_scene_to_file("res://Scenes/Multiplayer/lobby_room.tscn")

func _on_return_to_menu_pressed():
	MultiplayerManager.disconnect_game()
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_server_disconnected():
	get_tree().change_scene_to_file("res://Scenes/Multiplayer/multiplayer_menu.tscn")
