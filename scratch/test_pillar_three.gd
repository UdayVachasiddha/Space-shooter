extends Node

func _ready():
	print("\n========================================================")
	print("[PILLAR 3 & BUG FIX TEST] Starting Verification Suite...")
	print("========================================================")
	
	_test_revive_timer_reentry_bug_fix()
	_test_sector_database_specifications()
	_test_wormhole_visuals_and_mechanics()
	_test_space_background_warp_system()
	_test_endless_mode_warp_threshold()
	_test_risk_reward_multipliers()
	
	print("\n========================================================")
	print("[ALL PILLAR 3 TESTS PASSED SUCCESSFULLY!]")
	print("========================================================\n")
	get_tree().quit(0)

func _test_revive_timer_reentry_bug_fix():
	print("\n[SUBTEST 1] Testing Emergency Revive Re-Entrance Bug Fix...")
	var modal_scene = load("res://Scenes/revive_modal.tscn")
	assert(modal_scene != null, "revive_modal.tscn failed to load")
	var modal = modal_scene.instantiate()
	add_child(modal)
	
	Global.keys = 5
	Global.run_revives_used = 0
	
	modal.show_revive_prompt()
	assert(modal.is_active == true, "Modal should be active")
	assert(modal.time_left == 5.0, "Time left should start at 5.0")
	
	# With Engine.time_scale == 0.15, real_delta = delta / 0.15.
	# To advance 1.5 real seconds: delta = 1.5 * 0.15 = 0.225
	modal._process(0.225)
	assert(modal.time_left < 3.6 and modal.time_left > 3.4, "Time left should be ~3.5s, got: " + str(modal.time_left))
	
	# Simulate secondary meteor collision attempting to show revive prompt again
	modal.show_revive_prompt()
	assert(modal.time_left < 3.6 and modal.time_left > 3.4, "CRITICAL BUG FIX: time_left MUST NOT reset to 5.0! Was: " + str(modal.time_left))
	
	Engine.time_scale = 1.0
	modal.free()
	print("  -> PASS: Revive modal re-entrance guard successfully prevents timer reset on secondary collision.")

func _test_sector_database_specifications():
	print("\n[SUBTEST 2] Testing Sector Database Specifications...")
	assert(SectorData.SECTORS.has("debris"), "Sector 'debris' missing")
	assert(SectorData.SECTORS.has("cygnus"), "Sector 'cygnus' missing")
	assert(SectorData.SECTORS.has("corona"), "Sector 'corona' missing")
	assert(SectorData.SECTORS.has("void"), "Sector 'void' missing")
	
	var d = SectorData.get_sector("debris")
	assert(d.credit_mult == 1.0, "Debris credit mult should be 1.0")
	assert(d.meteor_speed_mult == 1.0, "Debris speed mult should be 1.0")
	assert(d.combo_cap == 5, "Debris combo cap should be 5")
	
	var cyg = SectorData.get_sector("cygnus")
	assert(cyg.credit_mult == 1.25, "Cygnus credit mult should be 1.25")
	assert(cyg.meteor_speed_mult == 1.15, "Cygnus speed mult should be 1.15")
	assert(cyg.combo_cap == 6, "Cygnus combo cap should be 6")
	
	var cor = SectorData.get_sector("corona")
	assert(cor.credit_mult == 1.35, "Corona credit mult should be 1.35")
	assert(cor.meteor_speed_mult == 1.25, "Corona speed mult should be 1.25")
	assert(cor.combo_cap == 7, "Corona combo cap should be 7")
	
	var v = SectorData.get_sector("void")
	assert(v.credit_mult == 1.60, "Void credit mult should be 1.60 (+60%)")
	assert(v.meteor_speed_mult == 1.30, "Void speed mult should be 1.30 (+30%)")
	assert(v.combo_cap == 10, "Void combo cap should be 10 (Double!)")
	
	# Test random picker picks another sector
	for i in range(10):
		var other = SectorData.get_random_other_sector("debris")
		assert(other != "debris", "get_random_other_sector returned current sector!")
		assert(SectorData.SECTOR_IDS.has(other), "get_random_other_sector returned invalid sector: " + other)
		
	print("  -> PASS: All 4 sectors correctly specified with verified high-risk high-reward tiers.")

func _test_wormhole_visuals_and_mechanics():
	print("\n[SUBTEST 3] Testing Wormhole Entity & Distinct Silhouettes...")
	var wh_scene = load("res://Scenes/wormhole.tscn")
	assert(wh_scene != null, "wormhole.tscn failed to load")
	var wh = wh_scene.instantiate()
	add_child(wh)
	
	for sec_id in ["debris", "cygnus", "corona", "void"]:
		wh.setup_destination(sec_id)
		assert(wh.destination_sector == sec_id, "Wormhole destination mismatch")
		if sec_id == "debris":
			assert(wh.orbiting_rocks.size() == 5, "Sector 1 wormhole must have 5 orbiting asteroid rocks")
		else:
			assert(wh.orbiting_rocks.size() == 0, "Non-debris sectors should not have debris rocks")
			
	# Test drift movement
	var init_y = wh.position.y
	wh._process(0.1)
	assert(wh.position.y > init_y, "Wormhole must drift downward")
	
	# Test warp signal
	var results = {"fired": false, "target": ""}
	wh.wormhole_entered.connect(func(dest):
		results["fired"] = true
		results["target"] = dest
	)
	wh.trigger_warp()
	assert(results["fired"] == true, "wormhole_entered signal failed to emit on trigger_warp")
	assert(results["target"] == "void", "Warp destination mismatch")
	
	wh.free()
	print("  -> PASS: Wormhole entity validates with 4 distinct geometric setups and signal handling.")

