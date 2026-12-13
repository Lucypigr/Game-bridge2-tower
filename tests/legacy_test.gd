extends "res://tests/adventure_test.gd"

func win_profile(p, id: String) -> Dictionary:
	return p.award_adventure(id,{"won":true,"turns":1,"hp_fraction":1.0,"max_combo":6},p.begin_adventure(id))

func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var p=P.new()
	p.setup(cards)
	var legacy=A.by_category("legacy")
	check(legacy.size()==10 and cards.size()==120 and A.all().filter(func(s): return s.category!="awakening").size()==39,"catalog totals")
	var total=0
	var ids=[]
	for stage in legacy:
		total+=stage.floors.size()
		var id=stage.card_reward.id
		ids.append(id)
		check(stage.floors.back().art==id and stage.floors.back().boss and p.catalog[id].adventure_exclusive==stage.id,"unique boss drop "+id)
		check(not p.adventure_unlocked(stage.id),"initial lock "+id)
		for floor in stage.floors:
			check(floor.hp>0 and floor.period>0 and not floor.art.is_empty(),"floor "+floor.id)
		check(A.drops(stage).gold==int(stage.reward.gold) and A.drops(stage).xp==int(stage.reward.xp),"rewards "+id)
	check(total==50,"50 floors")
	for pool in P.SUMMON_POOLS:
		for id in ids: check(not id in p.summon_candidates(pool),"excluded "+pool+" "+id)
	for i in range(120):
		check(not p.award_clear() in ids,"tutorial exclusion")
	p.setup(cards)
	var initial=p.snapshot()
	initial.erase("legacy_pity")
	initial.erase("adventure_serial")
	initial.erase("adventure_settled")
	check(p.restore(initial),"V1.12 save migrates")
	for i in range(1,5): win_profile(p,"M%02d"%i)
	check(p.adventure_unlocked("L01") and not p.adventure_unlocked("L06"),"first chapter gate")
	var run=p.begin_adventure("L01")
	var before=p.snapshot()
	check(p.award_adventure("L01",{"won":false},run).is_empty() and p.snapshot()==before,"failure does not award")
	# Pick a deterministic random seed whose first roll misses, twice.
	var miss_seed=0
	for seed in range(500):
		p.summon_rng.seed=seed
		if p.summon_rng.randf()>=.35:
			miss_seed=seed
			break
	p.summon_rng.seed=miss_seed
	var first=win_profile(p,"L01")
	check(first.card=="" and p.legacy_pity["L01"]==1,"first miss")
	var snapshot=p.snapshot()
	var q=P.new()
	q.setup(cards)
	check(q.restore(snapshot) and q.legacy_pity["L01"]==1,"pity persists")
	check(q.award_adventure("L01",{"won":true},q.adventure_serial).is_empty(),"reloaded event cannot replay")
	p=q
	p.summon_rng.seed=miss_seed
	check(win_profile(p,"L01").card=="" and p.legacy_pity["L01"]==2,"second miss")
	p.summon_rng.seed=miss_seed
	check(win_profile(p,"L01").card=="SP01" and not p.legacy_pity.has("L01"),"third guaranteed")
	var settled=p.snapshot()
	check(p.award_adventure("L01",{"won":true},p.adventure_serial).is_empty() and p.snapshot()==settled,"duplicate event")
	check(win_profile(p,"L01").card=="" and p.owned.count("SP01")==1,"no duplicate")
	# Successful random roll before pity.
	for seed in range(500):
		p.summon_rng.seed=seed
		if p.summon_rng.randf()<.35:
			p.summon_rng.seed=seed
			break
	check(win_profile(p,"L02").card=="SP02","early random drop")
	for i in range(5,13): win_profile(p,"M%02d"%i)
	check(not p.adventure_unlocked("L08"),"third chapter alone is not sufficient")
	for i in range(3,6):
		for r in range(3): win_profile(p,"L%02d"%i)
	for i in range(6,11):
		var sid="L%02d"%i
		check(p.adventure_unlocked(sid),"paired requirement "+sid)
		var reward=win_profile(p,sid)
		check(reward.card==legacy[i-1].card_reward.id and reward.first,"Overlord first clear "+sid)
		check(win_profile(p,sid).card=="","Overlord repeated reward "+sid)
	for id in ids:
		check(id in p.owned and p.owned.count(id)==1 and p.acquisition_for(id).contains("傳承秘境"),"collection "+id)
		p.gold=100000
		check(p.equip(0,id) and p.train(id) and p.upgrade_skill(id),"equip/train/skill "+id)
		p.add_xp(id,99999999)
		check(p.evolve(id) and p.rarity_for(id)==int(p.catalog[id].rarity)+1,"evolution "+id)
	check(p.restore(p.snapshot()),"all acquired cards and growth restore")
	var board=Board.new()
	for id in ids:
		var b=fight([id,"W001"],[dummy([],500)],30)
		b.hp=roundi(b.max_hp*.7)
		board.reset(123)
		board.cells.assign([0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5])
		board.set_mark(0,Board.Mark.FROZEN)
		board.set_mark(1,Board.Mark.BURNING)
		board.set_mark(2,Board.Mark.LOCKED)
		var base_cd=b.cooldown
		b.skill_cd[0]=0 # Ready-skill fixture.
		var r=b.cast_skill(0,board)
		check(not r.is_empty() and b.skill_cd[0]>0,"cast "+id)
		match id:
			"SP01": check(board.mark_at(0)==Board.Mark.NORMAL and board.mark_at(1)==Board.Mark.BURNING and board.mark_at(2)==Board.Mark.LOCKED,"targeted frozen cleanse")
			"SP02": check(board.mark_at(1)!=Board.Mark.BURNING and board.mark_at(0)==Board.Mark.FROZEN and board.marks.count(Board.Mark.ENHANCED)>0,"targeted burn cleanse and enhanced")
			"SP03": check(b.resolve([]).heal>0,"periodic heal without hearts")
			"SP04": check(b.move_limit()>5.0,"move time")
			"SP05","OL05": check(b.cooldown==base_cd+2 and b._defended_damage(1000,"normal",{})>500,"delay and physical armor break")
			"OL02": check(r.sacrifice>0 and b.hp<=b.max_hp*.35,"blood pact")
			"OL03": check(r.heal>0,"immediate heal")
			"OL04": check(r.shield>0 and board.marks.count(Board.Mark.ENHANCED)>0,"shield and enhance")
		var e=int(b.team[0].element)
		var result=b.resolve([g(e),g(e),g(5)])
		check(result.member_hits[0]>0,"actual combat "+id)
		b=fight([id,"W001"],[dummy()],30)
		check(b.leader_effects()==p.catalog[id].leader_skill.effects and b.set_leader(1),"leader effect "+id)
	# Compare each passive against the identical card with only that passive removed.
	for id in ids:
		var base_cards=cards.duplicate(true)
		for card in base_cards:
			if card.id==id: card.passive_skill.effects=[]
		var b1=B.new()
		var b2=B.new()
		var stage=dummy()
		stage.attack=100
		stage.period=1
		b1.setup(cards,[id,"W001"],[stage])
		b2.setup(base_cards,[id,"W001"],[stage])
		var typ=int(b1.team[0].element)
		b1.hp=roundi(b1.max_hp*.4)
		b2.hp=roundi(b2.max_hp*.4)
		var move1=b1.move_limit()
		var move2=b2.move_limit()
		var recovery1=b1.recovery
		var recovery2=b2.recovery
		var r1=b1.resolve([g(typ),g(typ)])
		var r2=b2.resolve([g(typ),g(typ)])
		var effect=p.catalog[id].passive_skill.effects[0].type
		match effect:
			"passive_guard": check(r1.received<r2.received,"passive guard "+id)
			"passive_recovery": check(recovery1>recovery2,"passive recovery "+id)
			"passive_time": check(move1>move2,"passive time "+id)
			"passive_attack","passive_followup": check(r1.member_hits[0]>r2.member_hits[0],"passive damage "+id)
		b1.setup(cards,[id,"W001"],[stage])
		var own=b1.resolve([g(typ),g(typ)])
		b2.setup(cards,[id,"W001"],[stage])
		b2.set_leader(1)
		var other=b2.resolve([g(typ),g(typ)])
		check(own.leader_multipliers[0]>1.0 and b2.leader_effects()==b2.team[1].leader.effects and other.leader_multipliers.size()==2,"actual leader multiplier "+id)
	# Use the inherited legal-board tactical simulation with two independent existing teams.
	for stage in legacy:
		var early=int(stage.stars)<5
		if early:
			check(simulate(stage,P.STARTERS,16,"rainbow","starter"),stage.id+" starter")
		else:
			check(simulate(stage,["MC01","MC02","MC03","MC04","MC05","F002"],65,"machine","machine"),stage.id+" machine")
			check(simulate(stage,["WB01","WB02","WB03","WB04","WB05","W003"],65,"beast","beast"),stage.id+" beast")
	var scene=Scene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	scene._press(scene.HOME_ADVENTURE.get_center(),0)
	scene._press(scene._adv_cat_rect(4).get_center(),0)
	check(scene._adv_list().size()==5,"legacy list")
	for i in range(4): win_profile(scene.profile,"M%02d"%(i+1))
	scene._press(scene._adv_row(0).get_center(),0)
	check(scene.adventure_detail=="L01","touch stage details")
	scene._press(scene.LEGACY_CARD_RECT.get_center(),0)
	check(scene.detail_card=="SP01","unowned card detail")
	scene._press(scene.DETAIL_CLOSE.get_center(),0)
	scene._press(scene.ADV_START.get_center(),0)
	check(scene.adventure_id=="L01" and not scene.home_open and scene.battle.encounters.size()==4,"entry touch")
	scene.battle.outcome="won"
	scene.profile.legacy_pity["L01"]=2
	await scene._finish_encounter()
	check(scene.adventure_reward.card=="SP01","victory drop")
	var money=scene.profile.gold
	await scene._finish_encounter()
	check(scene.profile.gold==money,"repeated victory signal")
	scene._press(scene.DROP_DETAIL_RECT.get_center(),0)
	check(scene.detail_card=="SP01","drop details touch")
	scene.queue_free()
	await process_frame
	print("PASS: %d legacy assertions; failures=%d" % [checks,failures])
	quit(1 if failures else 0)
