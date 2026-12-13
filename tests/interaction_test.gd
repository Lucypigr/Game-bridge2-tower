extends SceneTree
const MainScene=preload("res://main.tscn")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene=MainScene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	assert(scene.db_count==120)
	assert(scene.default_sounds.size()==14)
	assert(scene.default_sounds.match is AudioStreamWAV)
	assert(scene.default_sounds.match.data.size()>0)
	scene._press(scene.HOME_SETTINGS.get_center(),0)
	assert(scene.settings_open)
	scene._press(scene.SOUND_RECT.get_center(),0)
	assert(not scene.sound_enabled)
	scene._press(scene.SOUND_RECT.get_center(),0)
	assert(scene.sound_enabled)
	scene._press(scene.SETTINGS_CLOSE.get_center(),0)
	assert(not scene.settings_open)
	assert(scene.battle.team.size()==6)
	assert(scene.GEM_ART.size()==6 and scene.HERO_ART.size()==120)
	for tex in scene.GEM_ART:
		assert(tex.get_width()>64)
	for card in scene.catalog_cards:
		assert(scene.HERO_ART.has(card.id))
		assert(scene.HERO_ART[card.id].get_width()>=300)
		assert(scene.FULL_HERO_ART.has(card.id) and scene._full_hero_texture(card.id).get_height()>=350)
	assert(scene.ENEMY_ARTS.size()==3 and scene.ENEMY_ARTS[0]!=scene.ENEMY_ARTS[1])
	assert(scene.music_player.stream is AudioStreamOggVorbis and scene.music_player.stream.loop)
	for stream in scene.default_sounds.values():
		assert(stream is AudioStreamWAV and stream.data.size()>100)
	assert(scene.ARENA_ART.get_width()>500)
	assert(scene.UI_FONT.has_char(0x661f))
	assert(scene.home_open and not scene.challenge_started)
	assert(scene.battle.leader_enabled and not scene.battle.leader_effects().is_empty())
	assert(scene.battle.team[scene.battle.leader_index].id==scene.profile.leader_id)
	scene._press(scene._center(0),0)
	assert(scene.selected==-1 and scene.home_open)
	scene._press(scene.HOME_BAG.get_center(),0)
	assert(scene.inventory_open and scene.home_open)
	# Pick an equipped teammate as leader, persist the choice, then restore the initial leader.
	scene._press(scene._inventory_team_rect(1).get_center(),0)
	scene._press(scene.DETAIL_PREVIEW.get_center(),0)
	assert(scene.detail_card=="F001")
	scene._press(scene.DETAIL_LEADER.get_center(),0)
	assert(scene.profile.leader_id=="F001" and scene.battle.leader_index==1)
	assert(scene.profile.snapshot().leader=="F001")
	var saved_leader=scene.profile.snapshot()
	assert(scene.profile.restore(saved_leader))
	scene._load_team()
	assert(scene.battle.leader_index==1)
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	scene._press(scene._inventory_team_rect(0).get_center(),0)
	scene._press(scene.DETAIL_PREVIEW.get_center(),0)
	scene._press(scene.DETAIL_LEADER.get_center(),0)
	assert(scene.profile.leader_id=="W001" and scene.battle.leader_index==0)
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	print("PASS: leader selection and immediate battle update")
	scene._press(scene.INVENTORY_NEXT.get_center(),0)
	assert(scene.inventory_page==1 and scene.inventory_card=="MY01")
	scene._press(scene._inventory_card_rect(14).get_center(),0)
	assert(scene.inventory_card=="MY15" and not scene._can_equip())
	assert(scene.detail_card=="MY15")
	var before_detail=scene.profile.snapshot()
	scene._press(scene.INVENTORY_NEXT.get_center(),0)
	assert(scene.detail_card=="MY15" and scene.inventory_page==1)
	scene._press(scene.DETAIL_LEADER.get_center(),0)
	assert(scene.profile.leader_id=="W001")
	assert(scene.profile.snapshot()==before_detail)
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	assert(scene.detail_card.is_empty() and scene.inventory_card=="MY15")
	scene._press(scene.INVENTORY_PREV.get_center(),0)
	assert(scene.inventory_page==0)
	assert(scene._inventory_page_series(1)==["希臘","埃及","北歐"])
	scene._press(scene._inventory_page_tab_rect(1).get_center(),0)
	assert(scene.inventory_page==1 and scene.inventory_card=="MY01")
	scene._press(scene._inventory_card_rect(10).get_center(),0)
	assert(scene.detail_card=="MY11" and scene.profile.catalog[scene.detail_card].series=="北歐")
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	scene._press(scene._inventory_page_tab_rect(0).get_center(),0)
	assert(scene.inventory_page==0)
	print("PASS: direct mythology collection tab and unowned Norse portrait")

	# Visit each actual card tile once, including all unowned cards.
	var seen=[]
	for page in range(scene._page_count()):
		if page==4: scene._press(scene.INVENTORY_NEXT.get_center(),0)
		scene._press(scene._inventory_page_tab_rect(page).get_center(),0)
		for i in range(mini(15,scene.catalog_cards.size()-page*15)):
			scene._press(scene._inventory_card_rect(i).get_center(),0)
			assert(not scene.detail_card.is_empty() and not scene.detail_card in seen)
			seen.append(scene.detail_card)
			assert(not scene.profile.acquisition_for(scene.detail_card).is_empty())
			scene._press(scene.DETAIL_CLOSE.get_center(),0)
	assert(seen.size()==120)
	# Apply each choice through the same touch hitboxes players use.
	for group in range(scene.FILTER_OPTIONS.size()):
		for index in range(1,scene.FILTER_OPTIONS[group].size()):
			scene._press(scene.FILTER_BUTTON.get_center(),0)
			assert(scene.filter_open)
			scene._press(scene.FILTER_RESET.get_center(),0)
			scene._press(scene._filter_option_rect(group,index).get_center(),0)
			scene._press(scene.FILTER_DONE.get_center(),0)
			assert(not scene.filter_open and scene.inventory_page==0)
			var expected=[]
			for card in scene.catalog_cards:
				var match_filter=false
				match group:
					0: match_filter=(card.id in scene.profile.owned)==(index==1)
					1: match_filter=card.element==scene.Battle.ELEMENTS[index-1]
					2: match_filter=card.race==scene.FILTER_RACES[index-1]
					3: match_filter=scene.profile.series_for(card.id)==scene.FILTER_OPTIONS[group][index]
					4: match_filter=scene.profile.rarity_for(card.id)==index+2
				if match_filter:
					expected.append(card)
			assert(scene._filtered_cards()==expected)
			if expected.is_empty():
				assert(scene.inventory_card=="" and not scene._can_equip())
			else:
				scene._press(scene._inventory_card_rect(0).get_center(),0)
				assert(scene.detail_card==expected[0].id)
				scene._press(scene.DETAIL_CLOSE.get_center(),0)
	scene._press(scene.FILTER_BUTTON.get_center(),0)
	scene._press(scene.FILTER_RESET.get_center(),0)
	scene._press(scene._filter_option_rect(0,2).get_center(),0)
	scene._press(scene._filter_option_rect(1,3).get_center(),0)
	scene._press(scene._filter_option_rect(3,10).get_center(),0)
	scene._press(scene.FILTER_DONE.get_center(),0)
	assert(scene._filtered_cards().size()==1 and scene.inventory_card=="AS03")
	scene._press(scene.FILTER_BUTTON.get_center(),0)
	scene._press(scene.FILTER_RESET.get_center(),0)
	scene._press(scene.FILTER_DONE.get_center(),0)
	assert(scene._filtered_cards().size()==120)
	print("PASS: all 120 card touch entries, every filter option, combined filters and empty results")

	scene._press(scene.INVENTORY_CLOSE.get_center(),0)

	var before_summon=scene.profile.snapshot()
	scene._press(scene.HOME_SUMMON.get_center(),0)
	assert(scene.summon_open and scene.home_open)
	for series in ["希臘","埃及","北歐","中國","日本","魔族","龍族","旅者","黑金","凱爾特","美索不達米亞","星界機械","荒野獸靈","印度","人族遠征軍","原初龍裔","深淵契約","幻境妖靈"]:
		var pool_index=scene.profile.SUMMON_POOLS.find(series)
		assert(pool_index>=0)
		if pool_index>=14 and scene.summon_pool_page==0: scene._press(scene.SUMMON_PAGE.get_center(),0)
		scene._press(scene._summon_pool_rect(pool_index).get_center(),0)
		assert(scene.summon_pool==pool_index)
		var candidates=scene.profile.summon_candidates(series)
		assert(candidates.size()==(10 if series=="希臘" else 9 if series=="旅者" else 5))
		for id in candidates:
			assert(scene.profile.summon_pool_for(id)==series and not scene.profile.catalog[id].get("trial_exclusive",false))
		var before_pool=scene.profile.snapshot()
		scene.profile.gold=500
		var myth_id=scene.profile.summon(series)
		assert(myth_id in candidates and myth_id in scene.profile.owned)
		assert(scene.profile.restore(before_pool))
	assert(scene.profile.summon_candidates("星界").is_empty())
	for id in scene.profile.summon_candidates("全部"):
		assert(not scene.profile.catalog[id].get("black_gold",false) and not scene.profile.catalog[id].get("trial_exclusive",false))
	print("PASS: every dedicated summon pool and restricted rewards")
	if scene.summon_pool_page==1: scene._press(scene.SUMMON_PAGE.get_center(),0)
	scene._press(scene._summon_pool_rect(1).get_center(),0)
	assert(scene.summon_pool==1)
	scene._press(scene.SUMMON_DRAW.get_center(),0)
	assert(scene.summon_card.begins_with("CN") and scene.profile.owned.size()==7)
	var drawn=scene.summon_card
	scene._press(scene.SUMMON_DRAW.get_center(),0)
	assert(scene.profile.owned.size()==7)
	await create_timer(0.8).timeout
	scene._press(scene.DETAIL_SUMMON.get_center(),0)
	assert(scene.detail_card==drawn)
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	assert(scene.summon_open and scene.detail_card.is_empty())
	scene._press(scene.SUMMON_BAG.get_center(),0)
	assert(scene.inventory_open and not scene.summon_open and scene.inventory_card==drawn and scene.inventory_page==2)
	scene._press(scene.INVENTORY_EQUIP.get_center(),0)
	assert(scene.profile.team_ids[0]==drawn)
	scene._press(scene.INVENTORY_CLOSE.get_center(),0)
	assert(scene.profile.restore(before_summon))
	scene._load_team()
	scene._sync_display()
	print("PASS: summon screen, free draw, rapid tap protection, collection page and equipped hero")
	for card in scene.catalog_cards:
		assert(scene.FULL_HERO_ART.has(card.id))
		assert(scene.DETAIL_RACES.has(card.race))
		assert(not scene._detail_effect_lines(card.active_skill.effects,"").has("效果資訊尚未提供"))
		assert(not scene._detail_effect_lines(card.get("passive_skill",{}).get("effects",[]),"無被動技能").has("效果資訊尚未提供"))
		assert(not card.leader_skill.effects.is_empty())
		assert(not scene._detail_effect_lines(card.leader_skill.effects,"").has("效果資訊尚未提供"))
		for line in scene._detail_effect_lines(card.leader_skill.effects,"")+scene._detail_effect_lines(card.active_skill.effects,"") + [card.active_skill.name,card.leader_skill.name] if str(card.id).begins_with("JP") or str(card.id).begins_with("CN") or card.get("series","")=="北歐" or str(card.id).begins_with("BG") else scene._detail_effect_lines(card.leader_skill.effects,""):
			for ch in line:
				assert(scene.UI_FONT.has_char(ch.unicode_at(0)))
		assert(scene._detail_effect_lines(card.active_skill.effects,"").size()+scene._detail_effect_lines(card.leader_skill.effects,"").size()+scene._detail_effect_lines(card.get("passive_skill",{}).get("effects",[]),"無被動技能").size()<=10)
	print("PASS: all card portraits, races and skill descriptions")

	scene._press(scene.HOME_TRIALS.get_center(),0)
	assert(scene.trial_open)
	scene._press(scene._trial_region_rect(4).get_center(),0)
	scene._press(scene._trial_difficulty_rect(2).get_center(),0)
	scene._press(scene.TRIAL_START.get_center(),0)
	assert(scene.trial_open and scene.home_open)
	scene._press(scene._trial_difficulty_rect(3).get_center(),0)
	scene._press(scene.TRIAL_START.get_center(),0)
	assert(scene.trial_open and scene.home_open)
	scene._press(scene._trial_difficulty_rect(0).get_center(),0)
	scene._press(scene.TRIAL_START.get_center(),0)
	assert(not scene.home_open and scene.stage_region==4 and scene.battle.enemy.element==4)
	scene._press(scene.HOME_RECT.get_center(),0)
	scene._press(scene.HOME_TRIALS.get_center(),0)
	scene._press(scene.TRIAL_TUTORIAL.get_center(),0)
	assert(not scene.home_open and scene.stage_region==-1)
	scene._press(scene.HOME_RECT.get_center(),0)
	print("PASS: trial screen, locked difficulty, stage selection and tutorial return")
	scene._press(scene.HOME_CHALLENGE.get_center(),0)
	assert(not scene.home_open and scene.challenge_started)
	assert(scene.TOWER_ART.get_height()>600)
	scene.model.reset(42)
	var before=scene.model.cells.duplicate()
	scene._press(scene._center(0),0)
	scene._move(scene._center(5))
	assert(scene.selected==5)
	assert(scene.model.cells[5]==before[0])
	for i in range(5):
		assert(scene.model.cells[i]==before[i+1])
	scene._finish_drag()
	assert(scene.turns==1)
	var elapsed=0
	while scene.resolving and elapsed<200:
		await create_timer(0.05).timeout
		elapsed+=1
	assert(not scene.resolving)
	assert(scene.model.cells.size()==30)
	assert(not scene.model.cells.has(-1))
	assert(scene.model.matches().is_empty())
	scene._press(scene._center(0),0)
	scene._finish_drag()
	assert(scene.turns==1)
	assert(scene.battle.cooldown==1)
	var resume_cells=scene.model.cells.duplicate()
	scene._press(scene.HOME_RECT.get_center(),0)
	assert(scene.home_open and scene.turns==1)
	scene._press(scene.HOME_TOWER.get_center(),0)
	assert(not scene.home_open and scene.model.cells==resume_cells and scene.turns==1)
	print("PASS: tower entry, inventory, leader bonuses and battle resume")
	# Force a deterministic intersecting match, then observe real fall animations.
	scene.model.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
	scene._resolve()
	var waits=0
	while scene.drops.is_empty() and waits<40:
		await create_timer(0.025).timeout
		waits+=1
	assert(not scene.drops.is_empty())
	assert(scene.combo>=1)
	assert(scene.resolving)
	var falling: int=scene.drops.keys()[0]
	assert(scene._orb_position(falling).y < scene._center(falling).y)
	scene._press(scene._center(0),0)
	assert(scene.selected==-1)
	var animated={}
	while scene.resolving and waits<400:
		await create_timer(0.025).timeout
		if scene.active_attacker>=0:
			animated[scene.active_attacker]=true
			assert(scene.resolving)
		waits+=1
	assert(not scene.resolving)
	for i in range(scene.battle.last.member_hits.size()):
		assert(animated.has(i)==(scene.battle.last.member_hits[i]>0))
	assert(scene.shown_damage==scene.battle.last.damage)
	assert(scene.shown_enemy_hp==scene.battle.enemy_hp)
	assert(scene.shown_team_hp==scene.battle.hp)
	print("PASS: default audio, mute, sequential attack and display synchronization")
	assert(scene.drops.is_empty())
	assert(not scene.model.cells.has(-1))
	assert(scene.model.matches().is_empty())
	assert(scene.battle.last.damage>0)
	scene.battle.reset()
	scene.battle.hp=900
	scene.battle.skill_cd[0]=5
	for floor in range(3):
		scene.battle.enemy_hp=1
		scene.model.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
		scene._resolve()
		waits=0
		var observed_clear=false
		while scene.resolving and waits<480:
			await create_timer(0.025).timeout
			if scene.battle.outcome=="floor_clear":
				observed_clear=true
				scene._press(scene._center(0),0)
				assert(scene.selected==-1)
			waits+=1
		assert(not scene.resolving)
		if floor<2:
			assert(observed_clear and scene.battle.floor_index==floor+1 and scene.battle.outcome=="active")
			assert(scene.shown_enemy_hp==scene.battle.enemy.hp and scene.battle.skill_cd[0]==4-floor)
	print("PASS: automatic floor transitions, locked input and preserved cooldown")
	assert(scene.battle.outcome=="won")
	assert(scene.profile.clears==1 and scene.profile.gold==100 and "W003" in scene.profile.owned)
	assert(scene.profile.state_for("W001").level==3)
	await scene._finish_encounter()
	assert(scene.profile.clears==1)
	scene._press(scene._center(0),0)
	assert(scene.selected==-1)
	scene._press(scene.RESULT_CONFIRM.get_center(),0)
	assert(scene.home_open and scene.result_data.is_empty())
	scene.home_input_unlock=0.0
	scene._press(scene.HOME_CHALLENGE.get_center(),0)
	assert(scene.battle.outcome=="active" and scene.turns==0 and scene.battle.hp==scene.battle.max_hp)
	assert(scene.UI_FONT.has_char(0x51b7) and scene.UI_FONT.has_char(0x65bd))
	scene.model.reset(17)
	scene.model.cells[0]=1
	scene.battle.skill_cd.fill(0) # Ready-skill UI fixture.
	var snapshot=scene.model.cells.duplicate()
	scene._press(Vector2(62,398),0)
	assert(scene.skill_index==0)
	var before_card_cd=scene.battle.skill_cd.duplicate()
	scene._press(scene.DETAIL_SKILL.get_center(),0)
	assert(scene.detail_card==str(scene.battle.team[0].id))
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.battle.skill_cd==before_card_cd and not scene.detail_card.is_empty())
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	assert(scene.skill_index==0 and scene.detail_card.is_empty())
	scene._press(scene._center(0),0)
	assert(scene.selected==-1 and scene.model.cells==snapshot)
	scene._press(scene.SKILL_CLOSE.get_center(),0)
	assert(scene.skill_index==-1 and scene.battle.skill_cd[0]==0)
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.skill_index==-1 and scene.battle.skill_cd[0]==5)
	assert(scene.model.cells!=snapshot and scene.turns==0 and not scene.resolving)
	scene._press(Vector2(62,398),0)
	snapshot=scene.model.cells.duplicate()
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.skill_index==0 and scene.model.cells==snapshot)
	scene._press(scene.SKILL_CLOSE.get_center(),0)
	scene._press(Vector2(226,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.skill_index==2 and scene.battle.skill_cd[2]==0)
	scene._press(scene.SKILL_CLOSE.get_center(),0)
	scene.battle.hp=1000
	scene._press(Vector2(226,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.shown_team_hp==mini(scene.battle.max_hp,1000+roundi(scene.battle.max_hp*0.22)) and scene.skill_index==-1)
	print("PASS: skill modal, cancel, input lock, cast, cooldown rejection and immediate heal")
	scene._press(scene.INVENTORY_RECT.get_center(),0)
	assert(scene.inventory_open)
	scene._press(scene._inventory_card_rect(2).get_center(),0)
	assert(scene.inventory_card=="W003" and not scene._can_equip())
	assert(scene.detail_card=="W003")
	assert(not scene._can_choose_leader("W003"))
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	scene._press(scene.INVENTORY_CLOSE.get_center(),0)
	scene._press(scene.RESET_RECT.get_center(),0)
	scene._press(scene.INVENTORY_RECT.get_center(),0)
	scene._press(scene._inventory_card_rect(2).get_center(),0)
	assert(scene.detail_card=="W003")
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	assert(scene._can_equip())
	scene._press(scene.INVENTORY_EQUIP.get_center(),0)
	assert(scene.profile.team_ids[0]=="W003" and scene.battle.team[0].id=="W003")
	scene._press(scene.INVENTORY_GROWTH.get_center(),0)
	assert(scene.growth_open)
	var previous_hp: int=scene.battle.max_hp
	scene._press(scene.GROWTH_TRAIN.get_center(),0)
	assert(scene.profile.gold==75 and scene.profile.state_for("W003").level==3 and scene.battle.max_hp>previous_hp)
	scene._press(scene.GROWTH_EVOLVE.get_center(),0)
	assert(not scene.growth_confirm and not scene.profile.state_for("W003").evolved)
	scene.profile.gold=600
	scene.profile.add_xp("W003",1000000)
	scene._press(scene.GROWTH_EVOLVE.get_center(),0)
	assert(scene.growth_confirm and scene.profile.gold==600)
	scene._press(scene.GROWTH_EVOLVE.get_center(),0)
	assert(scene.profile.state_for("W003").evolved and scene.profile.gold==100 and not scene.growth_confirm)
	scene._press(scene.GROWTH_CLOSE.get_center(),0)
	assert(not scene.growth_open)
	print("PASS: growth UI purchase, stat update, max-level gate and evolution confirmation")
	scene._press(scene.INVENTORY_CLOSE.get_center(),0)
	assert(not scene.inventory_open)
	scene.battle.skill_cd[0]=0
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.battle.skill_cd[0]==8 and scene.battle.cooldown==3)
	print("PASS: clear reward once, collection UI, battle lock, equip and new card skill")
	print("PASS: resolved combat, victory input lock, encounter reset")
	print("PASS: forced match, moving fall coordinates, input lock, stable board")
	print("PASS: card data load, rapid drag across five swaps, release, settlement, tap")
	# Real scene path: select an owned Greek card, cast skyfall and resolve a seeded board.
	scene._reset_run()
	if not "MY02" in scene.profile.owned:
		scene.profile.owned.append("MY02")
		scene.profile.growth["MY02"]=scene.Profile.default_growth()
	assert(scene.profile.equip(0,"MY02"))
	assert(scene.profile.leader_id=="MY02" or scene.profile.choose_leader("MY02"))
	scene._reset_run()
	scene.battle.skill_cd.fill(0) # Ready-skill UI fixture.
	scene.model.reset(42)
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.battle.buffs.any(func(buff): return buff.type=="skyfall_buff"))
	scene.model.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
	var greek_before=scene.turns
	scene._resolve()
	var greek_wait=0
	while scene.resolving and greek_wait<400:
		await create_timer(0.05).timeout
		greek_wait+=1
	assert(not scene.resolving and scene.turns==greek_before+1)
	assert(scene.model.cells.size()==30 and scene.model.matches().is_empty())
	assert(scene.battle.buffs.any(func(buff): return buff.type=="skyfall_buff" and buff.turns==1))
	print("PASS: Greek leader and skyfall cast in the real scene")
	# Select an Egyptian leader and activate the real battle skill control.
	scene._reset_run()
	if not "MY06" in scene.profile.owned:
		scene.profile.owned.append("MY06")
		scene.profile.growth["MY06"]=scene.Profile.default_growth()
	assert(scene.profile.equip(0,"MY06"))
	assert(scene.profile.leader_id=="MY06" or scene.profile.choose_leader("MY06"))
	scene._reset_run()
	scene.battle.skill_cd.fill(0) # Ready-skill UI fixture.
	scene.model.reset(42)
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	var egypt_wait=0
	while scene.resolving and egypt_wait<120:
		await create_timer(0.05).timeout
		egypt_wait+=1
	assert(not scene.resolving)
	assert(scene.battle.skill_cd[0]>0)
	assert(scene.battle.buffs.any(func(buff): return buff.type=="guard_pierce"))
	print("PASS: Egyptian leader and piercing skill in the real scene")
	# Real board settlement measures two separate water groups, not merely six orbs.
	if not "JP02" in scene.profile.owned:
		scene.profile.owned.append("JP02")
		scene.profile.growth["JP02"]=scene.Profile.default_growth()
	assert(scene.profile.equip(0,"JP02"))
	assert(scene.profile.leader_id=="JP02" or scene.profile.choose_leader("JP02"))
	scene._reset_run()
	scene.battle.skill_cd.fill(0) # Ready-skill UI fixture.
	scene.model.reset(42)
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.battle.buffs.any(func(buff): return buff.type=="attack_buff" and buff.has("condition")))
	scene.model.cells.assign([0,0,0,1,2,3,1,2,3,4,5,1,2,3,4,0,0,0,3,4,5,1,2,3,4,5,1,2,3,4])
	assert(scene.model.matches().size()==2)
	var shrine_turn=scene.turns
	scene._resolve()
	var shrine_wait=0
	while scene.resolving and shrine_wait<400:
		await create_timer(0.05).timeout
		shrine_wait+=1
	assert(not scene.resolving and scene.turns==shrine_turn+1)
	assert(is_equal_approx(scene.battle.last.leader_multipliers[0],1.5*1.65))
	assert(scene.battle.buffs.is_empty())
	print("PASS: Japanese shrine separate water groups and conditional active skill in the real scene")

	# Select the Chinese streak leader and cast through the real skill control.
	if not "CN01" in scene.profile.owned:
		scene.profile.owned.append("CN01")
		scene.profile.growth["CN01"]=scene.Profile.default_growth()
	assert(scene.profile.equip(0,"CN01"))
	assert(scene.profile.leader_id=="CN01" or scene.profile.choose_leader("CN01"))
	scene._reset_run()
	scene.battle.skill_cd.fill(0) # Ready-skill UI fixture.
	scene.model.reset(42)
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.battle.buffs.any(func(buff): return buff.type=="extra_attack" and buff.turns==2))
	assert(scene.battle.leader_streak_progress().current==0)
	scene.model.cells.assign([3,3,3,1,2,0,1,2,0,4,5,1,2,0,4,1,2,3,0,4,5,1,2,3,4,5,1,2,3,4])
	var five_turn=scene.turns
	scene._resolve()
	var five_wait=0
	while scene.resolving and five_wait<400:
		await create_timer(0.05).timeout
		five_wait+=1
	assert(not scene.resolving and scene.turns==five_turn+1)
	assert(scene.battle.leader_streak_progress().current==1)
	assert(scene.battle.buffs.any(func(buff): return buff.type=="extra_attack" and buff.turns==1))
	print("PASS: Chinese streak indicator and two-turn follow-up skill in real scene")

	# Equip four dark cards, use Odin's real active control and settle enhanced orbs.
	for id in ["MY11","D001","D002","D003"]:
		if not id in scene.profile.owned:
			scene.profile.owned.append(id)
			scene.profile.growth[id]=scene.Profile.default_growth()
	# Build a legal unique six-card team using existing profile API.
	var dark_team=["MY11","D002","D003","D001","L001","W002"]
	for i in range(dark_team.size()):
		if scene.profile.team_ids[i]!=dark_team[i]:
			assert(scene.profile.equip(i,dark_team[i]))
	assert(scene.profile.leader_id=="MY11" or scene.profile.choose_leader("MY11"))
	scene._reset_run()
	scene.battle.skill_cd.fill(0) # Ready-skill UI fixture.
	scene.model.reset(42)
	scene.model.cells.assign([4,4,4,1,2,3,1,2,3,4,5,1,2,3,4,1,2,3,3,4,5,1,2,3,4,5,1,2,3,4])
	scene._press(Vector2(62,398),0)
	scene._press(scene.SKILL_CAST.get_center(),0)
	assert(scene.model.mark_at(0)==scene.Board.Mark.ENHANCED)
	assert(is_equal_approx(scene.battle._rune_power_bonus(4),0.15))
	var rune_turn=scene.turns
	scene._resolve()
	var rune_wait=0
	while scene.resolving and rune_wait<400:
		await create_timer(0.05).timeout
		rune_wait+=1
	assert(not scene.resolving and scene.turns==rune_turn+1)
	assert(is_equal_approx(scene.battle.last.leader_multipliers[0],1.65*1.5))
	assert(scene.battle.buffs.is_empty())
	print("PASS: Norse four dark team, enhance active and rune leader in real scene")

	# Regression: a turn starting with twelve holes must refill even without a match.
	scene._reset_run()
	scene.model.reset(713)
	for i in range(12):
		scene.model.cells[i]=-1
	assert(not scene.model.is_full())
	scene._resolve()
	var refill_wait=0
	while scene.resolving and refill_wait<400:
		await create_timer(0.05).timeout
		refill_wait+=1
	assert(not scene.resolving and scene.model.is_full())
	assert(scene.model.matches().is_empty() and scene.drops.is_empty())
	print("PASS: twelve empty cells restored before next turn")
	# Open a new endgame stage through the UI and complete a playable five-floor
	# run with controlled enemy HP; real combat settlement and rewards remain active.
	for d in range(3):
		scene.profile.award_stage(0,d)
	scene.battle.outcome="lost"
	scene.home_open=true
	scene._press(scene.HOME_TRIALS.get_center(),0)
	scene._press(scene._trial_region_rect(0).get_center(),0)
	scene._press(scene._trial_difficulty_rect(3).get_center(),0)
	scene._press(scene.TRIAL_START.get_center(),0)
	assert(scene.stage_region==0 and scene.stage_difficulty==3 and scene.battle.encounters.size()==5)
	for floor in range(5):
		for enemy_index in range(scene.battle.enemies.size()):
			scene.battle.select_target(enemy_index)
			scene.battle.enemy_hp=1
			scene.battle._save_target()
		scene.model.reset(42)
		scene.model.cells.assign([4,4,4,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
		scene._resolve()
		var ticks=0
		while scene.resolving and ticks<400:
			await create_timer(0.025).timeout
			ticks+=1
		assert(not scene.resolving and scene.model.is_full() and scene.drops.is_empty())
		if floor<4:
			assert(scene.battle.floor_index==floor+1 and scene.battle.outcome=="active")
	assert(scene.battle.outcome=="won" and "AS01" in scene.profile.owned and scene.profile.stage_completed(0,3))
	print("PASS: Star trial UI, five real floor transitions, full board and exclusive reward")
	scene.stop_asset_sounds()
	scene.queue_free()
	await process_frame
	quit()
