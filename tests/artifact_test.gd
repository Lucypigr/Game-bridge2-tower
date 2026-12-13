extends "res://tests/adventure_test.gd"
const R=preload("res://scripts/artifact.gd")
const C=preload("res://scripts/challenge.gd")
func equipped(id:String, stages:Array=[], ids:Array=P.STARTERS) -> B:
	var b=B.new()
	b.setup(cards,ids,stages if not stages.is_empty() else [dummy()],{},{},"",R.get_rule(id))
	return b
func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var p=P.new()
	p.setup(cards)
	check(R.all().size()==15 and cards.size()==120,"catalog size")
	check(not p.equip_artifact("AR01"),"locked")
	for i in range(1,13):
		p.award_adventure("M%02d"%i,{"won":true})
		if i<4: check(p.artifact_owned.is_empty(),"chapter gate")
		if i==4: check(p.artifact_owned.size()==5,"chapter rewards")
	for region in range(5):
		for difficulty in range(3): p.award_stage(region,difficulty)
		check("AR%02d"%(region+6) in p.artifact_owned,"hell reward")
	for i in range(1,6):
		check(not p.award_adventure("X%02d"%i,{"won":true}).is_empty(),"challenge clear")
	check(p.artifact_owned.size()==15,"all earned")
	for i in range(5):
		p.switch_preset(i)
		check(p.equip_artifact("AR%02d"%(i+1)),"equip")
	var q=P.new()
	q.setup(cards)
	var old=p.snapshot()
	old.erase("artifact_owned")
	var gold=p.gold
	check(q.restore(old) and q.artifact_owned.size()==15 and q.gold==gold and q.owned==p.owned,"old clear backfill without extra awards")
	for i in range(5):
		q.switch_preset(i)
		check(q.equipped_artifact()=="AR%02d"%(i+1),"distinct preset")
	check(q.equip_artifact("AR01") and q.switch_preset(0) and q.equipped_artifact()=="AR01","shared equipment")
	var board=Board.new()
	var seen={}
	for rule in R.all():
		var b=equipped(rule.id)
		board.reset(71)
		board.cells.fill(3 if rule.id=="AR04" else 2)
		board.set_mark(0,Board.Mark.LOCKED)
		board.set_mark(1,Board.Mark.FROZEN)
		board.set_mark(2,Board.Mark.BURNING)
		b.hp=b.max_hp/2
		b.skill_cd.fill(4)
		var hp=b.hp
		var cds=b.skill_cd.duplicate()
		var energy=b.energy.duplicate()
		var before=board.cells.duplicate()
		var cd=b.cooldown
		check(not seen.has(rule.icon),"unique icon")
		seen[rule.icon]=true
		check(b.artifact_energy==0 and b.cast_artifact(board).is_empty(),"initial zero "+rule.id)
		b.artifact_energy=int(rule.cost)
		var result=b.cast_artifact(board)
		check(not result.is_empty() and b.artifact_used and b.artifact_energy==0 and b.run_turns==0 and b.casts_this_turn==1,"cast "+rule.id)
		check(b.energy==energy and not b.resonance_cast_used,"isolated energy "+rule.id)
		b.artifact_energy=10
		check(b.cast_artifact(board).is_empty() and b.artifact_energy==10,"once per turn "+rule.id)
		if rule.id!="AR11": check(b.skill_cd==cds,"no character cooldown "+rule.id)
		match rule.id:
			"AR01": check(board.cells.count(0)==5 and board.cells[0]==2 and board.cells[1]==2,"water conversion")
			"AR02","AR07","AR15":
				var control=equipped("")
				var groups=[g(1)] if rule.id!="AR15" else [g(0),g(1),g(2),g(3),g(4)]
				control.hp=hp
				var raw=control.enemy_hp
				control.resolve(groups)
				raw-=control.enemy_hp
				var boosted=b.enemy_hp
				b.resolve(groups)
				boosted-=b.enemy_hp
				check(absf(float(boosted)/maxi(raw,1)-float(rule.effects[-1].multiplier))<0.035,"actual attack ratio "+rule.id)
				check(b.buffs.is_empty(),"attack expires")
				if rule.id=="AR07": check(board.mark_at(2)==Board.Mark.NORMAL and board.mark_at(1)==Board.Mark.FROZEN,"fire cleanse")
			"AR03": check(b.hp-hp==roundi(b.max_hp*.25),"heal")
			"AR04": check(board.marks.count(Board.Mark.ENHANCED)==8,"enhance light")
			"AR05": check(board.cells.count(4)==5,"dark conversion")
			"AR06": check(board.cells.count(0)==4 and board.mark_at(1)==Board.Mark.NORMAL and board.mark_at(0)==Board.Mark.LOCKED,"ice cleanse")
			"AR08":
				for n in range(3):
					b.resolve([g(0)])
					check(b.hp==hp+(n+1)*roundi(b.max_hp*.1),"regen turn %d"%n)
				check(b.buffs.is_empty(),"regen expires")
			"AR09":
				b.cooldown=1
				var hit=b.hp
				b.resolve([g(0)],100)
				check(hit-b.hp==55 and not b.artifact_shield and b.shield_turns==0,"50% attack and burn reduction")
			"AR10": check(b.cooldown==cd+1,"delay")
			"AR11": check(b.skill_cd.all(func(n): return n==2),"recharge")
			"AR12": check(board.marks.count(Board.Mark.NORMAL)==30,"all removable hazards")
			"AR13": check(board.marks.count(Board.Mark.ENHANCED)==12,"universal enhance")
			"AR14":
				check(board.cells[0]==before[0] and board.cells[1]==before[1] and board.mark_at(2)==Board.Mark.BURNING,"protected shuffle")
				check(board.cells!=before,"shuffle changed")
	var b=equipped("AR01")
	board.reset(91)
	board.cells.fill(0)
	b.artifact_energy=6
	check(b.cast_artifact(board).is_empty() and b.artifact_energy==6,"no legal target")
	b.enemy.skill_limit=1
	b.casts_this_turn=1
	board.cells.fill(1)
	check(b.cast_artifact(board).is_empty() and b.artifact_energy==6,"enemy skill limit")
	b.casts_this_turn=0
	check(not b.cast_artifact(board).is_empty() and b.active_limit()==1 and b.casts_this_turn==1,"artifact counts in limit")
	b.skill_cd[0]=0
	check(b.cast_skill(0,board).is_empty(),"character blocked by artifact")
	b.resolve([])
	check(b.artifact_energy==0 and not b.artifact_used,"no match no charge")
	b.buffs.append({"type":"extra_combo","turns":1,"amount":3,"source":0})
	b.resolve([g(0),g(1),g(2),g(3)])
	check(b.artifact_energy==1,"virtual combo excluded")
	b.resolve([g(0),g(1),g(2),g(3),g(4,1)])
	check(b.artifact_energy==3,"five natural and cascade")
	b.artifact_energy=9
	b.resolve([g(0),g(1),g(2),g(3),g(4)])
	check(b.artifact_energy==10,"cap")
	var multi=dummy()
	var immune=dummy()
	immune.delay_immune=true
	multi.allies=[immune,dummy()]
	b=equipped("AR10",[multi])
	b.artifact_energy=8
	var states=b.enemy_states()
	b.cast_artifact(board)
	var after=b.enemy_states()
	check(after[0].cd==states[0].cd+1 and after[1].cd==states[1].cd and after[2].cd==states[2].cd+1,"multi-target immunity")
	q.switch_preset(0)
	check(q.begin_long_challenge("tower",42),"tower unlocked")
	check(q.challenge_run.artifact.id=="AR01","locked artifact")
	q.equip_artifact("AR15")
	check(q.challenge_run.artifact.id=="AR01","locked independent of edits")
	b=equipped("AR09",[dummy(),dummy()])
	b.artifact_energy=10
	b.cast_artifact(board)
	b.artifact_energy=7
	var snapshot=C.capture(b,board)
	var restored=equipped("AR09")
	var board2=Board.new()
	board2.reset(4)
	C.restore_state(restored,board2,snapshot)
	check(restored.artifact_used and restored.artifact_shield and restored.artifact_energy==7 and restored.shield_turns==1 and board2.cells==board.cells,"restore artifact state")
	C.rest(restored,board2,0)
	check(restored.artifact_energy==7 and restored.artifact_used,"rest preserves energy")
	b.outcome="floor_clear"
	check(b.advance_floor() and b.artifact_energy==7 and b.artifact_used,"floor preserves")
	for key in ["artifact_energy","artifact_used","artifact_shield"]: snapshot.erase(key)
	restored=equipped("")
	C.restore_state(restored,board2,snapshot)
	check(restored.artifact_energy==0 and not restored.artifact_used,"old snapshot")
	# Each archetype exercises independent energy/cast/resolve in actual encounter formulas.
	var teams=[P.STARTERS,["CE01","ME01","MC01","WB01","SP01","OL01"],["CE01","CE02","CE03","CE04","CE05","W001"],["MC01","MC02","MC03","MC04","MC05","W001"],["WB01","WB02","WB03","WB04","WB05","OL03"],["SP01","SP02","SP03","SP04","SP05","OL01"],["BG01","BG02","BG03","BG04","BG05","OL05"]]
	for i in range(teams.size()):
		b=equipped("AR%02d"%[1,1,15,11,13,8,9][i],[dummy()],teams[i])
		board.reset(100+i)
		for j in range(5): b.resolve([g(0),g(1),g(2),g(3),g(4)])
		check(b.artifact_energy==10 and b.outcome=="active","archetype energy "+str(i))
		b.hp=b.max_hp/2
		b.skill_cd.fill(3)
		check(not b.cast_artifact(board).is_empty(),"archetype cast "+str(i))
	# Full 50-floor controlled tactical pass with artifacts, and generated corridor.
	var tower_id_sets=[teams[2],teams[3],teams[4]]
	var tower_wins=0
	for j in range(tower_id_sets.size()):
		var ids=tower_id_sets[j]
		var floors=C.config().floors
		var run=fight(ids,[floors[0]],90,["rainbow","machine","beast"][j])
		run.artifact=R.get_rule(["AR15","AR08","AR09"][j])
		var grid=Board.new()
		var completed=0
		var uses=0
		for i in range(50):
			var steps=0
			while run.outcome=="active" and steps<50:
				var groups=tactical_groups(grid,run.enemy,int(run.team[0].element),1000+run.run_turns)
				if run.artifact_reason(grid).is_empty():
					if not run.cast_artifact(grid).is_empty(): uses+=1
				run.resolve(groups)
				run.apply_enemy_skill(grid)
				steps+=1
			if run.outcome!="won": break
			completed+=1
			if i==49: break
			if completed%10==0: C.rest(run,grid,0)
			run.advance_challenge_floor(floors[i+1])
			run.entry_marks(grid)
		print("ARTIFACT TOWER ",run.artifact.id," floors=",completed," uses=",uses)
		if completed==50: tower_wins+=1
	check(tower_wins>=2,"two artifact teams clear tower 50")
	# Verify an actual saved equipped run through JSON, and a legacy run without artifacts.
	q.challenge_run.state=C.capture(equipped("AR01"),board)
	q.challenge_run.state.artifact_energy=5
	var saved=JSON.parse_string(JSON.stringify(q.snapshot()))
	var loaded=P.new()
	loaded.setup(cards)
	check(loaded.restore(saved) and loaded.challenge_run.get("artifact",{}).get("id","")=="AR01" and loaded.challenge_run.state.artifact_energy==5,"equipped saved run round trip")
	saved.challenge_run.erase("artifact")
	for key in ["artifact_energy","artifact_used","artifact_shield"]: saved.challenge_run.state.erase(key)
	check(loaded.restore(saved) and not loaded.challenge_run.is_empty() and not loaded.challenge_run.has("artifact"),"legacy run remains resumable")
	var loop=fight(teams[3],[C.floor_config("infinite",1,1234)],90,"machine")
	loop.artifact=R.get_rule("AR08")
	var infinite_board=Board.new()
	var clears=0
	for i in range(1,21):
		var count=0
		while loop.outcome=="active" and count<50:
			var groups=tactical_groups(infinite_board,loop.enemy,int(loop.team[0].element),1000+loop.run_turns)
			if loop.artifact_reason(infinite_board).is_empty(): loop.cast_artifact(infinite_board)
			loop.resolve(groups)
			loop.apply_enemy_skill(infinite_board)
			count+=1
		if loop.outcome!="won": break
		clears+=1
		if i%10==0: C.rest(loop,infinite_board,0)
		loop.advance_challenge_floor(C.floor_config("infinite",i+1,1234))
	check(clears==20,"equipped infinite 20 floors")
	print("ARTIFACT: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
