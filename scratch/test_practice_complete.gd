extends Node2D

func _ready():
	print("--- STARTING COMPREHENSIVE PRACTICE MODE VERIFICATION ---")
	
	# Verify Global Autoload
	assert(Global != null, "Global autoload must be available")
	var initial_credits = Global.credits
	var initial_keys = Global.keys
	print("[PASS] Global state confirmed. Credits: %d, Keys: %d" % [initial_credits, initial_keys])
	
	# Instantiate Practice Mode Scene
	var practice_scene = load("res://Scenes/practice_mode.tscn")
	assert(practice_scene != null, "Practice mode scene must load")
	var practice = practice_scene.instantiate()
	add_child(practice)
	print("[PASS] PracticeMode scene instantiated and added to tree.")
	
	# Allow 2 frames for ready and layout
	await get_tree().process_frame
	await get_tree().process_frame
	
	# Verify Initial State
	assert(practice.current_state == practice.TutorialState.FLIGHT_CALIBRATION, "Initial state should be FLIGHT_CALIBRATION")
	assert(practice.instructor_banner.visible == true, "Instructor banner must be visible")
	assert(practice.goal_tracker_pod.visible == false, "Goal tracker should be hidden during tutorial")
	assert(practice.graduation_modal.visible == false, "Graduation modal should be hidden")
	print("[PASS] Stage 1 Initial state verified.")
	
	# 1. Test Flight Calibration advance
	print("\n--- Testing Stage 1: Flight Calibration ---")
	practice.calibration_flight_time = 2.6
	# Trigger a dummy movement to fire transition
	Input.action_press("Right")
	practice._process(0.1)
	Input.action_release("Right")
	assert(practice.is_stage_transitioning == true, "Should begin transition")
	# Fast-forward await timer
	await get_tree().create_timer(1.3).timeout
	assert(practice.current_state == practice.TutorialState.PRIMARY_BLASTERS, "State should be PRIMARY_BLASTERS")
	print("[PASS] Stage 1 completed -> Stage 2 entered.")
	
	# 2. Test Primary Blasters & Laser-Target Collisions
	print("\n--- Testing Stage 2: Primary Blasters & Laser Collision ---")
	assert(practice.targets_node.get_child_count() == 3, "Should spawn 3 dummy targets")
	var target = practice.targets_node.get_child(0)
	assert(target.is_in_group("targets"), "Target must be in 'targets' group")
	assert(target.collision_layer == 2, "Target collision_layer should be 2")
	assert(target.collision_mask & 8 != 0, "Target collision_mask must include laser layer 8")
	
	# Spawn a laser and simulate collision
	var laser = practice.laser_scene.instantiate()
	laser.position = target.position
	practice.lasers_node.add_child(laser)
	target._on_area_entered(laser)
	
	assert(practice.stage_targets_destroyed >= 1, "Target destruction should be registered")
	for t in practice.targets_node.get_children():
		if is_instance_valid(t):
			t.destroy_target()
	await get_tree().process_frame
	print("BEFORE PROCESS: remaining=%d, destroyed=%d, req=%d, trans=%s, cur_state=%d" % [
		practice._get_active_target_count(), practice.stage_targets_destroyed, practice.stage_targets_required, practice.is_stage_transitioning, practice.current_state
	])
	practice._process(0.1)
	print("AFTER PROCESS: trans=%s" % practice.is_stage_transitioning)
	await get_tree().create_timer(1.6).timeout
	print("AFTER WAIT: cur_state=%d, trans=%s" % [practice.current_state, practice.is_stage_transitioning])
	assert(practice.current_state == practice.TutorialState.COIN_RECOVERY, "State should be COIN_RECOVERY")
	print("[PASS] Stage 2 completed -> Stage 3 entered.")
	
	# 3. Test Coin Recovery
	print("\n--- Testing Stage 3: Coin Recovery ---")
	assert(practice.coins_node.get_child_count() >= 3, "Should spawn coins in coins_node")
	var coin = practice.coins_node.get_child(0)
	assert(coin.is_in_group("coins") or coin.has_method("collect"), "Coin must have collect method")
	
	# Simulate coin collections
	Global.add_credits(3)
	practice._process(0.1)
	assert(practice.is_stage_transitioning == true, "Stage 3 should transition on 3 coins collected")
	await get_tree().create_timer(1.5).timeout
	assert(practice.current_state == practice.TutorialState.POWERUP_SHIELD, "State should be POWERUP_SHIELD")
	print("[PASS] Stage 3 completed -> Stage 4 entered.")
	
	# 4. Test Powerup Shield
	print("\n--- Testing Stage 4: Void Shield ---")
	assert(practice.powerups_node.get_child_count() >= 1, "Should spawn shield powerup")
	# Simulate shield pickup
	practice.player.activate_shield()
	assert(practice.player.has_shield == true, "Player should now have active shield")
	practice._process(0.1) # spawns drone
	assert(practice.shield_test_spawned == true, "Shield drone should be spawned")
	assert(practice.targets_node.get_child_count() >= 1, "Shield drone should exist in targets_node")
	var drone = practice.targets_node.get_child(0)
	drone._on_body_entered(practice.player)
	assert(practice.shield_test_completed == true, "Shield deflection must be confirmed")
	await get_tree().create_timer(1.6).timeout
	assert(practice.current_state == practice.TutorialState.POWERUP_HEALTH, "State should be POWERUP_HEALTH")
	print("[PASS] Stage 4 completed -> Stage 5 entered.")
	
	# 5. Test Powerup Health
	print("\n--- Testing Stage 5: Nanite Repair ---")
	assert(practice.player_health == 65.0, "Health should be set to 65% for demonstration")
	assert(practice.powerups_node.get_child_count() >= 1, "Health powerup should be spawned")
	practice._on_player_health_collected()
	assert(practice.player_health == 85.0, "Health should increase by 20% to 85%")
	practice._process(0.1)
	await get_tree().create_timer(1.5).timeout
	assert(practice.current_state == practice.TutorialState.POWERUP_RAPID, "State should be POWERUP_RAPID")
	print("[PASS] Stage 5 completed -> Stage 6 entered.")
	
	# 6. Test Powerup Rapid Fire
	print("\n--- Testing Stage 6: Temporal Accelerator (Rapid) ---")
	assert(practice.powerups_node.get_child_count() >= 1, "Rapid powerup should be spawned")
	practice.player.collect_powerup(3)
	assert(practice.player.has_rapid_fire == true, "Player should have rapid fire enabled")
	practice.stage_targets_destroyed = 4
	for t in practice.targets_node.get_children():
		t.queue_free()
	await get_tree().process_frame
	practice._process(0.1)
	await get_tree().create_timer(1.5).timeout
	assert(practice.current_state == practice.TutorialState.POWERUP_SPREAD, "State should be POWERUP_SPREAD")
	print("[PASS] Stage 6 completed -> Stage 7 entered.")
	
	# 7. Test Powerup Spread Fire
	print("\n--- Testing Stage 7: Dimensional Scatter (Spread) ---")
	assert(practice.powerups_node.get_child_count() >= 1, "Spread powerup should be spawned")
	practice.player.collect_powerup(4)
	assert(practice.player.has_spread_fire == true, "Player should have spread fire enabled")
	practice.stage_targets_destroyed = 5
	for t in practice.targets_node.get_children():
		t.queue_free()
	await get_tree().process_frame
	practice._process(0.1)
	await get_tree().create_timer(1.5).timeout
	assert(practice.current_state == practice.TutorialState.POWERUP_BOMB, "State should be POWERUP_BOMB")
	print("[PASS] Stage 7 completed -> Stage 8 entered.")
	
	# 8. Test Powerup Singularity Bomb
	print("\n--- Testing Stage 8: Singularity EMP Bomb ---")
	assert(practice.powerups_node.get_child_count() >= 1, "Bomb powerup should be spawned")
	practice.player.collect_powerup(2)
	assert(practice.player.has_bomb == true, "Player should have bomb ready")
	practice._on_player_bomb_used()
	assert(practice.is_stage_transitioning == true, "Bomb usage should begin transition")
	await get_tree().create_timer(1.7).timeout
	assert(practice.current_state == practice.TutorialState.GOALS_EVALUATION, "State should be GOALS_EVALUATION")
	print("[PASS] Stage 8 completed -> Stage 9 entered.")
	
	# 9. Test Goals Evaluation
	print("\n--- Testing Stage 9: Goals Evaluation ---")
	assert(practice.goal_tracker_pod.visible == true, "Goal tracker pod must be visible")
	assert(practice.skip_btn.visible == false, "Skip button must be hidden during evaluation")
	
	# Complete Goal 1: 15 Kills
	practice.goal_kills_count = 15
	# Complete Goal 2: 3 Powerups
	practice.goal_powerups_count = 3
	# Complete Goal 3: 1 Bomb Strike
	practice.goal_bomb_count = 1
	# Complete Goal 4: 3x Combo
	practice.goal_combo_highest = 3
	
	practice._update_goal_ui()
	assert(practice.goal1_check.text == "✓", "Goal 1 should be checked")
	assert(practice.goal2_check.text == "✓", "Goal 2 should be checked")
	assert(practice.goal3_check.text == "✓", "Goal 3 should be checked")
	assert(practice.goal4_check.text == "✓", "Goal 4 should be checked")
	
	practice._check_evaluation_completion()
	assert(practice.current_state == practice.TutorialState.GRADUATION, "State should be GRADUATION")
	print("[PASS] Stage 9 completed -> Stage 10 entered.")
	
	# 10. Test Graduation Modal & Rewards
	print("\n--- Testing Stage 10: Graduation Ceremony ---")
	assert(practice.graduation_modal.visible == true, "Graduation modal must be visible")
	assert(practice.instructor_banner.visible == false, "Instructor banner must be hidden")
	assert(practice.goal_tracker_pod.visible == false, "Goal tracker must be hidden")
	assert(Global.practice_completed == true, "Global practice_completed should be saved as true")
	assert(Global.credits >= initial_credits + 500, "Should have received graduation credits")
	assert(Global.keys >= initial_keys + 2, "Should have received 2 revive keys")
	print("[PASS] Graduation modal, rewards, and completion state verified.")
	
	# 11. Test Hull Safety & Non-lethal Damage
	print("\n--- Testing Hull Safety & Damage Response ---")
	practice.player_health = 100.0
	practice.damage_player(30.0)
	assert(practice.player_health == 70.0, "Player should take damage")
	practice.damage_player(100.0)
	assert(practice.player_health >= 15.0, "Player health must never drop below 15.0 safety buffer")
	print("[PASS] Hull damage and safety floor confirmed.")
	
	print("\n========================================================")
	print("ALL 10 PRACTICE MODE STAGES AND MECHANICS VERIFIED 100%!")
	print("========================================================")
	get_tree().quit(0)
