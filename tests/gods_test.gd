extends "res://tests/adventure_test.gd"
const C=preload("res://scripts/challenge.gd")
const Growth=preload("res://scripts/growth.gd")

func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var profile=P.new()
	profile.setup(cards)
	var previous=profile.snapshot()
	var ids={}
	var signatures={}
	var new_cards=cards.slice(90)
	check(cards.size()==120 and new_cards.size()==30,"catalog totals")
	for card in cards:
		check(not ids.has(card.id) and B.ELEMENTS.has(card.element) and card.race in ["god","human","beast","spirit","demon","dragon","construct"],"valid identity "+card.id)
		ids[card.id]=true
	for card in new_cards:
		var id=card.id
		var stats=card.stats.max_level
		check(stats.hp>0 and stats.attack>0 and stats.recovery>0 and card.description.length()>0 and Growth.rules().abilities.has(id),"growth and description "+id)
		for key in ["active_skill","leader_skill","passive_skill"]:
			check(not card[key].effects.is_empty() and not signatures.has(card[key].id),"unique skill "+card[key].id)
			signatures[card[key].id]=true
		var f=dummy([],150)
		f.period=1
		f.attack=30
		var b=fight([id,"W001"],[f],card.max_level)
		var board=Board.new()
		board.reset(42)
		board.cells.assign([0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5,0,1,2,3,4,5])
		board.set_mark(6,Board.Mark.LOCKED)
		board.set_mark(7,Board.Mark.FROZEN)
		board.set_mark(8,Board.Mark.BURNING)
		check(b.skill_cd[0]>0 and b.skill_reason(0,board)=="冷卻中","opening CD "+id)
		b.skill_cd[0]=0
		b.skill_cd[1]=4
		b.hp=int(b.max_hp*.35)
		var before_hp=b.hp
		var result=b.cast_skill(0,board)
		check(not result.is_empty() and b.skill_cd[0]==card.active_skill.cooldown_turns,"cast "+id)
		check(not result.is_empty() and (not result.changed.is_empty() or result.heal>0 or result.shield>0 or result.sacrifice>0 or b.cooldown>1 or b.skill_cd[1]<4 or b.buffs.any(func(buff): return not buff.type in ["new_cast_lock","new_delay_lock"])),"observable active "+id)
		check(b.cast_skill(0,board).is_empty(),"no repeated cast "+id)
		if id=="DC02":
			check(b.hp==before_hp-maxi(1,roundi(before_hp*.25)) and b.hp>=1,"percentage cost")
			var lethal=fight([id,"W001"],[f])
			lethal.skill_cd[0]=0
			lethal.hp=1
			check(lethal.cast_skill(0,board).is_empty() and lethal.hp==1 and lethal.buffs.is_empty(),"reject 1 HP before applying effects")
		var typ=B.ELEMENTS.find(card.element)
		var groups=[g(typ,0,3),g(typ,0,3),g((typ+1)%5),g((typ+2)%5),g((typ+3)%5),g((typ+4)%5)]
		var hit=b.resolve(groups)
		check(hit.member_hits[0]>0 and b.skill_cd[0]<card.active_skill.cooldown_turns,"real matched damage and CD tick "+id)
		# Compare actual damage/healing/guard/time against a fixture without this card's leader or passive.
		var with_skill=fight([id,"W001"],[f],card.max_level)
		var without=fight([id,"W001"],[f],card.max_level)
		without.team[0].leader={"effects":[]}
		without.team[0].passive={"effects":[]}
		without._recalculate_stats()
		with_skill.hp=int(with_skill.max_hp*.32)
		without.hp=int(without.max_hp*.32)
		var lead_hit=with_skill.resolve(groups)
		var plain=without.resolve(groups)
		check(lead_hit.member_hits[0]>plain.member_hits[0],"leader damage "+id)
		var passive_only=fight([id,"W001"],[f],card.max_level)
		var control=fight([id,"W001"],[f],card.max_level)
		passive_only.leader_enabled=false
		control.leader_enabled=false
		control.team[0].passive={"effects":[]}
		passive_only._recalculate_stats()
		control._recalculate_stats()
		passive_only.hp=int(passive_only.max_hp*.32)
		control.hp=int(control.max_hp*.32)
		var type=card.passive_skill.effects[0].type
		if type=="passive_time":
			check(passive_only.move_limit()>control.move_limit(),"passive time "+id)
		elif type=="passive_recovery":
			check(passive_only.recovery>control.recovery,"passive recovery "+id)
		else:
			passive_only.resolve(groups)
			control.resolve(groups)
			passive_only.hp=int(passive_only.max_hp*.32)
			control.hp=int(control.max_hp*.32)
			var x=passive_only.resolve(groups)
			var y=control.resolve(groups)
			check(x.received<y.received if type=="passive_guard" else x.member_hits[0]>y.member_hits[0],"triggered "+type+" "+id)
		check(id in profile.summon_candidates("全部") and id in profile.summon_candidates(profile.summon_pool_for(id)),"eligible pool "+id)
	var locked=fight(["GH05","DC01","FS05","IN05","W001","F001"],[dummy()])
	var lock_board=Board.new()
	lock_board.reset(9)
	locked.skill_cd.fill(0)
	var original_cd=locked.cooldown
	check(not locked.cast_skill(0,lock_board).is_empty() and locked.cooldown==original_cd+1,"first delay")
	lock_board.set_mark(0,Board.Mark.FROZEN)
	check(not locked.cast_skill(1,lock_board).is_empty() and locked.cooldown==original_cd+1,"second delay limited, cleanse still works")
	locked.skill_cd[0]=0
	check(locked.cast_skill(0,lock_board).is_empty(),"per-caster same-turn guard even if recharged")
	for i in range(3): locked.resolve([])
	locked.skill_cd[0]=0
	var after_cd=locked.cooldown
	check(not locked.cast_skill(0,lock_board).is_empty() and locked.cooldown==after_cd+1,"delay recovers after 3 turns")
	check(signatures.size()==90,"90 skill ids")
	for pool in ["印度","人族遠征軍","原初龍裔","深淵契約","幻境妖靈","希臘"]:
		var count=10 if pool=="希臘" else 5
		check(profile.summon_candidates(pool).size()==count,"pool "+pool)
		for i in range(count):
			profile.gold=100000
			var id=profile.summon(pool)
			check(not id.is_empty() and profile.summon_pool_for(id)==pool,"summon "+pool)
		check(profile.summon_candidates(pool).is_empty(),"no duplicate "+pool)
	for id in profile.summon_candidates("全部"):
		check(not profile.catalog[id].get("black_gold",false) and not profile.catalog[id].get("trial_exclusive",false) and not profile.catalog[id].has("adventure_exclusive"),"limited exclusion "+id)
	var saved=profile.snapshot()
	check(profile.restore(previous) and profile.restore(saved),"old and expanded save restore")
	for prefix in ["IN","GH","HM","PD","DC","FS"]:
		var team=[]
		for i in range(1,6): team.append(prefix+"%02d"%i)
		team.append("W001")
		check(simulate(A.get_stage("M05"),team,65,"","gods "+prefix),"controlled team win "+prefix)
		for id in team:
			if not id in profile.owned: profile.owned.append(id)
			profile.growth[id]=P.default_growth()
		profile.team_ids.assign(team)
		profile.leader_id=team[0]
		for i in range(1,13): profile.award_adventure("M%02d"%i,{"won":true})
		profile.challenge_records.tower={"highest":30,"turns":60,"combo":8,"milestones":[5,10,15,20,25,30],"titles":["星塔探險者","元素征服者"]}
		for mode in ["tower","infinite"]:
			profile.challenge_run={}
			check(profile.begin_long_challenge(mode,731),"long challenge "+prefix+" "+mode)
			var b=fight(team,[profile.challenge_run.config],1)
			var board=Board.new()
			board.reset(731)
			profile.challenge_run.state=C.capture(b,board)
			var clone=P.new()
			clone.setup(cards)
			check(clone.restore(JSON.parse_string(JSON.stringify(profile.snapshot()))),"snapshot new team "+prefix+" "+mode)
			var b2=fight(team,[clone.challenge_run.config],1)
			var board2=Board.new()
			C.restore_state(b2,board2,clone.challenge_run.state)
			check(C.capture(b,board)==C.capture(b2,board2),"checkpoint equality "+prefix+" "+mode)
	print("GODS checks=",checks," failures=",failures)
	quit(1 if failures else 0)
