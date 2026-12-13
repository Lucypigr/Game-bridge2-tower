extends SceneTree
const MainScene=preload("res://main.tscn")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene=MainScene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	if not OS.get_environment("RELIC_VIEW").begins_with("legacy_") and not OS.get_environment("RELIC_VIEW").begins_with("long_") and not OS.get_environment("RELIC_VIEW").begins_with("artifact_") and not OS.get_environment("RELIC_VIEW").begins_with("chapter4_") and not OS.get_environment("RELIC_VIEW").begins_with("gods_") and not OS.get_environment("RELIC_VIEW").begins_with("law_") and not OS.get_environment("RELIC_VIEW") in ["home","summon","trial","trial_boss","advanced","phase","expansion_energy","expansion_summon","team_resonance","team_resonance_detail","adventure_list","adventure_detail","adventure_battle","adventure_enemy"]:
		scene._press(scene.HOME_CHALLENGE.get_center(),0)
	scene.model.reset(42)
	if OS.get_environment("RELIC_VIEW").begins_with("law_"):
		var view=OS.get_environment("RELIC_VIEW")
		for i in range(1,17): scene.profile.award_adventure("M%02d"%i,{"won":true})
		for i in range(1,5): scene.profile.award_adventure("LAW%02d"%i,{"won":true})
		var ids=["IN01","IN02","IN03","IN04","IN05","GH01"]
		scene.profile.owned.assign(ids)
		scene.profile.team_ids.assign(ids)
		scene.profile.leader_id=ids[0]
		for id in ids:
			scene.profile.growth[id]=scene.Profile.default_growth()
			scene.profile.growth[id].level=70
		scene._load_team()
		scene._press(Vector2(362,178),0)
		scene._press(scene._adv_cat_rect(8).get_center(),0)
		if view!="law_list":
			var row=2 if view=="law_terrain" else (4 if view=="law_boss" else (3 if view=="law_enemy" else 0))
			scene._press(scene._adv_row(row).get_center(),0)
			scene._press(scene.ADV_START.get_center(),0)
			if view=="law_boss":
				scene.battle._load_floor(6)
				scene.battle.entry_marks(scene.model)
				scene.battle._apply_damage(scene.battle.enemy_hp)
				scene.battle.phase_entry_marks(scene.model)
				scene.battle.enemy.phase_locked=false
				scene._sync_display()
			if view=="law_enemy": scene.enemy_help=0
			scene.floor_banner=""

	if OS.get_environment("RELIC_VIEW").begins_with("gods_"):
		var view=OS.get_environment("RELIC_VIEW")
		if view in ["gods_album1","gods_album2"]:
			scene._press(scene.HOME_BAG.get_center(),0)
			scene.inventory_page=6 if view=="gods_album1" else 7
			scene.inventory_card=scene.catalog_cards[scene.inventory_page*15].id
		elif view=="gods_summon":
			scene._press(scene.HOME_SUMMON.get_center(),0)
			scene._press(scene.SUMMON_PAGE.get_center(),0)
		else:
			var prefix=view.trim_prefix("gods_team_").to_upper()
			var ids:Array[String]=[]
			for i in range(1,6): ids.append(prefix+"%02d"%i)
			ids.append("W001")
			scene.profile.owned.assign(ids)
			scene.profile.team_ids.assign(ids)
			for id in ids:
				scene.profile.growth[id]=scene.Profile.default_growth()
				scene.profile.growth[id].level=60
			scene.profile.leader_id=ids[0]
			scene._load_team()
			scene._press(scene.HOME_CHALLENGE.get_center(),0)
			scene._sync_display()

	if OS.get_environment("RELIC_VIEW").begins_with("polish_"):
		var view=OS.get_environment("RELIC_VIEW")
		if view=="polish_multi":
			scene.stage_region=0
			scene._reset_run()
		if view=="polish_cooldown":
			scene._press(Vector2(62,398),0)
		if view in ["polish_result","polish_home"]:
			scene.battle._load_floor(scene.battle.encounters.size()-1)
			scene.battle.outcome="won"
			scene.battle.run_turns=9
			scene.battle.run_max_combo=6
			await scene._finish_encounter()
			if view=="polish_home": scene._press(scene.RESULT_CONFIRM.get_center(),0)
		if view=="polish_defeat":
			scene.battle.outcome="lost"
			await scene._finish_encounter()
	if OS.get_environment("RELIC_VIEW").begins_with("artifact_"):
		var view=OS.get_environment("RELIC_VIEW")
		for i in range(1,13): scene.profile.award_adventure("M%02d"%i,{"won":true})
		for region in range(5):
			for difficulty in range(3): scene.profile.award_stage(region,difficulty)
		for i in range(1,6): scene.profile.award_adventure("X%02d"%i,{"won":true})
		scene._open_inventory()
		scene._press(scene.TEAM_BUTTON.get_center(),0)
		scene._press(scene.TEAM_ARTIFACT.get_center(),0)
		scene._press(scene._artifact_cell(0).get_center(),0)
		scene._press(scene.ARTIFACT_EQUIP.get_center(),0)
		if view!="artifact_catalog":
			scene._press(scene.ARTIFACT_BACK.get_center(),0)
			if view!="artifact_team":
				scene.inventory_open=false
				scene.team_open=false
				scene._press(scene.HOME_CHALLENGE.get_center(),0)
				scene.battle.artifact_energy=6
				if view=="artifact_cast": scene._press(scene.ARTIFACT_BUTTON.get_center(),0)
	if OS.get_environment("RELIC_VIEW").begins_with("chapter4_"):
		var view=OS.get_environment("RELIC_VIEW")
		for i in range(1,16): scene.profile.award_adventure("M%02d"%i,{"won":true})
		scene._press(scene.HOME_ADVENTURE.get_center(),0)
		scene._press(scene._adv_chapter_rect(3).get_center(),0)
		if view!="chapter4_list":
			scene._press(scene._adv_row(3).get_center(),0)
			scene.adventure_floor=5
			if view=="chapter4_boss":
				scene._press(scene.ADV_START.get_center(),0)
				scene.battle._load_floor(5)
				scene.battle.entry_marks(scene.model)
				scene._sync_display()
	if OS.get_environment("RELIC_VIEW")=="awakening":
		scene.home_open=true
		for i in range(1,9): scene.profile.award_adventure("M%02d"%i,{"won":true})
		scene._press(scene.HOME_ADVENTURE.get_center(),0)
		scene._press(scene._adv_cat_rect(7).get_center(),0)
	if OS.get_environment("RELIC_VIEW") in ["ascension","potential"]:
		scene.profile.gold=5000
		scene.profile.growth.W001.level=scene.profile.level_cap("W001")
		scene.profile.growth.W001.evolved=true
		scene.profile.growth.W001.valid_clears=15
		scene.profile.growth.W001.ascension=3
		if OS.get_environment("RELIC_VIEW")=="potential":
			scene.profile.ascend("W001")
			scene.profile.growth.W001.awakened_trial=true
			scene.profile.unlock_potential("W001")
		scene._open_inventory()
		scene.inventory_card="W001"
		scene.growth_open=true

	if OS.get_environment("RELIC_VIEW").begins_with("long_"):
		var view=OS.get_environment("RELIC_VIEW")
		for i in range(1,9): scene.profile.award_adventure("M%02d"%i,{"won":true})
		if view=="long_infinite":
			scene.profile.challenge_records.tower={"highest":30,"turns":60,"combo":8,"milestones":[5,10,15,20,25,30],"titles":["星塔探險者","元素征服者"]}
		scene._press(scene.HOME_ADVENTURE.get_center(),0)
		scene._press(scene._adv_cat_rect(6 if view=="long_infinite" else 5).get_center(),0)
		if not view in ["long_tower","long_infinite"]:
			scene._press(scene.ADV_START.get_center(),0)
			for i in range(1,10 if view=="long_boss" else 11):
				scene.battle.outcome="won"
				scene.battle.run_turns=i
				scene._finish_long_floor()
			if view=="long_resume": scene._suspend_long()
			if view=="long_result":
				scene._choose_long_rest(0)
				scene.battle.outcome="lost"
				scene._finish_long_floor()

	if OS.get_environment("RELIC_VIEW").begins_with("legacy_"):
		var view=OS.get_environment("RELIC_VIEW")
		for i in range(1,13):
			scene.profile.award_adventure("M%02d"%i,{"won":true})
		scene._press(scene.HOME_ADVENTURE.get_center(),0)
		scene._press(scene._adv_cat_rect(4).get_center(),0)
		if view=="legacy_boss":
			scene.profile.award_adventure("L01",{"won":true},scene.profile.begin_adventure("L01"))
			scene._press(scene._adv_chapter_rect(1).get_center(),0)
		if view!="legacy_list":
			scene._press(scene._adv_row(0).get_center(),0)
			if view=="legacy_codex":
				scene._press(scene.LEGACY_CARD_RECT.get_center(),0)
			elif view in ["legacy_boss","legacy_drop"]:
				scene._press(scene.ADV_START.get_center(),0)
				scene.battle._load_floor(scene.battle.encounters.size()-1)
				scene.battle.entry_marks(scene.model)
				scene._sync_display()
				if view=="legacy_drop":
					scene.profile.legacy_pity["L01"]=2
					scene.battle.outcome="won"
					await scene._finish_encounter()
	if OS.get_environment("RELIC_VIEW") in ["adventure_list","adventure_detail","adventure_battle","adventure_enemy"]:
		scene._press(scene.HOME_ADVENTURE.get_center(),0)
		if OS.get_environment("RELIC_VIEW")!="adventure_list":
			scene._press(scene._adv_cat_rect(3).get_center(),0)
			scene._press(scene._adv_row(4).get_center(),0)
			scene.adventure_floor=9
			if OS.get_environment("RELIC_VIEW") in ["adventure_battle","adventure_enemy"]:
				scene._press(scene.ADV_START.get_center(),0)
				scene.battle._load_floor(9)
				scene.battle.entry_marks(scene.model)
				scene._sync_display()
				if OS.get_environment("RELIC_VIEW")=="adventure_enemy":
					scene._press(scene._enemy_help_rect(0).get_center(),0)

	if OS.get_environment("RELIC_VIEW") in ["team_resonance","team_resonance_detail"]:
		var ids=["CE01","ME01","W001","F001","G001","L001"]
		for id in ids:
			if not id in scene.profile.owned:
				scene.profile.owned.append(id)
		scene.profile.team_ids.assign(ids)
		scene.profile.leader_id="CE01"
		scene.profile.choose_resonance("tide")
		scene._load_team()
		scene._press(scene.HOME_BAG.get_center(),0)
		scene._press(scene.TEAM_BUTTON.get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="team_resonance_detail":
			scene._press(scene._team_rule(7).get_center(),0)
	if OS.get_environment("RELIC_VIEW")=="expansion_summon":
		scene._press(scene.HOME_SUMMON.get_center(),0)
		scene._press(scene._summon_pool_rect(12).get_center(),0)
	if OS.get_environment("RELIC_VIEW")=="expansion_energy":
		scene.profile.owned.assign(["MC01","MC02","MC03","MC04","MC05","AS04"])
		scene.profile.team_ids.assign(scene.profile.owned)
		scene.profile.leader_id="MC01"
		scene._load_team()
		scene._press(scene.HOME_CHALLENGE.get_center(),0)
		scene.battle.energy.assign([3,2,1,0,2,0])
	if OS.get_environment("RELIC_VIEW")=="summon":
		scene._press(scene.HOME_SUMMON.get_center(),0)
		scene._press(scene._summon_pool_rect(5).get_center(),0)
		scene.profile.gold=500
		scene.profile.summon_rng.seed=2
		scene._press(scene.SUMMON_DRAW.get_center(),0)
		scene.summon_reveal_until=0.0
	if OS.get_environment("RELIC_VIEW") in ["inventory","growth","detail","filters","star_detail","expansion_detail","expansion_inventory"]:
		scene._press(scene.INVENTORY_RECT.get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="inventory":
			# Representative collection preview: two mythology unlocks, selected first card.
			for i in range(4):
				scene.profile.award_clear()
			scene.profile.summon("中國")
			scene.profile.summon("日本")
			scene._press(scene.INVENTORY_NEXT.get_center(),0)
			scene._press(scene.INVENTORY_NEXT.get_center(),0)
		if OS.get_environment("RELIC_VIEW") in ["filters","star_detail"]:
			scene._press(scene.FILTER_BUTTON.get_center(),0)
			scene._press(scene._filter_option_rect(3,10).get_center(),0)
			if OS.get_environment("RELIC_VIEW")=="star_detail":
				scene._press(scene.FILTER_DONE.get_center(),0)
				scene._press(scene._inventory_card_rect(0).get_center(),0)
		if OS.get_environment("RELIC_VIEW") in ["expansion_detail","expansion_inventory"]:
			scene.inventory_page=4
			scene._press(scene._inventory_page_tab_rect(4).get_center(),0)
			if OS.get_environment("RELIC_VIEW")=="expansion_detail":
				scene._press(scene._inventory_card_rect(10).get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="detail":
			scene.inventory_page=1
			scene._press(scene._inventory_card_rect(0).get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="growth":
			scene.profile.gold=100
			scene._press(scene.INVENTORY_GROWTH.get_center(),0)
	if OS.get_environment("RELIC_VIEW") in ["trial","trial_boss"]:
		scene._press(scene.HOME_TRIALS.get_center(),0)
		scene._press(scene._trial_region_rect(3).get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="trial_boss":
			scene._press(scene.TRIAL_START.get_center(),0)
	if OS.get_environment("RELIC_VIEW") in ["boss","trial_boss"]:
		scene.battle.outcome="floor_clear"
		scene.battle.advance_floor()
		scene.battle.outcome="floor_clear"
		scene.battle.advance_floor()
		scene._sync_display()
	if OS.get_environment("RELIC_VIEW") in ["advanced","phase"]:
		scene._press(scene.HOME_TRIALS.get_center(),0)
		scene._press(scene._trial_region_rect(1).get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="phase":
			scene.profile.award_stage(1,0)
			scene.profile.award_stage(1,1)
			scene._press(scene._trial_difficulty_rect(2).get_center(),0)
		scene._press(scene.TRIAL_START.get_center(),0)
		if OS.get_environment("RELIC_VIEW")=="phase":
			for i in range(2):
				scene.battle.outcome="floor_clear"
				scene.battle.advance_floor()
			scene.battle.enemy_hp=int(scene.battle.enemy.hp)/2
			scene.battle._phase_check()
			scene._sync_display()
		else:
			scene._press(scene._enemy_area(1).get_center(),0)
			scene.model.set_mark(7,scene.Board.Mark.FROZEN)
			scene.model.set_mark(13,scene.Board.Mark.LOCKED)
	if OS.get_environment("RELIC_VIEW")=="fantasy_combo":
		var fixture=JSON.parse_string(FileAccess.get_file_as_string("res://data/first_turn_puzzles.json"))["8"][0]
		scene.model.cells.assign(fixture.cells)
		for i in range(1,fixture.route.size()):
			scene.model.swap(int(fixture.route[i-1]),int(fixture.route[i]))
		scene._resolve()
		while scene.resolving and scene.combo<8:
			await process_frame
		if scene.combo<8:
			push_error("Expected actual eight first-wave combos")
			quit(1)
			return
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	if image==null or image.is_empty() or image.get_width()<400:
		push_error("Visual capture failed: missing rendered frame")
		quit(1)
		return
	var path=OS.get_environment("RELIC_SCREENSHOT_PATH")
	if path.is_empty():
		path="user://battle.png"
	var result=image.save_png(path)
	print("Visual capture: ",image.get_size()," / ",result)
	quit(0 if result==OK else 1)
