extends SceneTree
const Board=preload("res://scripts/board.gd")
const Battle=preload("res://scripts/battle.gd")
const Profile=preload("res://scripts/profile.gd")
const Assets=preload("res://scripts/custom_assets.gd")
func _initialize() -> void:
	var b=Board.new()
	for seed_value in range(100):
		b.reset(seed_value)
		assert(b.cells.size()==30)
		assert(b.matches().is_empty())
		assert(b.swap(0,7))
		assert(not b.swap(0,29))
		var n=0
		while not b.matches().is_empty() and n<64:
			b.clear_groups(b.matches())
			b.refill()
			n+=1
		assert(not b.cells.has(-1))
		assert(b.cells.size()==30)
	b.reset(22)
	b.cells.assign([0,0,0,1,2,3,0,1,2,3,4,5,0,2,3,4,5,1,1,2,3,4,5,2,2,3,4,5,1,4])
	var groups=b.matches()
	assert(groups.size()==1)
	assert(groups[0].size()==5)
	var before=b.cells.duplicate()
	b.clear_groups([[24,25,26,27,28,29]])
	var origins=b.refill()
	assert(origins.size()==30)
	for x in range(6):
		assert(origins[24+x]==3)
		assert(b.cells[24+x]==before[18+x])
		assert(origins[x]==-1)
		assert(b.cells[x]>=0)
	print("PASS: gravity origin mapping")
	print("PASS: 100 seeded boards, adjacency, gravity/refill and intersecting group")
	var battle=Battle.new()
	var raw=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
	battle.setup(raw.cards,Battle.STARTERS,[Battle.ENCOUNTERS[0]])
	assert(battle.team.size()==6)
	assert(battle.max_hp==1360)
	assert(is_equal_approx(Battle.affinity(0,1),1.5))
	assert(is_equal_approx(Battle.affinity(2,1),0.75))
	assert(is_equal_approx(Battle.affinity(3,4),1.5))
	var result=battle.resolve([{"type":0,"size":3}])
	assert(result.member_hits.size()==6 and result.member_hits[5]==244)
	assert(result.damage==441 and battle.enemy_hp==1059 and battle.cooldown==1)
	result=battle.resolve([])
	assert(result.received==260 and battle.hp==1100 and battle.cooldown==2)
	result=battle.resolve([{"type":5,"size":5}])
	assert(result.heal==260 and battle.hp==1360)
	battle.enemy_hp=1
	battle.cooldown=1
	result=battle.resolve([{"type":0,"size":3},{"type":1,"size":3}])
	assert(result.damage==679 and result.received==0 and battle.outcome=="won")
	assert(battle.resolve([]).is_empty())
	battle.reset()
	battle.skill_cd.fill(0) # Ready-skill effect fixture.
	battle.hp=1
	battle.cooldown=1
	result=battle.resolve([])
	assert(battle.hp==0 and battle.outcome=="lost" and result.received==1)
	battle.reset()
	assert(battle.hp==1360 and battle.enemy_hp==Battle.ENEMY_MAX and battle.outcome=="active")
	print("PASS: card stats, affinity, combo damage, healing cap, enemy countdown, win/loss, reset")
	# Fresh encounter starts at effective CD; the following skill-effect fixture starts ready.
	assert(battle.skill_cd==battle.team.map(func(card): return int(card.skill.cooldown_turns)))
	battle.skill_cd.fill(0)
	b.reset(77)
	b.cells.assign([1,1,1,1,1,1,1,2,2,2,2,2,4,4,4,4,4,3,3,3,3,3,3,5,5,5,5,5,0,0])
	var skill_result=battle.cast_skill(0,b)
	assert(skill_result.changed.size()==5 and b.cells.count(1)==2 and b.cells.count(0)==7)
	assert(battle.skill_cd[0]==5 and battle.cast_skill(0,b).is_empty())
	assert(battle.cooldown==2 and battle.enemy_hp==Battle.ENEMY_MAX)
	assert(battle.cast_skill(1,b).changed.size()==5)
	assert(battle.cast_skill(3,b).changed.size()==5)
	assert(battle.cast_skill(4,b).changed.size()==5)
	assert(battle.cast_skill(2,b).is_empty() and battle.skill_cd[2]==0)
	battle.hp=1000
	assert(battle.cast_skill(2,b).heal==299 and battle.hp==1299)
	assert(battle.cast_skill(5,b).shield==2)
	assert(battle.resolve([]).received==0 and battle.skill_cd[0]==4 and battle.shield_turns==1)
	assert(battle.resolve([]).received==169 and battle.shield_turns==0 and battle.shield_fraction==0)
	assert(battle.resolve([]).received==0)
	assert(battle.resolve([]).received==260)
	battle.resolve([])
	assert(battle.skill_cd[0]==0)
	battle.reset()
	battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.cells.fill(0)
	assert(battle.cast_skill(0,b).is_empty() and battle.skill_cd[0]==0)
	assert(battle.cast_skill(-1,b).is_empty())
	print("PASS: starter active skills, no-target and full HP rejection, cooldown, shield expiry and reset")
	# Leader selection is locked after a successful skill or completed turn.
	battle.reset()
	battle.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(battle.leader_index==0 and battle.set_leader(1))
	result=battle.resolve([{"type":1,"size":3},{"type":0,"size":3}])
	assert(result.member_hits[1]==188 and result.member_hits[0]==189)
	assert(not battle.set_leader(2))
	battle.reset()
	battle.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(battle.leader_index==1 and battle.set_leader(2))
	assert(battle.recovery==380)
	battle.hp=500
	assert(battle.resolve([{"type":5,"size":3}]).heal==380)
	battle.reset()
	battle.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(battle.set_leader(5) and battle.recovery==364)
	assert(battle.cast_skill(5,b).shield==2 and not battle.set_leader(0))
	# Additional catalog effects are ready for the later team-building stage.
	var advanced=Battle.new()
	advanced.setup(raw.cards,["G002","W003","F002","G003","D002","D003"])
	assert(advanced.max_hp==2264)
	assert(advanced.set_leader(1))
	var matched: Array[int]=[3,0,0,0,0,0]
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[1],matched,4),1.0))
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[1],matched,5),1.8))
	assert(advanced.set_leader(2))
	matched=[3,6,0,0,0,0]
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,2),1.5))
	assert(advanced.set_leader(3))
	matched=[3,3,3,0,0,0]
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,3),1.65))
	assert(advanced.set_leader(4))
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,3),1.0))
	advanced.hp=advanced.max_hp/2
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[0],matched,3),1.55))
	advanced.reset()
	assert(advanced.set_leader(5))
	assert(is_equal_approx(advanced.attack_multiplier(advanced.team[5],matched,3),1.5))
	assert(advanced.max_hp==2181)
	print("PASS: leader selection, element and team modifiers, stat recalculation, conditional bonuses and battle lock")
	# Full encounter progression: no counter when defeated, no free heal/recharge on transition.
	var dungeon=Battle.new()
	dungeon.setup(raw.cards)
	dungeon.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(dungeon.encounters.size()==3 and dungeon.floor_index==0)
	dungeon.hp=1000
	dungeon.skill_cd[0]=4
	assert(dungeon.cast_skill(5,b).shield==2)
	dungeon.enemy_hp=1
	dungeon.cooldown=1
	result=dungeon.resolve([{"type":0,"size":3}])
	assert(result.received==0 and dungeon.outcome=="floor_clear" and dungeon.hp==1000)
	assert(dungeon.skill_cd[0]==3 and dungeon.shield_turns==1)
	assert(dungeon.resolve([]).is_empty() and dungeon.advance_floor())
	assert(dungeon.enemy.id=="thorn_sentinel" and dungeon.enemy_hp==1100 and dungeon.hp==1000)
	assert(dungeon.skill_cd[0]==3 and dungeon.shield_turns==1 and not dungeon.set_leader(1))
	assert(not dungeon.advance_floor())
	b.cells.fill(5)
	dungeon.cooldown=1
	result=dungeon.resolve([])
	assert(result.received==150 and result.enemy_skill)
	var corrupted=dungeon.apply_enemy_skill(b)
	assert(corrupted.size()==3 and b.cells.count(2)==3 and dungeon.apply_enemy_skill(b).is_empty())
	dungeon.enemy_hp=1
	result=dungeon.resolve([{"type":1,"size":3}])
	assert(result.member_hits[1]==188 and dungeon.outcome=="floor_clear")
	assert(dungeon.advance_floor() and dungeon.enemy.boss and dungeon.enemy_hp==1800)
	dungeon.enemy_hp=900
	dungeon.cooldown=1
	result=dungeon.resolve([])
	assert(result.newly_enraged and dungeon.enraged and result.received==450)
	dungeon.enemy_hp=1
	dungeon.cooldown=1
	result=dungeon.resolve([{"type":3,"size":3}])
	assert(result.member_hits[3]==170 and result.received==0 and dungeon.outcome=="won")
	assert(not dungeon.advance_floor())
	dungeon.reset()
	dungeon.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(dungeon.floor_index==0 and dungeon.enemy_hp==1500 and not dungeon.enraged and dungeon.hp==dungeon.max_hp)
	dungeon.hp=1
	dungeon.cooldown=1
	assert(dungeon.resolve([]).received==1 and dungeon.outcome=="lost" and not dungeon.advance_floor())
	print("PASS: multi-floor progression, carried HP/CD/shield, elemental enemy, corruption, enrage, final victory and defeat")
	# Profile ownership, unique slots, deterministic drops and atomic persisted round trip.
	var profile=Profile.new()
	profile.setup(raw.cards)
	assert(profile.owned.size()==6 and profile.team_ids.size()==6 and not profile.equip(0,"W003"))
	assert(profile.award_clear()=="W003" and profile.gold==100 and profile.clears==1)
	assert(profile.state_for("W001").level==3 and profile.state_for("W001").xp==10)
	assert(profile.state_for("W003").level==1)
	assert(profile.equip(0,"W003") and profile.leader_id=="W003")
	assert(profile.equip(1,"W003") and profile.team_ids[0]=="F001" and profile.team_ids[1]=="W003")
	assert(profile.leader_id=="W003" and profile.owned.size()==7)
	var save_path="user://test_astral_profile.json"
	assert(profile.save_progress(save_path))
	var reload=Profile.new()
	reload.setup(raw.cards)
	assert(reload.load_progress(save_path) and reload.snapshot()==profile.snapshot())
	assert(profile.award_clear()=="MY01")
	assert(profile.save_progress(save_path) and reload.load_progress(save_path) and reload.clears==2)
	var invalid=reload.snapshot()
	invalid.team[0]="unknown"
	assert(not reload.restore(invalid) and reload.clears==2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	for i in range(100-8):
		profile.award_clear()
	assert(profile.owned.size()==100 and profile.award_clear()=="" and profile.gold==9500)
	# Version-one saves retain ownership, formation and gold; new progress defaults to level one.
	var legacy=profile.snapshot()
	legacy.version=1
	legacy.erase("growth")
	var migrant=Profile.new()
	migrant.setup(raw.cards)
	assert(migrant.restore(legacy) and migrant.gold==profile.gold and migrant.team_ids==profile.team_ids)
	assert(migrant.state_for("W001").level==1 and migrant.snapshot().version==3)
	var grow=Profile.new()
	grow.setup(raw.cards)
	assert(not grow.train("W001") and not grow.evolve("W001") and not grow.train("W003"))
	grow.gold=1000
	assert(grow.train("W001") and grow.gold==975 and grow.state_for("W001").level==3)
	assert(grow.stats_for("W001").hp>220 and not grow.evolve("W001"))
	var trained_battle=Battle.new()
	trained_battle.setup(raw.cards,grow.team_ids,Battle.ENCOUNTERS,grow.growth)
	assert(trained_battle.team[0].hp==grow.stats_for("W001").hp and trained_battle.max_hp>1360)
	var growth_result=trained_battle.resolve([{"type":0,"size":3}])
	assert(growth_result.damage>441)
	grow.add_xp("W001",100000)
	assert(grow.state_for("W001").level==30 and grow.state_for("W001").xp==0)
	assert(grow.stats_for("W001")=={"hp":1800,"attack":890,"recovery":290})
	assert(not grow.train("W001") and grow.evolve("W001") and grow.gold==475)
	assert(grow.rarity_for("W001")==4 and grow.stats_for("W001")=={"hp":2160,"attack":1068,"recovery":348})
	assert(not grow.evolve("W001"))
	var evolved_save=grow.snapshot()
	assert(migrant.restore(evolved_save) and migrant.stats_for("W001")==grow.stats_for("W001"))
	var malformed=evolved_save.duplicate(true)
	malformed.growth.W001.level=1
	assert(not migrant.restore(malformed) and migrant.state_for("W001").evolved)
	print("PASS: legacy save migration, XP, stat curve, training cost, max cap, evolution and combat integration")
	# Newly earned active skills have model effects rather than placeholder descriptions.
	var advanced_skills=Battle.new()
	advanced_skills.setup(raw.cards,["W003","F002","G003","L003","D002","D003"])
	advanced_skills.skill_cd.fill(0) # Ready-skill effect fixture.
	b.cells.fill(0)
	assert(not advanced_skills.cast_skill(0,b).is_empty() and advanced_skills.cooldown==3)
	assert(advanced_skills.cast_skill(1,b).damage==620 and advanced_skills.enemy_hp==880)
	assert(advanced_skills.cast_skill(2,b).changed.size()==4 and advanced_skills.move_limit()==7.0)
	assert(not advanced_skills.cast_skill(3,b).is_empty() and advanced_skills.move_limit()==8.5)
	assert(not advanced_skills.cast_skill(4,b).is_empty())
	assert(not advanced_skills.cast_skill(5,b).is_empty() and advanced_skills.cooldown==5)
	var advanced_result=advanced_skills.resolve([{"type":0,"size":3},{"type":4,"size":3}])
	assert(advanced_result.effective_combo==4 and advanced_result.member_hits[0]>500 and advanced_result.member_hits[4]>500)
	assert(advanced_skills.move_limit()==7.0)
	if advanced_skills.outcome=="floor_clear":
		assert(advanced_skills.advance_floor())
		assert(is_equal_approx(advanced_skills._vulnerability(),1.0))
	assert(advanced_skills.resolve([]).effective_combo==0 and advanced_skills.move_limit()==5.0)
	var mixed=Battle.new()
	mixed.setup(raw.cards,["F003","G002","L002","W001","F001","G001"])
	mixed.skill_cd.fill(0) # Ready-skill effect fixture.
	b.cells.fill(4)
	assert(mixed.cast_skill(0,b).changed.size()==6 and mixed.cast_skill(1,b).shield==1)
	b.cells.fill(3)
	assert(mixed.cast_skill(2,b).changed.size()==5 and mixed.skill_cd[2]==6)
	print("PASS: collection, slots, leader identity, rewards, persistence and all active skill families")
	# Mythology cards: all 15 cast a real skill, spend cooldown, and preserve board dimensions.
	var myth=Battle.new()
	myth.leader_enabled=false
	for card in raw.cards.slice(15,60):
		myth.setup(raw.cards,[card.id])
		myth.skill_cd.fill(0) # Ready-skill effect fixture.
		myth.hp=myth.max_hp/2
		b.cells.assign([0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5])
		assert(myth.skill_reason(0,b)=="")
		var cast=myth.cast_skill(0,b)
		assert(not cast.is_empty() and myth.skill_cd[0]==int(card.active_skill.cooldown_turns))
		assert(myth.cast_skill(0,b).is_empty() and b.cells.size()==30)
		assert(myth.leader_effects().is_empty())
	myth.setup(raw.cards,["MY01"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	var five=myth.resolve([{"type":3,"size":3},{"type":0,"size":3},{"type":1,"size":3},{"type":2,"size":3},{"type":4,"size":3}])
	assert(five.member_hits[0]==roundi(170*1.8*1.35))
	myth.reset()
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(myth.resolve([{"type":3,"size":3}]).member_hits[0]==170)
	myth.setup(raw.cards,["MY07"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(myth.recovery==117)
	myth.setup(raw.cards,["MY11","MY13"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(is_equal_approx(myth.move_limit(),6.75))
	myth.setup(raw.cards,["MY03","MY15","W001","F001","L001","D001"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	myth.hp=myth.max_hp/2
	myth.cooldown=1
	assert(myth.resolve([]).received==roundi(260*0.88*0.85))
	myth.reset()
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	myth.cooldown=1
	assert(myth.resolve([]).received==260)
	myth.setup(raw.cards,["MY02"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	b.cells.fill(1)
	assert(myth.cast_skill(0,b).changed.size()==8 and b.cells.count(0)==8)
	print("PASS: 40 mythology, faction and black-gold actives, four passive families, cooldown, generated orbs and leader opt-out")
	# All cards have an original, executable leader skill. Only the selected leader applies.
	for card in raw.cards:
		assert(not card.leader_skill.effects.is_empty())
	var lead=Battle.new()
	lead.setup(raw.cards,["DR02","DR01","F001","MY11","MY03","W001"])
	matched=[0,6,0,0,0,0]
	assert(is_equal_approx(lead.attack_multiplier(lead.team[0],matched,2),1.6*1.45))
	assert(is_equal_approx(lead.attack_multiplier(lead.team[1],matched,2),1.6*1.45))
	assert(is_equal_approx(lead.attack_multiplier(lead.team[2],matched,2),1.0))
	assert(lead.set_leader(3))
	assert(lead.move_limit()>6.4)
	assert(is_equal_approx(lead.attack_multiplier(lead.team[0],matched,2),1.0))
	assert(is_equal_approx(lead.attack_multiplier(lead.team[0],matched,6),1.0))
	assert(is_equal_approx(lead.attack_multiplier(lead.team[3],matched,6),1.65))
	assert(lead.set_leader(4))
	var expected_hp=0
	for member in lead.team:
		expected_hp+=roundi(member.hp*(1.35 if member.race=="god" else 1.0))
	assert(lead.max_hp==expected_hp)
	lead.cooldown=1
	lead.resolve([{"type":0,"size":3},{"type":1,"size":3},{"type":2,"size":3},{"type":3,"size":3}])
	assert(not lead.set_leader(0))
	var guardian=Battle.new()
	guardian.setup(raw.cards,["MY03"])
	guardian.cooldown=1
	var leader_guarded=guardian.resolve([{"type":0,"size":3},{"type":1,"size":3},{"type":3,"size":3},{"type":4,"size":3}])
	assert(leader_guarded.received==221)
	guardian.reset()
	guardian.cooldown=1
	assert(guardian.resolve([{"type":0,"size":3}]).received==260)
	# New active skills only affect the matching board marks.
	var mark_battle=Battle.new()
	mark_battle.setup(raw.cards,["MY03"])
	mark_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(15)
	b.set_mark(0,Board.Mark.LOCKED)
	b.set_mark(1,Board.Mark.FROZEN)
	b.set_mark(2,Board.Mark.BURNING)
	b.set_mark(3,Board.Mark.ENHANCED)
	assert(not mark_battle.cast_skill(0,b).is_empty())
	assert(b.mark_at(0)==Board.Mark.NORMAL and b.mark_at(1)==Board.Mark.NORMAL and b.mark_at(2)==Board.Mark.NORMAL)
	assert(b.mark_at(3)==Board.Mark.ENHANCED)
	mark_battle.setup(raw.cards,["MY01"])
	mark_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(15)
	b.cells.fill(3)
	b.set_mark(0,Board.Mark.FROZEN)
	assert(not mark_battle.cast_skill(0,b).is_empty())
	assert(b.marks.count(Board.Mark.ENHANCED)==5 and b.mark_at(0)==Board.Mark.FROZEN)
	assert(mark_battle.cast_skill(0,b).is_empty())
	print("PASS: race targeting, conditional leader bonuses, role lock, abnormal marks and enhanced orbs")

	# Greek oracle: bounded weighted refill and nonleader activation, no guarantee of matches.
	var oracle=Battle.new()
	oracle.setup(raw.cards,["MY02","MY04"])
	oracle.skill_cd.fill(0) # Ready-skill effect fixture.
	var water_match=[{"type":0,"size":3}]
	var fire_match=[{"type":1,"size":3}]
	assert(oracle.skyfall_weights(1,fire_match).is_empty())
	assert(is_equal_approx(oracle.skyfall_weights(1,water_match)[0],2.8))
	assert(oracle.skyfall_weights(3,water_match).is_empty())
	assert(oracle.set_leader(1))
	assert(is_equal_approx(oracle.skyfall_weights(1,fire_match)[1],2.6))
	assert(oracle.skyfall_weights(1,water_match).is_empty())
	b.reset(44)
	assert(not oracle.cast_skill(0,b).is_empty())
	assert(is_equal_approx(oracle.skyfall_weights(1,fire_match)[0],2.0))
	assert(is_equal_approx(oracle.skyfall_weights(1,fire_match)[1],2.6))
	assert(oracle.skyfall_weights(4,water_match).is_empty())
	oracle.resolve([])
	assert(is_equal_approx(oracle.skyfall_weights(3,water_match)[0],2.0))
	oracle.resolve([])
	assert(oracle.skyfall_weights(3,water_match).is_empty())
	oracle.setup(raw.cards,["MY02"])
	oracle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(44)
	assert(not oracle.cast_skill(0,b).is_empty())
	assert(is_equal_approx(oracle.skyfall_weights(1,water_match)[0],4.0))
	var weighted_board=Board.new()
	weighted_board.reset(172)
	var drops_water=0
	for iteration in range(100):
		weighted_board.cells.fill(-1)
		weighted_board.refill([2.8,1.0,1.0,1.0,1.0,1.0])
		drops_water+=weighted_board.cells.count(0)
	assert(drops_water>900 and drops_water<1250)
	print("PASS: Greek oracle cascade budgets, independent active buff, expiry, cap and weighted drops")

	# Egyptian series: current enemy element matters, penetration removes only
	# the stated fraction of blocked damage, and normal-hit buffs expire.
	var egypt=Battle.new()
	var target_spec: Dictionary=Battle.ENCOUNTERS[0].duplicate(true)
	target_spec.hp=10000
	target_spec.period=9
	target_spec.element=4
	target_spec.element_guard=2
	egypt.setup(raw.cards,["MY06","W001"],[target_spec])
	egypt.skill_cd.fill(0) # Ready-skill effect fixture.
	var egypt_matched: Array[int]=[3,3,3,3,0,0]
	assert(is_equal_approx(egypt.attack_multiplier(egypt.team[0],egypt_matched,4),1.55*1.5))
	assert(is_equal_approx(egypt.attack_multiplier(egypt.team[1],egypt_matched,4),1.5))
	assert(is_equal_approx(egypt.attack_multiplier(egypt.team[0],egypt_matched,3),1.55))
	egypt.enemy.element=0
	assert(is_equal_approx(egypt.attack_multiplier(egypt.team[1],egypt_matched,4),1.0))
	egypt.enemy.element=4
	b.reset(44)
	var expected_egypt=roundi(egypt.team[0].attack*4.4*1.5*(0.25+0.75*0.6))
	var egypt_cast=egypt.cast_skill(0,b)
	assert(egypt_cast.damage==expected_egypt)
	assert(is_equal_approx(egypt._normal_shield_multiplier(3,4,egypt.team[0]),0.625))
	assert(is_equal_approx(egypt._normal_shield_multiplier(0,4,egypt.team[1]),0.25))
	assert(is_equal_approx(egypt._normal_shield_multiplier(2,4,egypt.team[0]),1.0))
	egypt.resolve([])
	assert(is_equal_approx(egypt._normal_shield_multiplier(3,4,egypt.team[0]),0.25))
	egypt.setup(raw.cards,["MY06","MY07"],[target_spec])
	egypt.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(7)
	b.set_mark(0,Board.Mark.FROZEN)
	b.set_mark(1,Board.Mark.LOCKED)
	egypt.hp=egypt.max_hp/2
	var isis_result=egypt.cast_skill(1,b)
	assert(isis_result.heal>0 and isis_result.damage>0 and b.mark_at(0)==Board.Mark.NORMAL and b.mark_at(1)==Board.Mark.NORMAL)
	print("PASS: Egyptian opponent-element targeting, direct and normal shield penetration, expiry and healing cleanse")

	# Japanese shrine: match distinct groups, real combos and enhanced orbs.
	var shrine=Battle.new()
	var shrine_target: Dictionary=Battle.ENCOUNTERS[0].duplicate(true)
	shrine_target.hp=100000
	shrine_target.period=20
	shrine_target.element=4
	shrine.setup(raw.cards,["JP01","W001"],[shrine_target])
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	var shrine_result=shrine.resolve([{"type":3,"size":3}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.5))
	shrine.reset()
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	shrine_result=shrine.resolve([{"type":3,"size":3},{"type":5,"size":3}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],2.25))
	assert(is_equal_approx(shrine_result.leader_multipliers[1],1.5))
	b.reset(123)
	b.cells.fill(1)
	assert(shrine.cast_skill(0,b).changed.size()==6)
	assert(b.cells.count(3)==6)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==5)
	shrine.setup(raw.cards,["JP02"],[shrine_target])
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(123)
	b.cells.fill(1)
	assert(shrine.cast_skill(0,b).changed.size()==7 and b.cells.count(0)==7)
	shrine_result=shrine.resolve([{"type":0,"size":6}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.5))
	assert(shrine_result.damage==roundi(shrine.team[0].attack*1.75*1.5))
	assert(shrine.buffs.is_empty())
	shrine.reset()
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(123)
	b.cells.fill(1)
	assert(not shrine.cast_skill(0,b).is_empty())
	shrine_result=shrine.resolve([{"type":0,"size":3},{"type":0,"size":3}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.5*1.65))
	assert(shrine_result.damage==roundi(shrine.team[0].attack*2.0*1.2*1.5*1.65*1.5))
	shrine.setup(raw.cards,["JP03","W001"],[shrine_target])
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	shrine.skill_cd[1]=3
	assert(not shrine.cast_skill(0,b).is_empty() and shrine.skill_cd[1]==2)
	var natural_groups=[{"type":4,"size":3},{"type":0,"size":3},{"type":1,"size":3},{"type":2,"size":3}]
	shrine_result=shrine.resolve(natural_groups)
	assert(shrine_result.effective_combo==6 and is_equal_approx(shrine_result.leader_multipliers[0],1.3))
	shrine.reset()
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	natural_groups.append_array([{"type":3,"size":3},{"type":5,"size":3}])
	shrine_result=shrine.resolve(natural_groups)
	assert(shrine_result.effective_combo==6 and is_equal_approx(shrine_result.leader_multipliers[0],1.3*1.75))
	shrine.setup(raw.cards,["JP04","W001"],[shrine_target])
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	shrine.hp=1
	b.reset(123)
	b.cells.fill(1)
	assert(shrine.cast_skill(0,b).heal==roundi(shrine.max_hp*0.25) and b.cells.count(5)==8)
	shrine_result=shrine.resolve([{"type":5,"size":6},{"type":2,"size":3}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.45*1.6))
	shrine.reset()
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	shrine_result=shrine.resolve([{"type":5,"size":6}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.45))
	shrine.setup(raw.cards,["JP05"],[shrine_target])
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(123)
	b.cells.fill(0)
	assert(not shrine.cast_skill(0,b).is_empty() and b.cells.count(1)==7)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==7)
	shrine_result=shrine.resolve([{"type":1,"size":3,"enhanced":3}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.55*1.9))
	var shrine_base=roundi(shrine.team[0].attack*1.45*1.55*1.9)
	assert(shrine_result.damage==shrine_base+roundi(shrine_base*0.8))
	assert(shrine.buffs.is_empty())
	shrine.reset()
	shrine.skill_cd.fill(0) # Ready-skill effect fixture.
	shrine_result=shrine.resolve([{"type":1,"size":8,"enhanced":2}])
	assert(is_equal_approx(shrine_result.leader_multipliers[0],1.55))
	print("PASS: Japanese shrine five active skills and leaders, separate groups, natural combo, enhancement, expiry and exact burst damage")

	# Chinese fivefold: consecutive-turn charge, simultaneous color conversion,
	# rainbow clears regardless of roster, and paired attack/guard conditions.
	var five_battle=Battle.new()
	var five_target: Dictionary=Battle.ENCOUNTERS[0].duplicate(true)
	five_target.hp=100000
	five_target.period=20
	five_target.element=0
	five_battle.setup(raw.cards,["CN01","W001"],[five_target,five_target])
	five_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(12)
	b.cells.fill(1)
	assert(five_battle.cast_skill(0,b).changed.size()==6 and b.cells.count(3)==6)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==4)
	assert(five_battle.leader_streak_progress().current==0)
	var five_result=five_battle.resolve([{"type":3,"size":3},{"type":3,"size":3}])
	assert(five_battle.leader_streak_progress().current==1 and is_equal_approx(five_result.leader_multipliers[0],1.4))
	var monkey_hit=roundi(five_battle.team[0].attack*2.0*1.2*1.4)
	assert(five_result.member_hits[0]==monkey_hit+2*roundi(monkey_hit*0.55))
	assert(five_battle.buffs[0].turns==1)
	five_battle.enemy_hp=1
	five_result=five_battle.resolve([{"type":3,"size":3}])
	assert(is_equal_approx(five_result.leader_multipliers[0],1.4*1.65) and five_battle.leader_streak_progress().current==2)
	assert(five_battle.buffs.is_empty() and five_battle.outcome=="floor_clear")
	assert(five_battle.advance_floor() and five_battle.leader_streak_progress().current==2)
	five_result=five_battle.resolve([])
	assert(five_battle.leader_streak_progress().current==0 and is_equal_approx(five_result.leader_multipliers[0],1.4))
	five_battle.resolve([{"type":3,"size":3}])
	five_battle.reset()
	five_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(five_battle.leader_streak_progress().current==0)
	five_battle.setup(raw.cards,["CN02","CN03"],[five_target])
	five_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(12)
	b.cells.assign([0,0,0,0,0,0,0,0,4,4,4,4,4,4,4,4,2,2,2,2,2,2,2,2,5,5,5,5,5,5])
	b.set_mark(0,Board.Mark.LOCKED)
	b.set_mark(8,Board.Mark.FROZEN)
	assert(not five_battle.cast_skill(0,b).is_empty() and b.cells.count(1)==7 and b.cells.count(2)==14)
	assert(b.cells[0]==0 and b.cells[8]==4)
	five_result=five_battle.resolve([{"type":1,"size":3},{"type":2,"size":3}])
	assert(is_equal_approx(five_result.leader_multipliers[0],1.55*1.65))
	assert(five_result.member_hits[0]==roundi(five_battle.team[0].attack*1.2*0.75*1.55*1.65*1.4))
	assert(five_battle.buffs[0].turns==1)
	five_result=five_battle.resolve([{"type":1,"size":3}])
	assert(is_equal_approx(five_result.leader_multipliers[0],1.55) and five_battle.buffs.is_empty())
	five_battle.setup(raw.cards,["CN03","W001"],[five_target])
	five_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	five_battle.hp=1
	five_battle.skill_cd[1]=3
	b.reset(12)
	for i in range(10):
		b.set_mark(i,Board.Mark.LOCKED)
	assert(five_battle.cast_skill(0,b).heal==roundi(five_battle.max_hp*0.4) and five_battle.skill_cd[1]==2)
	assert(range(10).all(func(i): return b.mark_at(i)==Board.Mark.NORMAL))
	var five_colors=[{"type":0,"size":3},{"type":1,"size":3},{"type":2,"size":3},{"type":5,"size":3}]
	five_result=five_battle.resolve(five_colors)
	assert(is_equal_approx(five_result.leader_multipliers[0],1.25))
	five_colors.append({"type":3,"size":3})
	five_result=five_battle.resolve(five_colors)
	assert(is_equal_approx(five_result.leader_multipliers[0],1.25*1.65))
	five_colors.append({"type":4,"size":3})
	five_result=five_battle.resolve(five_colors)
	assert(is_equal_approx(five_result.leader_multipliers[0],1.25*1.65*1.25))
	five_battle.setup(raw.cards,["CN04","CN01"],[five_target])
	five_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(12)
	b.cells.assign([2,2,2,2,2,2,1,1,1,1,1,1,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5])
	assert(five_battle.cast_skill(0,b).changed.size()==12 and b.cells.count(0)==6 and b.cells.count(3)==6)
	five_battle.cooldown=1
	five_result=five_battle.resolve([{"type":0,"size":3},{"type":3,"size":3}])
	assert(is_equal_approx(five_result.leader_multipliers[0],1.45*1.55) and five_result.received==roundi(five_target.attack*0.8))
	assert(five_result.member_hits[0]==roundi(five_battle.team[0].attack*1.2*1.45*1.55*1.25))
	five_battle.resolve([])
	assert(five_battle.buffs.is_empty())
	five_battle.setup(raw.cards,["CN05"],[five_target])
	five_battle.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(12)
	b.cells.fill(3)
	var delay_before=five_battle.cooldown
	var underworld=five_battle.cast_skill(0,b)
	assert(underworld.shield==2 and five_battle.cooldown==delay_before+2 and b.cells.count(4)==7)
	five_battle.hp=roundi(five_battle.max_hp*0.39)
	five_result=five_battle.resolve([{"type":4,"size":3},{"type":5,"size":3}])
	assert(is_equal_approx(five_result.leader_multipliers[0],1.55*1.5))
	five_battle.hp=roundi(five_battle.max_hp*0.39)
	five_battle.cooldown=1
	five_result=five_battle.resolve([{"type":4,"size":3}])
	assert(is_equal_approx(five_result.leader_multipliers[0],1.55))
	assert(five_result.received==roundi(five_target.attack*0.7*0.75*0.85) and five_battle.shield_turns==0)
	print("PASS: Chinese fivefold five active and leader skills, streak continuity/reset, rainbow, pairs, conversion, delay and damage reduction")

	# Norse rune leaders: four same-element cards unlock the roster bonus.
	# Enhanced-orb coefficient affects only actually cleared matching runes.
	var norse=Battle.new()
	var norse_target: Dictionary=Battle.ENCOUNTERS[0].duplicate(true)
	norse_target.hp=100000
	norse_target.period=20
	norse_target.element=4
	var rune_cases=[
		["MY11","D001","D002","D003",4,1.65,0.15],
		["MY12","L001","L002","L003",3,1.65,0.2],
		["MY13","F001","F002","F003",1,1.65,0.15],
		["MY14","G001","G002","G003",2,1.6,0.15],
		["MY15","W001","W002","W003",0,1.6,0.15]
	]
	for spec in rune_cases:
		var rune_type: int=spec[4]
		var rune_base: float=spec[5]
		var rune_power: float=spec[6]
		var other: String="D001" if rune_type!=4 else "W001"
		norse.setup(raw.cards,[spec[0],spec[1],spec[2],other],[norse_target])
		norse.skill_cd.fill(0) # Ready-skill effect fixture.
		var rune_group=[{"type":rune_type,"size":3,"enhanced":2}]
		var rune_result=norse.resolve(rune_group)
		assert(is_equal_approx(rune_result.leader_multipliers[0],rune_base))
		assert(is_equal_approx(rune_result.leader_multipliers[3],1.0))
		assert(rune_result.member_hits[0]==roundi(norse.team[0].attack*(1.0+2*(0.15+rune_power))*rune_base*Battle.affinity(rune_type,4)))
		norse.setup(raw.cards,[spec[0],spec[1],spec[2],spec[3],other],[norse_target])
		norse.skill_cd.fill(0) # Ready-skill effect fixture.
		rune_result=norse.resolve(rune_group)
		assert(is_equal_approx(rune_result.leader_multipliers[0],rune_base*1.5))
		assert(rune_result.member_hits[0]==roundi(norse.team[0].attack*(1.0+2*(0.15+rune_power))*rune_base*1.5*Battle.affinity(rune_type,4)))
		assert(is_equal_approx(norse._rune_power_bonus(rune_type),rune_power))
		assert(is_equal_approx(norse._rune_power_bonus((rune_type+1)%5),0.0))
		norse.reset()
		norse.skill_cd.fill(0) # Ready-skill effect fixture.
		rune_result=norse.resolve([{"type":rune_type,"size":3}])
		assert(rune_result.member_hits[0]==roundi(norse.team[0].attack*rune_base*1.5*Battle.affinity(rune_type,4)))
		norse.reset()
		norse.skill_cd.fill(0) # Ready-skill effect fixture.
		norse.leader_enabled=false
		rune_result=norse.resolve(rune_group)
		assert(rune_result.member_hits[0]==roundi(norse.team[0].attack*1.3*Battle.affinity(rune_type,4)))
		norse.leader_enabled=true
	# Verify each active, including marks, direct damage, healing and shield.
	norse.setup(raw.cards,["MY11"],[norse_target])
	norse.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(7)
	b.cells.fill(4)
	var move_before=norse.move_limit()
	assert(norse.cast_skill(0,b).changed.size()==8 and is_equal_approx(norse.move_limit(),move_before+3))
	assert(norse.resolve([{"type":4,"size":3}]).effective_combo==3 and norse.buffs.is_empty())
	norse.setup(raw.cards,["MY12"],[norse_target])
	norse.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(7)
	b.cells.fill(2)
	b.set_mark(0,Board.Mark.LOCKED)
	var hammer=norse.cast_skill(0,b)
	assert(hammer.damage==roundi(norse.team[0].attack*4*1.5) and b.cells.count(3)==8 and b.cells[0]==2)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==8)
	norse.setup(raw.cards,["MY13"],[norse_target])
	norse.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(7)
	b.cells.assign([0,0,0,0,0,0,4,4,4,4,4,4,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5])
	assert(not norse.cast_skill(0,b).is_empty() and b.cells.count(1)==12)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==8)
	norse.setup(raw.cards,["MY14"],[norse_target])
	norse.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(7)
	b.cells.fill(1)
	norse.hp=1
	assert(norse.cast_skill(0,b).heal==roundi(norse.max_hp*0.35) and b.cells.count(2)==7)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==7)
	norse.setup(raw.cards,["MY15"],[norse_target])
	norse.skill_cd.fill(0) # Ready-skill effect fixture.
	b.reset(7)
	b.cells.fill(1)
	assert(norse.cast_skill(0,b).shield==2 and b.cells.count(0)==7)
	assert(range(30).filter(func(i): return b.mark_at(i)==Board.Mark.ENHANCED).size()==7)
	norse.cooldown=1
	assert(norse.resolve([{"type":0,"size":5}]).received==roundi(norse_target.attack*0.55*0.8))
	print("PASS: Norse rune five active skills, three/four member threshold, exact enhanced damage, other colors and disabled leader")


	# Free summon offers all saves one new card; paid draws are uniform and unique.
	var summoner=Profile.new()
	summoner.setup(raw.cards)
	var old_save=summoner.snapshot()
	old_save.erase("free_summon_used")
	assert(summoner.restore(old_save) and summoner.summon_price()==0)
	assert(summoner.summon_candidates("中國").size()==5)
	summoner.summon_rng.seed=123
	var first=summoner.summon("中國")
	assert(first.begins_with("CN") and summoner.gold==0 and summoner.owned.size()==7)
	assert(summoner.state_for(first)==Profile.default_growth())
	assert(summoner.free_summon_used and summoner.summon_price()==100)
	assert(summoner.summon("中國")=="" and summoner.owned.size()==7)
	var saved_draw=summoner.snapshot()
	var loaded_draw=Profile.new()
	loaded_draw.setup(raw.cards)
	assert(loaded_draw.restore(saved_draw) and loaded_draw.free_summon_used and first in loaded_draw.owned)
	loaded_draw.gold=400
	for i in range(4):
		var pulled=loaded_draw.summon("中國")
		assert(pulled.begins_with("CN") and pulled!=first)
	assert(loaded_draw.summon_candidates("中國").is_empty() and loaded_draw.gold==0)
	loaded_draw.gold=100
	assert(loaded_draw.summon("中國")=="" and loaded_draw.gold==100)
	assert(loaded_draw.summon("非法卡池")=="" and loaded_draw.gold==100)
	assert(loaded_draw.equip(0,first))
	myth.setup(raw.cards,["CN03","W001"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	myth.skill_cd[1]=3
	assert(not myth.cast_skill(0,b).is_empty() and myth.skill_cd[1]==2 and myth.skill_cd[0]==7)
	myth.setup(raw.cards,["JP01"])
	myth.skill_cd.fill(0) # Ready-skill effect fixture.
	myth.hp=50
	b.cells.fill(1)
	assert(not myth.cast_skill(0,b).is_empty())
	assert(myth.resolve([{"type":5,"size":3}]).heal==150)
	print("PASS: summon pool, free entitlement migration, duplicate prevention, price, empty pool, equip, cooldown recharge and recovery buff")

	var stages=preload("res://scripts/stages.gd")
	var trials=Profile.new()
	trials.setup(raw.cards)
	assert(trials.summon_price("黑金")==500 and trials.summon_candidates("黑金").size()==5)
	assert(trials.summon_candidates("全部").size()==94)
	assert(trials.summon("黑金")=="" and not trials.free_summon_used)
	for region in range(5):
		assert(trials.stage_unlocked(region,0) and not trials.stage_unlocked(region,2))
		assert(trials.award_stage(region,2).is_empty())
		for difficulty in range(3):
			var stage=stages.encounters(region,difficulty)
			assert(stage.size()==3 and stage[2].skill==stages.SKILLS[region])
			var reward=trials.award_stage(region,difficulty)
			assert(reward.first and reward.gold==stages.BASE_GOLD[difficulty]+stages.FIRST_BONUS[difficulty])
			assert(trials.stage_completed(region,difficulty))
			if difficulty==2:
				assert(reward.card==stages.BLACK_REWARDS[region])
			assert(not trials.award_stage(region,difficulty).first and trials.award_stage(region,difficulty).card=="")
	assert(trials.summon_candidates("黑金").is_empty())
	# Star trials unlock only after Hell and award exclusive cards exactly once.
	for region in range(5):
		assert(trials.stage_unlocked(region,3))
		var gauntlet: Array=stages.encounters(region,3)
		assert(gauntlet.size()==5 and not gauntlet[3].boss and gauntlet[4].boss)
		assert(gauntlet[0].natural_guard==4 and gauntlet[4].natural_guard==5)
		assert(gauntlet[1].has("element_guard") and gauntlet[4].has("phase_art"))
		var exclusive: String=stages.ASCENSION_REWARDS[region]
		assert(not exclusive in trials.summon_candidates("全部"))
		var clear=trials.award_stage(region,3)
		assert(clear.first and clear.card==exclusive and clear.gold==1000)
		assert(trials.award_stage(region,3).card=="")
	print("PASS: five five-floor Star trials, exclusive one-time card rewards")
	var stage_save=Profile.new()
	stage_save.setup(raw.cards)
	assert(stage_save.restore(trials.snapshot()) and stage_save.stage_completed(4,3) and "AS05" in stage_save.owned)
	stage_save.setup(raw.cards)
	stage_save.gold=500
	assert(stage_save.summon("黑金").begins_with("BG") and stage_save.gold==0 and not stage_save.free_summon_used)
	assert(not stage_save.stage_unlocked(0,3) and stage_save.award_stage(0,3).is_empty())
	var star=Battle.new()
	star.leader_enabled=false
	var shield_enemy=[{"id":"test","name":"test","hp":999999,"attack":1,"period":99,"element":2,"skill":"","natural_guard":5}]
	star.setup(raw.cards,["AS04"],shield_enemy)
	star.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(star._shield_multiplier(3,7,false,4)==0.25)
	assert(star._shield_multiplier(3,5,false,5)==1.0)
	assert(star._shield_multiplier(3,0,true)==0.25)
	b.reset(42)
	assert(not star.cast_skill(0,b).is_empty())
	var four=[{"type":3,"size":3},{"type":0,"size":3},{"type":1,"size":3},{"type":2,"size":3}]
	var fake_combo=star.resolve(four)
	assert(fake_combo.effective_combo==6)
	star.reset()
	star.skill_cd.fill(0) # Ready-skill effect fixture.
	star.enemy.erase("natural_guard")
	assert(not star.cast_skill(0,b).is_empty())
	var full=star.resolve(four)
	assert(abs(fake_combo.damage-roundi(full.damage*0.25))<=1)
	print("PASS: natural shield cannot be bypassed with virtual combos, skills and direct hits")
	var stage_battle=Battle.new()
	stage_battle.leader_enabled=false
	stage_battle.setup(raw.cards,["W001"],[stages.encounters(3,0)[2]])
	stage_battle.cooldown=2
	var guarded=stage_battle.resolve([{"type":0,"size":3}]).damage
	stage_battle.reset()
	stage_battle.enemy.skill=""
	stage_battle.cooldown=2
	assert(abs(guarded-roundi(stage_battle.resolve([{"type":0,"size":3}]).damage*0.25))<=1)
	stage_battle.setup(raw.cards,Profile.STARTERS,[stages.encounters(4,0)[2]])
	stage_battle.enemy_hp-=500
	stage_battle.cooldown=1
	assert(stage_battle.resolve([]).enemy_heal>0)
	stage_battle.setup(raw.cards,Profile.STARTERS,[stages.encounters(0,0)[2]])
	stage_battle.cooldown=1
	b.cells.fill(5)
	assert(stage_battle.resolve([]).enemy_skill and stage_battle.apply_enemy_skill(b).size()==5 and b.cells.count(0)==5)
	print("PASS: 15 trials, rewards, progress restore, exclusive black-gold summon and boss mechanics")
	var assets=Assets.new()
	var img=Image.create(12,16,false,Image.FORMAT_RGBA8)
	img.fill(Color.RED)
	var png=img.save_png_to_buffer()
	assert(assets.import_one("portrait","W001","png",png))
	assert(not assets.enabled and assets.texture_for("W001")==null)
	assets.enabled=true
	assert(assets.texture_for("W001").get_size()==Vector2(12,16))
	assert(not assets.import_one("portrait","invalid","png",png))
	# Valid JSON pack can provide a separate icon without changing card stats.
	var pack={"version":1,"cards":[{"id":"W001","name":"Test card","icon":{"format":"png","data":Marshalls.raw_to_base64(png)}}]}
	assert(assets.import_pack(JSON.stringify(pack).to_utf8_buffer()))
	assert(assets.icons.has("W001") and assets.names.W001=="Test card")
	var bad={"version":1,"cards":[{"id":"F001","name":"Not committed"},{"id":"bad"}]}
	assert(not assets.import_pack(JSON.stringify(bad).to_utf8_buffer()))
	assert(not assets.names.has("F001"))
	var wav=PackedByteArray([82,73,70,70,38,0,0,0,87,65,86,69,102,109,116,32,16,0,0,0,1,0,1,0,64,31,0,0,128,62,0,0,2,0,16,0,100,97,116,97,2,0,0,0,0,0])
	assert(assets.import_one("sound","match","wav",wav))
	assert(assets.sound_for("match")!=null)
	assets.enabled=false
	assert(assets.sound_for("match")==null and assets.texture_for("W001")==null)
	assets.clear()
	assert(assets.portraits.is_empty() and assets.sounds.is_empty() and assets.names.is_empty())
	print("PASS: local asset opt-in, PNG/WAV import, JSON atomicity, disable, clear")
	_expansion(raw.cards)
	quit()


func _expansion(cards: Array) -> void:
	assert(cards.size()==120)
	var test=Battle.new()
	var dummy=[{"id":"dummy","name":"Dummy","hp":99999999,"attack":100,"period":99,"element":0,"skill":"","boss":false}]
	var b=Board.new()
	var ids=[]
	for card in cards.slice(60,80):
		assert(not card.id in ids and card.rarity==6 and card.max_level==99)
		ids.append(card.id)
		test.setup(cards,[card.id,"W001"],dummy)
		test.skill_cd.fill(0) # Ready-skill effect fixture.
		test.hp=roundi(test.max_hp*.35)
		test.skill_cd[1]=4
		b.reset(123)
		b.cells.assign([0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5])
		b.set_mark(0,Board.Mark.BURNING)
		assert(test.skill_reason(0,b)=="")
		var result=test.cast_skill(0,b)
		assert(not result.is_empty() and test.skill_cd[0]==int(card.active_skill.cooldown_turns))
		assert(not result.changed.is_empty() or result.heal>0 or result.damage>0 or result.shield>0 or not test.buffs.is_empty() or test.skill_cd[1]<4 or test.cooldown>99)
		assert(test.cast_skill(0,b).is_empty())
		var e=Battle.ELEMENTS.find(card.element)
		var attack_groups=[{"type":e,"size":3,"enhanced":3},{"type":e,"size":3},{"type":(e+1)%5,"size":3},{"type":(e+2)%5,"size":3},{"type":5,"size":3}]
		var damage=test.resolve(attack_groups)
		assert(damage.member_hits[0]>0)
		assert(test.skill_cd[0]==int(card.active_skill.cooldown_turns)-1)
		test.setup(cards,[card.id,"W001"],dummy)
		test.skill_cd.fill(0) # Ready-skill effect fixture.
		assert(test.set_leader(1) and test.leader_effects()==test.team[1].leader.effects)
	# All new cards can be pulled, equipped, trained/evolved, and restored without migration.
	var p=Profile.new()
	p.setup(cards)
	var legacy=p.snapshot()
	for series in ["凱爾特","美索不達米亞","星界機械","荒野獸靈"]:
		assert(p.summon_candidates(series).size()==5)
		for i in range(5):
			p.gold=100000
			var id=p.summon(series)
			assert(id in ids and p.series_for(id)==series and p.equip(0,id))
			assert(p.train(id))
			p.add_xp(id,9999999)
			assert(p.state_for(id).level==99 and p.evolve(id) and p.rarity_for(id)==7)
		assert(p.summon_candidates(series).is_empty())
	var saved=p.snapshot()
	assert(p.restore(legacy) and p.owned.size()==6)
	assert(p.restore(saved) and p.owned.size()==26)
	# Energy is independent, earned once per cast and own-element completed turn.
	test.leader_enabled=false
	test.setup(cards,["MC01","MC02"],dummy)
	test.skill_cd.fill(0) # Ready-skill effect fixture.
	var water=[{"type":0,"size":3}]
	b.reset(12)
	assert(test.energy==[0,0])
	assert(not test.cast_skill(0,b).is_empty() and test.energy==[1,0])
	test.resolve([])
	assert(test.energy==[1,0])
	var base=test.resolve(water).member_hits[0]
	assert(test.energy==[2,0])
	var charged=test.resolve(water).member_hits[0]
	assert(charged==base+roundi(base*.5) and test.energy==[0,0])
	test.resolve([{"type":1,"size":3},{"type":1,"size":3}])
	assert(test.energy==[0,1])
	test.reset()
	test.skill_cd.fill(0) # Ready-skill effect fixture.
	assert(test.energy==[0,0])
	for id in ["MC01","MC02","MC03","MC04","MC05"]:
		test.setup(cards,[id],dummy)
		test.skill_cd.fill(0) # Ready-skill effect fixture.
		var cap=int(test.energy_effect(0).cap)
		# Explicitly test cap in the isolated generic helper.
		for j in range(cap+2):
			test._charge_energy(0)
		assert(test.energy[0]==cap)
		test.resolve([])
		assert(test.energy[0]==cap)
		var e=int(test.team[0].element)
		test.resolve([{"type":e,"size":3}])
		assert(test.energy[0]==0)
	# Exact threshold: two water groups yield one follow-up; one group does not.
	test.setup(cards,["WB01"],dummy)
	test.skill_cd.fill(0) # Ready-skill effect fixture.
	var single=test.resolve(water).member_hits[0]
	var double=test.resolve([{"type":0,"size":3},{"type":0,"size":3}]).member_hits[0]
	var raw=roundi(test.team[0].attack*2*1.2)
	assert(single==test.team[0].attack and double==raw+roundi(raw*.5))
	# Consecutive fire streak resets on missed turn, unlike legacy BG charge.
	test.leader_enabled=true
	test.setup(cards,["CE02"],dummy)
	test.skill_cd.fill(0) # Ready-skill effect fixture.
	var fire=[{"type":1,"size":3}]
	test.resolve(fire)
	test.resolve(fire)
	assert(test.leader_charge==2)
	test.resolve([])
	assert(test.leader_charge==0)
	test.resolve(fire)
	test.resolve(fire)
	assert(test.resolve(fire).charge_burst and test.leader_charge==0)
	# Pure race bonus requires exactly six, including existing eligible members.
	for race_ids in [["MC01","MC02","MC03","MC04","MC05","AS04"],["WB01","WB02","WB03","WB04","WB05","W002"]]:
		# Pick another same-race card from the actual catalog rather than assume old identities.
		var race="construct" if race_ids[0]=="MC01" else "beast"
		var existing=cards.slice(0,60).filter(func(c): return c.race==race)
		assert(not existing.is_empty())
		race_ids[5]=existing[0].id
		test.setup(cards,race_ids,dummy)
		test.skill_cd.fill(0) # Ready-skill effect fixture.
		var pure=test.resolve([{"type":0,"size":3}]).leader_multipliers[0]
		assert(pure>2.0)
		race_ids[5]="F001" if test.team[5].race!=cards[1].race else "W001"
		if cards.filter(func(c):return c.id==race_ids[5])[0].race==race:
			race_ids[5]="CE01"
		test.setup(cards,race_ids,dummy)
		test.skill_cd.fill(0) # Ready-skill effect fixture.
		assert(test.resolve([{"type":0,"size":3}]).leader_multipliers[0]<pure)
	print("PASS: 20 expansion actives, cooldown, 4 pools/growth/save, energy cap and reset, follow-up, consecutive streak and pure race leadership")
