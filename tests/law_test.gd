extends "res://tests/adventure_test.gd"
const Law=preload("res://scripts/law.gd")
const C=preload("res://scripts/challenge.gd")
func actual(board,route: Array) -> Array:
	for i in range(1,route.size()):
		if not board.swap(route[i-1],route[i]): return []
	var records=[]
	for wave in range(64):
		var groups=board.matches()
		if groups.is_empty(): break
		for group in groups: records.append(board.group_record(group,wave))
		board.clear_groups(groups)
		board.refill()
	return records
func race_record(code: int,typ: int=0) -> Dictionary:
	return {"type":typ,"size":3,"wave":0,"races":[code,code,code],"cells":[0,1,2],"rifts":[],"stars":[]}
func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var stages=A.by_category("law")
	check(stages.size()==5 and stages.map(func(s): return s.floors.size())==[4,5,5,6,7],"27 floors")
	var all_ids=A.all().map(func(s): return s.id)
	check(all_ids.size()==44 and all_ids.size()==Array(all_ids).filter(func(id): return all_ids.count(id)==1).size(),"unique stage IDs including resources and awakening")
	var unlock={}
	check(not A.requirements_met(stages[0],unlock),"M08 gate")
	unlock.M08=true
	check(A.requirements_met(stages[0],unlock) and A.requirements_met(stages[1],unlock) and not A.requirements_met(stages[2],unlock),"initial gates")
	unlock.LAW01=true
	check(not A.requirements_met(stages[2],unlock),"both trials required")
	unlock.LAW02=true
	check(A.requirements_met(stages[2],unlock) and not A.requirements_met(stages[3],unlock),"terrain gate")
	unlock.LAW03=true
	unlock.M16=true
	check(A.requirements_met(stages[3],unlock) and not A.requirements_met(stages[4],unlock),"chapter four gate")
	unlock.LAW04=true
	check(A.requirements_met(stages[4],unlock),"final gate")
	var board=Board.new()
	for code in range(1,8):
		for typ in range(6):
			board.reset(42+typ)
			board.cells[0]=typ
			board.cells[1]=typ
			board.cells[2]=typ
			board.races[0]=code
			board.races[1]=code
			board.races[2]=code
			board.terrain[0]=2
			for mark in range(5):
				board.set_mark(0,mark)
				check(board.race_at(0)==code and board.terrain_at(0)==2,"independent mark")
			board.set_mark(0,0)
			check(board.swap(0,6) and board.race_at(6)==code and board.terrain_at(0)==2,"swap and fixed terrain")
			check(board.swap(6,0),"swap back")
			board.cells[0]=typ
			var records=[board.group_record([0,1,2],0)]
			var d=B.summarize_turn(records)
			check(d.races[code]==3 and d.first_matched[typ]==3 and d.first_stars==[0],"actual counts")
			board.clear_groups([[0,1,2]])
			check(board.race_at(0)==0 and board.terrain_at(0)==2,"clear layers")
			board.races[6]=code
			board.clear_groups([[24]])
			board.refill()
			check(board.race_at(12)==code and board.terrain_at(0)==2,"gravity")
	var r=race_record(2)
	r.stars=[0,1,2,3]
	r.rifts=[4,5,6]
	var r2=r.duplicate(true)
	r2.wave=1
	var d=B.summarize_turn([r,r2])
	check(d.races[2]==6 and d.first_races[2]==3 and d.first_combo==1 and d.rifts.size()==3 and d.stars.size()==4,"cascades and dedup")
	check(Law.met({"type":"line","value":3,"element":0,"axis":"horizontal"},d) and not Law.met({"type":"line","value":3,"element":0,"axis":"vertical"},d),"geometry")
	check(Law.met({"type":"first_count","value":3,"element":0},d) and not Law.met({"type":"first_count","value":6,"element":0},d),"first count")
	check(Law.met({"type":"first_exact","value":1},d) and not Law.met({"type":"first_exact","value":2},d),"first combo")
	check(Law.met({"type":"star","value":1},d) and Law.met({"type":"race","value":3,"race":"god","first":true},d),"star and race")
	var teams=[["W001","F001","G001","L001","D001","W002"],["IN01","IN02","IN03","IN04","IN05","GH01"],["PD01","PD02","PD03","PD04","PD05","HM04"]]
	for code in range(1,8):
		var ids=[]
		for card in cards:
			if card.race!=Board.RACES[code]: continue
			if code==7 and not card.get("passive_skill",{}).get("effects",[]).any(func(e): return e.type=="passive_energy"): continue
			ids.append(card.id)
			if ids.size()==6: break
		if ids.is_empty():
			check(false,"race exists "+str(code))
			continue
		var b=fight(ids,[dummy()],50)
		b.hp=roundi(b.max_hp*0.4)
		b.skill_cd[0]=4
		var typ=b.team[0].element
		var result=b.resolve([race_record(code,typ)])
		check(result.race_effect.code==code,"race trigger "+str(code))
		if code==1: check(b.skill_cd[0]==2,"extra cooldown")
		if code==4: check(result.race_guard==roundi(b.max_hp*0.08),"dragon guard")
		if code==5: check(result.race_followup>0,"beast followup")
		if code==6: check(result.race_heal==roundi(b.max_hp*0.05),"spirit heal")
		if code==7: check(b.energy[0]>=2,"construct charge")
		var short=race_record(code,typ)
		short.races=[code,code,0]
		check(b.resolve([short]).race_effect.code==0,"minimum 3")
	var mix=fight(["IN01","W001","F001","G001","L001","D001"],[dummy()],60)
	mix.skill_cd[1]=4
	check(mix.resolve([race_record(1),race_record(2)]).race_effect.code==2,"leader priority, one race effect")
	var b=fight(teams[0],[dummy()],60)
	b.hp=b.max_hp/2
	var result=b.resolve([r,r2])
	check(result.terrain_damage==roundi(b.max_hp*0.10) and result.terrain_heal==roundi(b.max_hp*0.09),"terrain caps")
	for stage in stages:
		for floor in stage.floors:
			for seed in range(32):
				b=fight(teams[seed%3],[floor],75)
				board.reset(seed)
				b.entry_marks(board)
				var route=board.law_route.duplicate()
				var groups=actual(board,route)
				var turn=B.summarize_turn(groups)
				check(not groups.is_empty(),"legal generated drag "+floor.id)
				for guard in Law.guards(b.enemy):
					check(Law.met(guard,turn),"solvable "+floor.id+" "+guard.type)
				check(b._adventure_shield("active",turn)==(1.0 if floor.guards.is_empty() else 0.20),"direct shield")
		for ids in teams:
			b=fight(ids,stage.floors,85)
			board.reset(119)
			b.entry_marks(board)
			var turns=0
			while b.outcome=="active" and turns<120:
				var gs=actual(board,board.law_route.duplicate())
				var td=B.summarize_turn(gs)
				for guard in Law.guards(b.enemy): check(Law.met(guard,td),"progress "+stage.id+" "+guard.type)
				b.resolve(gs)
				b.apply_enemy_skill(board)
				turns+=1
				if b.outcome=="floor_clear":
					b.advance_floor()
					b.entry_marks(board)
				elif b.outcome=="active":
					if not b.phase_event.is_empty(): b.phase_entry_marks(board)
					else: b.prepare_law_turn(board,not gs.is_empty())
			print("LAW ",stage.id," ",ids[0]," turns=",turns," hp=",b.hp," result=",b.outcome)
			check(b.outcome=="won","trial win "+stage.id+" "+ids[0])
	b=fight(teams[0],[stages[3].floors[2]],70)
	board.reset(123)
	b.entry_marks(board)
	b.resolve([])
	b.prepare_law_turn(board,false)
	check(b.enemy.law_turn==1 and Law.guards(b.enemy)[0].type=="first_count","alternate completed turn")
	var before_marks=board.races.duplicate()
	b.prepare_law_turn(board,true)
	check(board.races==before_marks,"no duplicate generation")
	board.terrain[7]=Board.Terrain.STAR
	board.races[7]=6
	var snap=C.capture(b,board)
	var other=Board.new()
	var restored=fight(teams[0],[stages[3].floors[2]],70)
	C.restore_state(restored,other,snap)
	check(C.capture(restored,other)==snap,"law snapshot")
	snap.erase("races")
	snap.erase("terrain")
	snap.erase("law_route")
	snap.erase("law_enemies")
	C.restore_state(restored,other,snap)
	check(other.races.count(0)==30 and other.terrain.count(0)==30,"old snapshot defaults")
	print("LAW TESTS ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