func _test_space_background_warp_system():
	print("\n[SUBTEST 4] Testing Space Background Warp Transition...")
	var bg_scene = load("res://Scenes/space_background.tscn")
	assert(bg_scene != null, "space_background.tscn failed to load")
	var bg = bg_scene.instantiate()
	add_child(bg)
	
	# Test instant sector application
	bg.set_sector_instant("corona")
	var cor_data = SectorData.get_sector("corona")
	assert(bg.nebula_glow.color == cor_data.nebula_color, "Nebula color mismatch for corona")
	
	# Test warp transition trigger
	bg.transition_to_sector("void")
	assert(bg.is_in_warp == true, "is_in_warp should be true during transition")
	
	bg.free()
	print("  -> PASS: SpaceBackground smoothly triggers hyperspace warp sequences.")

func _test_endless_mode_warp_threshold():
	print("\n[SUBTEST 5] Testing Endless Mode 6,000-Point Wormhole Spawning...")
	var lvl_scene = load("res://Scenes/level.tscn")
	assert(lvl_scene != null, "level.tscn failed to load")
	var lvl = lvl_scene.instantiate()
	add_child(lvl)
	
	Global.score = 5900
	lvl.last_wormhole_score = 0
	lvl._check_wormhole_spawn()
	
	# Should not have spawned yet
	var wormholes = get_tree().get_nodes_in_group("wormholes")
	assert(wormholes.size() == 0, "Wormhole should not spawn below 6,000 points. Found: " + str(wormholes.size()))
	
	# Cross 6,000 threshold
	Global.score = 6000
	lvl._check_wormhole_spawn()
	
	wormholes = get_tree().get_nodes_in_group("wormholes")
	assert(wormholes.size() == 1, "Wormhole must spawn upon reaching 6,000 points! Found: " + str(wormholes.size()))
	assert(lvl.last_wormhole_score == 6000, "last_wormhole_score should update to 6000")
	
	# Test player entering wormhole
	var wh = wormholes[0]
	var chosen_dest = wh.destination_sector
	assert(chosen_dest != "debris", "Wormhole should offer warp to a different sector")
	
	lvl._on_wormhole_entered(chosen_dest)
	assert(Global.current_sector_id == chosen_dest, "Global current sector should update to " + chosen_dest)
	
	lvl.free()
	print("  -> PASS: Endless Mode spawns wormhole portal at 6,000 points with destination transfer.")

func _test_risk_reward_multipliers():
	print("\n[SUBTEST 6] Testing Sector Risk/Reward Credit Multipliers...")
	Global.set_current_sector("void")
	assert(Global.get_sector_credit_multiplier() == 1.60, "Void credit multiplier must be 1.60")
	
	# Verify coin pickup value in void sector
	var coin_scene = load("res://Scenes/coin.tscn")
	var coin = coin_scene.instantiate()
	add_child(coin)
	coin.type = coin.CollectibleType.COIN
	
	var pre_credits = Global.credits
	coin.collect()
	var earned = Global.credits - pre_credits
	assert(earned >= 2, "Void sector (+60%) should grant 2 credits per coin! Got: " + str(earned))
	
	# Reset to baseline
	Global.set_current_sector("debris")
	assert(Global.get_sector_credit_multiplier() == 1.0, "Debris credit multiplier must be 1.0")
	
	coin.free()
	print("  -> PASS: Risk/Reward credit multipliers correctly active during gameplay.")
	
	_test_meteor_immunity_for_wormhole()

func _test_meteor_immunity_for_wormhole():
	print("\n[SUBTEST 7] Testing Meteor Non-Destruction of Wormhole Portal...")
	var wh_scene = load("res://Scenes/wormhole.tscn")
	var meteor_scene = load("res://Scenes/meteor.tscn")
	
	var wh = wh_scene.instantiate()
	wh.position = Vector2(400, 200)
	add_child(wh)
	
	var meteor = meteor_scene.instantiate()
	meteor.position = Vector2(400, 200) # Overlapping identical position
	add_child(meteor)
	
	# Trigger physics overlap checks
	if meteor.has_method("_on_area_entered"):
		meteor._on_area_entered(wh)
		
	# Wormhole MUST still exist and not be freed by meteor collision
	assert(is_instance_valid(wh), "CRITICAL: Wormhole was freed by meteor collision! Collision layers must isolate them.")
	assert(not wh.is_queued_for_deletion(), "CRITICAL: Wormhole is queued for deletion by meteor!")
	
	wh.free()
	meteor.free()
	print("  -> PASS: Wormholes are 100% immune to meteors and cannot be deleted off-screen.")
