extends SceneTree

func _init():
	print("=== STARTING CINEMATIC CUTSCENE DETERMINISTIC TEST ===")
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
	
	print("[TEST 1] Checking cinematic node hierarchy...")
	assert(cutscene.cinema_stage != null, "CinemaStage missing")
	assert(cutscene.act1_base != null, "Act1_Base missing")
	assert(cutscene.act2_charge != null, "Act2_Charge missing")
	assert(cutscene.act3_blast != null, "Act3_Blast missing")
	assert(cutscene.act4_debris != null, "Act4_Debris missing")
	assert(cutscene.ticker_banner != null, "TickerBanner missing")
	assert(cutscene.subtitle_bar != null, "SubtitleBar missing")
	print("PASS: Cinematic scene hierarchy verified.")
	
	cutscene.anim_tween.pause()
	
	var total_time = 0.0
	var dt = 0.05
	
	# Step through 18.0 seconds of the cutscene in 0.05s increments
	for step in range(360):
		total_time += dt
		cutscene.anim_tween.custom_step(dt)
		cutscene._process(dt)
		
		# Act 1 check at t=2.0s
		if abs(total_time - 2.0) < 0.02:
			print("[t=2.0s] Act 1: Speaker = ", cutscene.speaker_name_label.text, " | Act1 alpha = ", cutscene.act1_base.modulate.a)
			assert(cutscene.speaker_name_label.text == "EDF LUNAR COMMAND")
			assert(cutscene.act1_base.modulate.a > 0.9)
			assert(cutscene.act2_charge.modulate.a < 0.1)
			
		# Act 2A check at t=5.0s
		elif abs(total_time - 5.0) < 0.02:
			print("[t=5.0s] Act 2: Speaker = ", cutscene.speaker_name_label.text, " | Act2 alpha = ", cutscene.act2_charge.modulate.a)
			assert(cutscene.act2_charge.modulate.a > 0.9)
			assert("Sovereign Leviathan" in cutscene.subtitle_content.text)
			
		# Act 2B Charge check at t=7.0s
		elif abs(total_time - 7.0) < 0.02:
			print("[t=7.0s] Act 2 Charge: Particle emitting = ", cutscene.charge_arcs.emitting)
			assert(cutscene.charge_arcs.emitting == true)
			assert("SUPERWEAPON" in cutscene.ticker_text.text)
			
		# Act 3 Blast check at t=10.5s
		elif abs(total_time - 10.5) < 0.02:
			print("[t=10.5s] Act 3: Act3 alpha = ", cutscene.act3_blast.modulate.a, " | Ticker = ", cutscene.ticker_text.text)
			assert(cutscene.act3_blast.modulate.a > 0.9)
			assert("DIRECT HIT" in cutscene.ticker_text.text)
			
		# Act 4 Debris check at t=15.0s
		elif abs(total_time - 15.0) < 0.02:
			print("[t=15.0s] Act 4: Speaker = ", cutscene.speaker_name_label.text, " | Act4 alpha = ", cutscene.act4_debris.modulate.a, " | Meteors = ", cutscene.active_meteors.size())
			assert(cutscene.act4_debris.modulate.a > 0.9)
			assert(cutscene.speaker_name_label.text == "DR. SARAH REYES")
			assert(cutscene.active_meteors.size() > 0)
			
	print("PASS: Full 18s cinematic timeline verified smoothly across all 4 acts!")
	
	# Verify Skip
	cutscene._skip_cutscene()
	assert(cutscene.is_skipping == true)
	print("PASS: Skip cutscene executes safely.")
	
	print("=== ALL CINEMATIC CUTSCENE TESTS PASSED 100%! ===")
	cutscene.queue_free()
	quit(0)
