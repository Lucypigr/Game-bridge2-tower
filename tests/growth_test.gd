extends "res://tests/adventure_test.gd"
const G=preload("res://scripts/growth.gd")
const C=preload("res://scripts/challenge.gd")

func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var p=P.new()
	p.setup(cards)
	check(G.rules().abilities.size()==120 and G.rules().branches.size()==16,"120 ascensions / 16 potentials")
	for card in cards:
		var id: String=card.id
		if not id in p.owned: p.owned.append(id)
		p.growth[id]=P.default_growth()
		p.gold=100000
		check(not p.ascend(id),"initial gate "+id)
		p.growth[id].level=int(card.max_level)
		p.growth[id].evolved=true
		p.growth[id].valid_clears=15
		var base=P.card_stats(card,p.growth[id])
		for i in range(4):
			var coins=p.gold
			check(p.ascend(id) and p.gold==coins-G.COSTS[i] and p.growth[id].ascension==i+1,"ascend "+id+" "+str(i))
		var stats=p.stats_for(id)
		var expected=P.card_stats(card,{"level":card.max_level,"evolved":true,"ascension":3})
		check(stats==expected and stats.hp>=base.hp and stats.attack>=base.attack and stats.recovery>=base.recovery,"stat effect "+id)
		check(not p.ascend(id),"once only "+id)
		check(G.LABELS.has(G.ability(id,p.growth[id])),"IV rule "+id)
		if G.rules().branches.has(id):
			check(not p.unlock_potential(id),"trial gate "+id)
			p.growth[id].awakened_trial=true
			var coins=p.gold
			check(p.unlock_potential(id) and p.gold==coins-p.potential_cost(id) and not p.unlock_potential(id),"one-time fee "+id)
			for branch_id in range(2):
				check(p.choose_branch(id,branch_id),"switch "+id)
				var result=G.effects(id,p.growth[id],card.active_skill.effects)
				var rule=G.branch(id,p.growth[id])
				if rule.type=="modify":
					var idx=-1
					for j in range(card.active_skill.effects.size()):
						if card.active_skill.effects[j].type==rule.effect: idx=j; break
					check(idx>=0 and is_equal_approx(float(result[idx][rule.key]),float(card.active_skill.effects[idx][rule.key]+rule.value if rule.add else rule.value)),"branch value "+id)
				elif rule.type=="append": check(result.size()==card.active_skill.effects.size()+1,"branch appended "+id)
				else: check(rule.type in ["followup","barrier","heal_hit"],"special branch "+id)
				var b=B.new()
				b.setup(cards,[id], [dummy([],999999)],p.growth)
				check(b.team[0].skill.effects==result and b.team[0].asc_ability!="","battle receives locked branch "+id)
				var board=Board.new()
				board.reset(22)
				b.hp=roundi(b.max_hp*0.4)
				b.skill_cd[0]=0 # Ready-skill fixture.
				var cast=b.cast_skill(0,board)
				check(not cast.is_empty(),"cast branch "+id+" "+str(branch_id))
			check(p.gold==coins-p.potential_cost(id),"free switch "+id)
	var q=P.new()
	q.setup(cards)
	check(q.restore(JSON.parse_string(JSON.stringify(p.snapshot()))),"all growth state reload")
	p.setup(cards)
	p.gold=10000
	var n=p.train_batch("W001",100000)
	check(n>0 and p.growth.W001.level==p.level_cap("W001") or p.gold<25,"max affordable training")
	check(p.gold==10000-n*25,"exact charge")
	var legacy=p.snapshot()
	for state in legacy.growth.values():
		for key in ["ascension","valid_clears","awakened_trial","potential","branch"]: state.erase(key)
	check(q.restore(legacy) and q.growth.W001.valid_clears==0,"old save defaults")
	p=q
	var unique={}
	for stage in A.by_category("awakening"):
		check(stage.floors.size()==5 and not p.adventure_unlocked(stage.id),"five floors locked "+stage.id)
		for f in stage.floors:
			check(not unique.has(f.id) and f.hp>0 and f.period>0 and p.catalog.has(f.art),"valid floor "+f.id)
			unique[f.id]=true
	check(unique.size()==25,"25 floors")
	for stage in A.by_category("awakening"):
		check(simulate(stage,["CE01","CE02","CE03","CE04","CE05","W001"],60,"rainbow","awakening rainbow"),"controlled trial win "+stage.id)
		check(simulate(stage,["MC01","MC02","MC03","MC04","MC05","W001"],70,"","awakening machine"),"second team trial win "+stage.id)
	for i in range(1,9): p.award_adventure("M%02d"%i,{"won":true})
	p.growth.W001.level=p.level_cap("W001")
	p.growth.W001.evolved=true
	p.growth.W001.ascension=4
	p.growth.W001.valid_clears=15
	var b=B.new()
	b.setup(cards,P.STARTERS,A.get_stage("AW01").floors,p.growth)
	var token=p.begin_adventure("AW01")
	check(token>0 and p.award_adventure("AW01",{"won":false},token,b.team).is_empty() and p.growth.W001.valid_clears==15,"failed no credit")
	check(not p.award_adventure("AW01",{"won":true},token,b.team).is_empty() and p.growth.W001.awakened_trial and p.growth.W001.valid_clears==16 and not p.growth.F001.awakened_trial,"matching actual team trial")
	check(p.award_adventure("AW01",{"won":true},token,b.team).is_empty() and p.growth.W001.valid_clears==16,"duplicate no credit")
	p.gold=1000
	check(p.unlock_potential("W001"),"qualified unlock")
	check(p.begin_long_challenge("tower",42),"begin locked challenge")
	var locked=p.challenge_run.growth.W001.duplicate(true)
	p.choose_branch("W001",1)
	check(locked.branch==0 and p.challenge_run.growth.W001.branch==0,"snapshot isolated")

	# Explicit combat comparison with identical level/evolution and controlled groups.
	for kind in ["attack","recovery","ward","cooldown","orb"]:
		var cid=""
		for item in cards:
			if G.rules().abilities[item.id].type==kind:
				cid=item.id
				break
		var c=p.catalog[cid]
		var state={"level":c.max_level,"evolved":true,"ascension":3}
		var f=dummy()
		f.attack=1000
		f.period=1
		if kind=="cooldown": f.entry_cd=3
		var aa=B.new()
		var bb=B.new()
		aa.setup(cards,[cid],[f],{cid:state})
		state.ascension=4
		bb.setup(cards,[cid],[f],{cid:state})
		var own=bb.team[0].element
		if kind=="attack":
			var x=aa.resolve([g(own)])
			var y=bb.resolve([g(own)])
			check(y.damage>x.damage,"ascended personal damage")
		elif kind=="recovery":
			aa.hp=1
			bb.hp=1
			f.period=10
			var x=aa.resolve([g(5)])
			var y=bb.resolve([g(5)])
			check(y.heal>x.heal,"ascended healing")
		elif kind=="ward":
			var x=aa.resolve([])
			var y=bb.resolve([])
			check(y.received<x.received and bb.growth_ward_used,"first ward")
			check(aa.resolve([]).received==bb.resolve([]).received,"ward not repeated")
		elif kind=="cooldown":
			check(bb.skill_cd[0]==aa.skill_cd[0]-1,"entry cooldown")
		elif kind=="orb":
			var board=Board.new()
			board.reset(15)
			bb.skill_cd[0]=0 # Ready-skill fixture.
			var cast=bb.cast_skill(0,board)
			check(not cast.is_empty() and board.marks.count(Board.Mark.ENHANCED)>0,"ascension marks")
	print("PASS: growth checks ",checks," failures=",failures)
	quit(1 if failures else 0)
