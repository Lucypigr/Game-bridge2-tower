extends "res://tests/adventure_test.gd"
const C=preload("res://scripts/challenge.gd")

func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var floors=range(1,51).map(func(i):return C.floor_config("tower",i,0))
	check(floors.size()==50 and cards.size()==120 and A.all().filter(func(s): return s.category!="awakening").size()==39,"preserved data and 50 tower floors")
	var ids={}
	for i in range(50):
		var f=floors[i]
		check(f.id=="T%02d"%(i+1) and f.boss==((i+1)%5==0) and not ids.has(f.id),"fixed floor identity")
		ids[f.id]=true
		for u in [f]+f.get("allies",[])+f.get("phases",[]):
			check(u.hp>0 and u.attack>0 and u.period>0 and u.art!="","valid encounter")
	check(floors[49].phases.size()==2,"final three phases")
	for i in range(1,151):
		var f=C.floor_config("infinite",i,731)
		check(f==C.floor_config("infinite",i,731) and f.id=="I%d"%i,"deterministic generation")
		check(f.boss==(i%5==0),"boss cadence")
		for unit in [f]+f.get("allies",[])+f.get("phases",[]):
			check(unit.hp<=C.HP_CAP and unit.attack<=C.ATK_CAP and unit.defense<=C.DEF_CAP,"numeric bounds")
			var types=[]
			for guard in unit.guards: types.append(guard.type)
			check(not ("forbid" in types and "first_element" in types) and types.size()<=2,"compatible shields")
	var far=C.floor_config("infinite",100000000,9)
	check(far.hp<=C.HP_CAP and far.attack<=C.ATK_CAP,"extreme floor safety")
	var p=P.new()
	p.setup(cards)
	check(not p.challenge_unlocked("tower") and not p.challenge_unlocked("infinite"),"locked initially")
	for i in range(1,9): p.award_adventure("M%02d"%i,{"won":true})
	check(p.challenge_unlocked("tower") and p.begin_long_challenge("tower",42) and not p.begin_long_challenge("tower",43),"unlock, exclusive run")
	var b=fight(P.STARTERS,[p.challenge_run.config],20)
	var board=Board.new()
	board.reset(42)
	b.hp=1000
	b.skill_cd.assign([4,3,2,1,0,5])
	b.energy[0]=2
	b.shield_turns=2
	b.shield_fraction=.4
	b.run_turns=7
	b.run_max_combo=6
	board.set_mark(1,Board.Mark.BURNING)
	p.challenge_run.state=C.capture(b,board)
	var restored=P.new()
	restored.setup(cards)
	check(restored.restore(JSON.parse_string(JSON.stringify(p.snapshot()))) and not restored.challenge_run.is_empty(),"JSON checkpoint restore")
	var b2=fight(P.STARTERS,[restored.challenge_run.config],20)
	var board2=Board.new()
	C.restore_state(b2,board2,restored.challenge_run.state)
	check(C.capture(b,board)==C.capture(b2,board2) and board.rng.randi()==board2.rng.randi(),"all resources and RNG restored")
	b.outcome="won"
	check(p.settle_long_floor(b,board) and not p.settle_long_floor(b,board),"floor exactly once")
	var h=b.hp
	var cd=b.skill_cd.duplicate()
	var energy_values=b.energy.duplicate()
	var marks=board.marks.duplicate()
	check(b.advance_challenge_floor(floors[1]) and b.hp==h and b.skill_cd==cd and b.energy==energy_values and b.shield_turns==2 and board.marks==marks and b.run_turns==7,"battle continuity")
	# Scene routes, save/reload from start, milestone transactions, rest, and end.
	var scene=Scene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	for i in range(1,9): scene.profile.award_adventure("M%02d"%i,{"won":true})
	scene._press(scene.HOME_ADVENTURE.get_center(),0)
	scene._press(scene._adv_cat_rect(5).get_center(),0)
	scene._press(scene.ADV_START.get_center(),0)
	check(scene.long_mode=="tower" and scene.profile.challenge_run.floor==1 and scene._growth_locked(),"actual menu route and lock")
	var rng_before=scene.model.rng.state
	var hp_before=scene.battle.hp
	scene.battle.hp-=20
	scene._suspend_long()
	scene._resume_long()
	check(scene.battle.hp==hp_before and scene.model.rng.state==rng_before,"resume start checkpoint")
	for i in range(1,11):
		scene.battle.outcome="won"
		scene.battle.run_turns=i
		scene._finish_long_floor()
	check(scene.profile.challenge_run.phase=="rest" and scene.profile.challenge_records.tower.highest==10 and "星塔探險者" in scene.profile.challenge_records.tower.titles,"10 milestone and title")
	var gold=scene.profile.gold
	scene._finish_long_floor()
	check(scene.profile.gold==gold,"duplicate rest event no award")
	scene._suspend_long()
	scene._resume_long()
	check(scene.profile.challenge_run.phase=="rest","rest reload")
	scene.battle.skill_cd.fill(5)
	scene._choose_long_rest(1)
	check(scene.profile.challenge_run.floor==11 and scene.battle.skill_cd[0]==2 and 10 in scene.profile.challenge_run.rests,"rest applied once")
	scene._choose_long_rest(0)
	check(scene.profile.challenge_run.floor==11,"rest repeated ignored")
	scene.battle.outcome="lost"
	scene._finish_long_floor()
	check(scene.profile.challenge_run.is_empty() and scene.profile.challenge_records.tower.highest==10 and scene.profile.gold==gold,"loss no reward or advance")
	# Complete both modes through the actual scene settlement path (forced
	# outcomes are used only to isolate the transaction logic).
	scene._suspend_long()
	scene._start_long("tower")
	for i in range(1,51):
		scene.battle.outcome="won"
		scene.battle.run_turns=i
		scene._finish_long_floor()
		if scene.profile.challenge_run.get("phase","")=="rest":
			scene._choose_long_rest(i%3)
	check(scene.profile.challenge_run.is_empty() and scene.profile.challenge_records.tower.highest==50 and scene.profile.challenge_records.tower.milestones.size()==10 and "終焉挑戰者" in scene.profile.challenge_records.tower.titles and scene.profile.challenge_unlocked("infinite"),"tower completion and unlock")
	scene._suspend_long()
	scene._start_long("infinite")
	for i in range(1,102):
		scene.battle.outcome="won"
		scene.battle.run_turns=i
		scene._finish_long_floor()
		if scene.profile.challenge_run.get("phase","")=="rest":
			scene._choose_long_rest(i%3)
	check(scene.profile.challenge_run.floor==102 and scene.profile.challenge_records.infinite.highest==101 and scene.profile.challenge_records.infinite.milestones.size()==10 and "無盡之冠" in scene.profile.challenge_records.infinite.titles,"infinite continues past 100")
	var original_config=scene.profile.challenge_run.config.duplicate(true)
	var path="user://challenge_test_fixture.json"
	check(scene.profile.save_progress(path),"actual native filesystem save")
	var loaded=P.new()
	loaded.setup(cards)
	check(loaded.load_progress(path) and loaded.challenge_run.config==JSON.parse_string(JSON.stringify(original_config)) and loaded.challenge_records.infinite.highest==101,"native load includes generated floor")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	scene._suspend_long()
	scene._confirm_long_abandon()
	check(not scene.profile.challenge_run.is_empty(),"abandon confirmation")
	scene._confirm_long_abandon()
	check(scene.profile.challenge_run.is_empty() and scene.profile.challenge_records.infinite.highest==101,"abandon preserves records")
	# Repeating a completed block grants only ordinary rewards.
	scene._start_long("tower")
	var old_gold=scene.profile.gold
	var base_gold=0
	for i in range(1,6):
		var config=scene.profile.challenge_run.config
		for unit in [config]+config.get("allies",[]): base_gold+=int(unit.drop.gold)
		scene.battle.outcome="won"
		scene._finish_long_floor()
	check(scene.profile.gold-old_gold==base_gold and scene.profile.challenge_records.tower.milestones.size()==10,"repeat only base, no milestone duplication")
	scene.queue_free()
	await process_frame
	# Exact rest semantics and retained enhancement.
	b.hp=100
	b.skill_cd.fill(5)
	board.set_mark(0,Board.Mark.ENHANCED)
	board.set_mark(1,Board.Mark.FROZEN)
	board.set_mark(2,Board.Mark.BURNING)
	board.set_mark(3,Board.Mark.LOCKED)
	check(C.rest(b,board,2) and board.mark_at(0)==Board.Mark.ENHANCED and board.mark_at(1)==0 and board.mark_at(2)==0 and board.mark_at(3)==0,"purge retains enhancement")
	check(C.rest(b,board,0) and b.hp==mini(b.max_hp,100+roundi(b.max_hp*.6)),"60 percent rest")
	check(C.rest(b,board,1) and b.skill_cd[0]==2 and not C.rest(b,board,3),"cooldown rest and invalid choice")
	var deity=fight(["MY01","MY02","MY03","MY04","MY05","CE01"],[floors[0]],40,"divine")
	deity.skill_cd.fill(4)
	deity.outcome="won"
	check(deity.advance_challenge_floor(floors[1]) and deity.skill_cd[0]==3,"divine entry recharge continues")
	var teams=[
		[["W001","W002","W003","CE01","ME01","MY02"],"element","mono"],
		[["CE01","CE02","CE03","CE04","CE05","ME01"],"rainbow","rainbow"],
		[["MY01","MY02","MY03","MY04","MY05","CE01"],"divine","god"],
		[["DM01","DM02","DM03","DM04","DM05","OL02"],"demon","demon"],
		[["MC01","MC02","MC03","MC04","MC05","F002"],"machine","machine"],
		[["WB01","WB02","WB03","WB04","WB05","W003"],"beast","beast"],
		[["SP01","SP02","SP03","SP04","SP05","OL04"],"rainbow","legacy"]]
	var early=fight(P.STARTERS,[floors[0]],20,"rainbow")
	var early_board=Board.new()
	var early_cleared=0
	for i in range(10):
		var count=0
		while early.outcome=="active" and count<30:
			early.resolve(tactical_groups(early_board,early.enemy,0,1000+early.run_turns))
			early.apply_enemy_skill(early_board)
			count+=1
		if early.outcome!="won": break
		early_cleared+=1
		if i<9: early.advance_challenge_floor(floors[i+1])
	check(early_cleared==10,"Lv20 starter clears first ten")
	var wins=0
	for t in teams:
		var battle_model=fight(t[0],[floors[0]],90,t[1])
		var grid=Board.new()
		var completed=0
		for i in range(50):
			var steps=0
			while battle_model.outcome=="active" and steps<50:
				var groups=tactical_groups(grid,battle_model.enemy,int(battle_model.team[0].element),1000+battle_model.run_turns)
				battle_model.resolve(groups)
				battle_model.apply_enemy_skill(grid)
				steps+=1
			if battle_model.outcome!="won": break
			completed+=1
			if i==49: break
			if completed%10==0: C.rest(battle_model,grid,0)
			battle_model.advance_challenge_floor(floors[i+1])
			battle_model.entry_marks(grid)
		print("TOWER BALANCE ",t[2]," floors=",completed," turns=",battle_model.run_turns," hp=",battle_model.hp)
		if completed==50: wins+=1
	check(wins>=3,"three distinct teams clear 50")
	print("CHALLENGE ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
