extends SceneTree
const MainScene=preload("res://main.tscn")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene=MainScene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	scene.sound_enabled=false
	await process_frame
	var view=OS.get_environment("RELIC_VIEW")
	match view:
		"home": pass
		"adventure":
			scene._press(scene.HOME_ADVENTURE.get_center(),0)
		"collection":
			scene._open_inventory()
		"ordinary":
			scene._open_inventory()
			scene._open_card_detail("W001")
		"rare":
			scene._open_inventory()
			scene._open_card_detail("CE01")
		"blackgold":
			scene._open_inventory()
			scene._open_card_detail("BG02")
		"battle":
			scene._press(scene.HOME_CHALLENGE.get_center(),0)
			scene.model.reset(42)
		"boss":
			for i in range(1,17): scene.profile.award_adventure("M%02d"%i,{"won":true})
			scene._press(scene.HOME_ADVENTURE.get_center(),0)
			scene._press(scene._adv_chapter_rect(3).get_center(),0)
			scene._press(scene._adv_row(3).get_center(),0)
			scene._press(scene.ADV_START.get_center(),0)
			scene.battle._load_floor(5)
			scene.battle.entry_marks(scene.model)
			scene._sync_display()
			scene.floor_banner=""
		"summon":
			scene.profile.gold=1000
			scene.profile.summon_rng.seed=1210
			scene._press(scene.HOME_SUMMON.get_center(),0)
			scene.summon_pool=0
			scene._press(scene.SUMMON_DRAW.get_center(),0)
			scene.summon_reveal_until=0.0
		"result":
			scene._press(scene.HOME_CHALLENGE.get_center(),0)
			scene.battle._load_floor(scene.battle.encounters.size()-1)
			scene.battle.outcome="won"
			scene.battle.run_turns=9
			scene.battle.run_max_combo=6
			await scene._finish_encounter()
		"ten":
			scene.profile.gold=1500
			scene._press(scene.HOME_SUMMON.get_center(),0)
			scene.summon_pool=0
			scene._press(Rect2(332,745,184,68).get_center(),0)
			scene.summon_reveal_until=0.0
		_: push_error("unknown view"); quit(1); return
	scene.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	if image==null or image.is_empty() or image.get_width()<360:
		push_error("No rendered frame")
		quit(1)
		return
	var result=image.save_png(OS.get_environment("RELIC_SCREENSHOT_PATH"))
	print("V1.21 actual render ",view," ",image.get_size()," / ",result)
	quit(0 if result==OK else 1)
