extends SceneTree

func _init():
	print("=== STARTING DIALOGUE PACING & INTERACTIVITY TEST ===")
	call_deferred("_run_tests")

func _run_tests():
	var scene_path = "res://Scenes/Story/prologue_cutscene.tscn"
	var packed_scene = ResourceLoader.load(scene_path)
	if not packed_scene:
		print("FAILED: Could not load cutscene scene!")
		quit(1)
		return
		
	var cutscene = packed_scene.instantiate()
	root.add_child(cutscene)
	
	print("[TEST 1] Initializing and checking advance prompt...")
	assert(cutscene.advance_prompt != null, "Advance prompt label missing")
	assert(cutscene.skip_prompt != null, "Skip prompt label missing")
	print("PASS: UI elements confirmed.")
	
	# Start step 0 directly for test inspection
	cutscene._start_step(0)
	assert(cutscene.current_step_idx == 0)
	assert(cutscene.current_auto_duration == 6.5, "Step 0 auto duration should be 6.5s")
	assert(cutscene.is_typing == true, "Step should start with typewriter typing")
	print("PASS: Step 0 initialized with 6.5s generous reading window.")
	
	# Test Typewriter text progression
	print("[TEST 2] Testing Typewriter progression...")
	cutscene._process(0.5) # 0.5s of typing
	assert(cutscene.subtitle_content.visible_characters > 0)
	print("Visible characters at 0.5s:", cutscene.subtitle_content.visible_characters)
	
	# Test First Space Press (Instant text complete)
	print("[TEST 3] Testing First Space Press (Fast text completion)...")
	var event_space = InputEventKey.new()
	event_space.pressed = true
	event_space.keycode = KEY_SPACE
	cutscene._input(event_space)
	assert(cutscene.is_typing == false, "Space should finish typing immediately")
	assert(cutscene.subtitle_content.visible_characters == -1, "All characters should now be visible")
	print("PASS: First space press completed text instantly.")
	
	# Test Second Space Press (Advance to Step 1)
	print("[TEST 4] Testing Second Space Press (Advance to Next Beat)...")
	cutscene._input(event_space)
	assert(cutscene.current_step_idx == 1, "Should advance to Step 1")
	assert(cutscene.speaker_name_label.text == "A.R.I.A.")
	assert(cutscene.current_auto_duration == 6.5)
	print("PASS: Second space press advanced cleanly to Step 1 (A.R.I.A.).")
	
	# Test Auto-Advance on Step 1 (simulate 7.0 seconds of elapsed time)
	print("[TEST 5] Testing Auto-Advance without user input...")
	for i in range(140): # 7.0s at 0.05s
		cutscene._process(0.05)
	assert(cutscene.current_step_idx == 2, "Should auto-advance to Step 2 after generous timer")
	assert(cutscene.speaker_name_label.text == "EDF LUNAR COMMAND")
	assert(cutscene.charge_arcs.emitting == true, "Charge particles should be active in Step 2")
	print("PASS: Auto-advance verified smoothly into Step 2.")
	
	# Step through to Step 3 (Laser Blast)
	print("[TEST 6] Testing Laser Blast & Obliteration Step 3...")
	cutscene._advance_step()
	assert(cutscene.current_step_idx == 3)
	assert(cutscene.act3_blast.modulate.a == 1.0)
	assert(cutscene.trauma == 1.0, "Trauma should be 1.0 on laser impact")
	print("PASS: Step 3 laser impact confirmed.")
	
	# Step through to Step 4 (Debris Cascade & Reyes Scramble)
	print("[TEST 7] Testing Debris Cascade Step 4...")
	cutscene._advance_step()
	assert(cutscene.current_step_idx == 4)
	assert(cutscene.speaker_name_label.text == "DR. SARAH REYES")
	assert(cutscene.current_auto_duration == 7.5, "Step 4 reading window should be 7.5s")
	assert(cutscene.active_meteors.size() > 0)
	print("PASS: Step 4 Dr. Reyes scramble order confirmed with 7.5s reading window.")
	
	# Test Escape Key Skip All
	print("[TEST 8] Testing ESC key to skip entire cutscene...")
	var event_esc = InputEventKey.new()
	event_esc.pressed = true
	event_esc.keycode = KEY_ESCAPE
	cutscene._input(event_esc)
	assert(cutscene.is_skipping == true, "ESC should set is_skipping")
	print("PASS: ESC key skip verified safely.")
	
	print("=== ALL DIALOGUE PACING & INTERACTION TESTS PASSED 100%! ===")
	cutscene.queue_free()
	quit(0)
