extends SceneTree
const A=preload("res://scripts/adventure.gd")
const B=preload("res://scripts/battle.gd")
const Board=preload("res://scripts/board.gd")
const P=preload("res://scripts/profile.gd")
const Scene=preload("res://main.tscn")
var cards:Array
var checks=0
var failures=0
func _initialize(): call_deferred("_run")
func check(value: bool,label: String):
	checks+=1
	if not value:
		failures+=1
		push_error("FAIL: "+label)
func g(t: int,wave: int=0,enhanced: int=0) -> Dictionary:
	return {"type":t,"size":3,"wave":wave,"enhanced":enhanced}
func dummy(guards: Array=[],defense: int=0) -> Dictionary:
	return {"id":"D","name":"Dummy","hp":999999,"attack":10,"period":10,"element":0,"skill":"","boss":false,"fixed_stats":true,"guards":guards,"defense":defense}
func fight(ids: Array, stages: Array, level: int=1,rid: String="") -> B:
	var b=B.new()
	var growth={}
	for id in ids:
		var c=cards.filter(func(x): return x.id==id)[0]
		growth[id]={"level":mini(int(c.max_level),level),"xp":0,"evolved":false}
	b.setup(cards,ids,stages,growth,{},rid)
	return b

# Deterministic legal match exercise: construct a board with isolated 3-rune
# groups, swap two adjacent runes and back, then collect actual Board.matches.
# This is a controlled tactical scenario, not a claim about human solve rates.
func tactical_groups(board, enemy: Dictionary, focus: int, seed: int) -> Array:
	board.reset(seed)
	var forbidden=-1
	var first_element=-1
	for guard in enemy.get("guards",[]):
		if guard.type=="forbid": forbidden=int(guard.value)
		if guard.type=="first_element": first_element=int(guard.value)
	var elements=[0,1,2,3,4,focus]
	if seed%2==0: elements[4]=5
	if seed%3==0: elements[5]=5
	if first_element>=0: elements[5]=first_element
	for i in range(elements.size()):
		if elements[i]==forbidden:
			elements[i]=(forbidden+1)%5
	# The board remains exactly 6x5.
	for row in range(3):
		for col in range(6):
			board.cells[row*6+col]=elements[row*2+(0 if col<3 else 1)]
	for row in range(3,5):
		for col in range(6): board.cells[row*6+col]=(col+row+seed)%6
	# A real two-position drag returns to the intended non-random tactical setup.
	board.swap(0,1)
	board.swap(1,0)
	for i in range(0,18,4): board.set_mark(i,Board.Mark.ENHANCED)
	var result=[]
	for wave in range(3):
		var matches=board.matches()
		if matches.is_empty(): break
		for group in matches:
			var count=0
			for cell in group:
				if board.mark_at(cell)==Board.Mark.ENHANCED: count+=1
			result.append({"type":board.cells[group[0]],"size":group.size(),"wave":wave,"enhanced":count})
		board.clear_groups(matches)
		board.refill()
	return result

func simulate(stage: Dictionary,ids: Array,level: int,rid: String,label: String) -> bool:
	var b=fight(ids,stage.floors,level,rid)
	var board=Board.new()
	var steps=0
	var focus=int(b.team[0].element)
	while b.outcome=="active" and steps<120:
		# Vary colors for prism teams; a pure-color leader receives an extra own group.
		var groups=tactical_groups(board,b.enemy,focus,1000+steps)
		# Test an imperfect turn periodically instead of perfect repeated clears.
		if steps%7==3 and groups.size()>3: groups=groups.slice(0,3)
		b.resolve(groups)
		b.apply_enemy_skill(board)
		steps+=1
		if b.outcome=="floor_clear":
			b.advance_floor()
			b.entry_marks(board)
	print("BALANCE ",stage.id," ",label," Lv",level," turns=",steps," hp=",b.hp,"/",b.max_hp," result=",b.outcome)
	return b.outcome=="won"

func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var all=A.all().filter(func(stage): return stage.category!="legacy" and stage.category!="awakening" and stage.category!="law")
	check(all.size()==24 and cards.size()==120,"24 main/resource/extreme stages and 120 cards")
	var floor_total=0
	var ids={}
	var enemy_ids={}
	var counts=[3,3,3,4,4,4,4,5,4,5,5,6,5,5,6,6,3,3,3,6,6,7,8,10]
	for i in range(all.size()):
		var stage: Dictionary=all[i]
		floor_total+=stage.floors.size()
		check(not ids.has(stage.id) and stage.floors.size()==counts[i] and stage.objectives.size()==3 and A.drops(stage).gold==int(stage.reward.gold) and A.drops(stage).xp==int(stage.reward.xp),"stage identity "+stage.id)
		ids[stage.id]=true
		for floor in stage.floors:
			for unit in [floor]+floor.get("allies",[]):
				check(not enemy_ids.has(unit.id) and int(unit.hp)>0 and int(unit.period)>0 and int(unit.attack)>=0 and int(unit.element) in [0,1,2,3,4] and not unit.art.is_empty(),"enemy "+unit.id)
				enemy_ids[unit.id]=true
				for phase in unit.get("phases",[]):
					check(int(phase.hp)>0 and int(phase.period)>0 and not phase.guards.is_empty(),"phase "+unit.id)
	check(floor_total==118,"118 specified floors")
	var data=B.summarize_turn([g(0),g(1),g(2,1,2),g(5,1)],2)
	check(data.first_combo==2 and data.cascade_combo==2 and data.natural_combo==4 and data.enhanced[2]==2 and data.casts==2,"wave data")
	var pairs=[
		["natural",4,[g(0),g(1),g(2,1),g(3,1)],[g(0)]],
		["first",3,[g(0),g(1),g(2)],[g(0),g(1,1),g(2,1)]],
		["element",2,[g(2,1)],[g(5)]],
		["first_element",0,[g(0)],[g(0,1)]],
		["colors",3,[g(0),g(1),g(2)],[g(0),g(1),g(5)]],
		["enhanced",2,[g(0,0,2)],[g(0,0,1)]],
		["forbid",1,[g(0),g(1,1)],[g(0),g(1)]]]
	for pair in pairs:
		var b=fight(P.STARTERS,[dummy([{"type":pair[0],"value":pair[1]}])])
		var good=B.summarize_turn(pair[2])
		var bad=B.summarize_turn(pair[3])
		bad.extra_combo=10
		check(b._adventure_shield("normal",good)==1.0 and b._adventure_shield("followup",good)==1.0,"shield pass "+pair[0])
		check(b._adventure_shield("normal",bad)==0.2 and b._adventure_shield("followup",bad)==0.2 and b._adventure_shield("active",good)==0.2,"shield reject "+pair[0])
	# Verify hit integration rather than only predicate return.
	var b=fight(P.STARTERS,[dummy([{"type":"first","value":2}],20)])
	var plain=fight(P.STARTERS,[dummy([],20)])
	var blocked=b.resolve([g(0),g(1,1)])
	var free=plain.resolve([g(0),g(1,1)])
	check(blocked.damage<free.damage and blocked.turn_data.first_combo==1 and blocked.turn_data.cascade_combo==1,"actual first shield")
	check(plain._defended_damage(55,"normal",{})==35 and plain._defended_damage(5,"normal",{})==1 and plain._defended_damage(0,"normal",{})==0,"armor and minimum damage")
	var direct_ids=["F002","MC02","W001","G001","L001","D001"]
	var direct=fight(direct_ids,[dummy([{"type":"colors","value":3}])])
	direct.resolve([g(0),g(1),g(2)])
	var direct_board=Board.new()
	direct_board.reset(42)
	direct.skill_cd[0]=0 # Ready-skill fixture.
	var direct_result=direct.cast_skill(0,direct_board)
	check(direct_result.damage==roundi(roundi(direct.team[0].attack*4*0.75)*0.2),"active cannot use previous-turn matching")
	var d=dummy()
	d.entry_cd=3
	d.skill_limit=1
	b=fight(P.STARTERS,[d])
	check(b.skill_cd==b.team.map(func(card): return int(card.skill.cooldown_turns)+3),"entry interference")
	var board=Board.new()
	board.reset(42)
	b.skill_cd.fill(0)
	check(not b.cast_skill(0,board).is_empty() and b.casts_this_turn==1 and not b.skill_reason(1,board).is_empty() and b.cast_skill(1,board).is_empty(),"skill cap")
	b.resolve([g(0)])
	check(b.casts_this_turn==0 and b.turn_data.casts==1,"skill counter resets")
	# Actual phase progression with overkill, and no subsequent packet spill.
	var boss=dummy()
	boss.hp=10
	boss.phases=[{"hp":20,"attack":20,"period":2,"element":1,"guards":[]},{"hp":30,"attack":30,"period":1,"element":2,"guards":[]}]
	b=fight(P.STARTERS,[boss])
	b.resolve([g(0),g(1),g(2),g(3),g(4)])
	check(b.enemy_hp==20 and b.enemy.phase_index==2 and b.outcome=="active","overkill phase 1")
	b.resolve([g(0),g(1),g(2),g(3),g(4)])
	check(b.enemy_hp==30 and b.enemy.phase_index==3 and b.outcome=="active","overkill phase 2")
	b.resolve([g(0),g(1),g(2),g(3),g(4)])
	check(b.outcome=="won","phase 3 defeated")
	b=fight(direct_ids,[boss])
	direct_board.reset(42)
	b.skill_cd.fill(0) # Ready-skill fixture.
	check(b.cast_skill(0,direct_board).damage==10 and b.enemy_hp==20,"direct overkill phase gate")
	check(b.cast_skill(1,direct_board).damage==0 and b.enemy_hp==20,"same-turn direct cannot skip phase")
	b.resolve([g(0),g(1),g(2)])
	check(b.enemy_hp==20,"same-turn normal cannot skip phase after active")
	b.resolve([g(0),g(1),g(2)])
	check(b.enemy_hp==30 and b.enemy.phase_index==3,"next turn phase unlock")

	var pair_enemy=dummy()
	pair_enemy.hp=10
	var ally=dummy()
	ally.id="A"
	ally.hp=100
	pair_enemy.allies=[ally]
	b=fight(P.STARTERS,[pair_enemy])
	check(b.select_target(1),"multi target choice")
	b.resolve([g(0),g(1),g(2),g(3),g(4)])
	check(b.outcome=="won","multi retarget")
	# Save / unlocking / independent rewards / failed runs.
	var p=P.new()
	p.setup(cards)
	check(p.adventure_unlocked("M01") and not p.adventure_unlocked("M02") and p.adventure_unlocked("X05"),"unlock rules")
	var old=p.snapshot()
	old.erase("adventure_clears")
	old.erase("adventure_goals")
	check(p.restore(old) and p.adventure_clears.is_empty(),"old v3 save")
	var win={"won":true,"turns":3,"hp_fraction":1.0,"max_combo":8}
	check(p.award_adventure("M02",win).is_empty() and p.award_adventure("M01",{"won":false}).is_empty(),"locked/loss no reward")
	var first=p.award_adventure("M01",win)
	check(first.first and first.goals.size()==3 and p.adventure_unlocked("M02"),"first and three objectives")
	var repeat=p.award_adventure("M01",win)
	check(not repeat.first and repeat.goals.is_empty() and repeat.gold==int(A.get_stage("M01").reward.gold),"repeat base only")
	var restored=P.new()
	restored.setup(cards)
	check(restored.restore(JSON.parse_string(JSON.stringify(p.snapshot()))) and restored.snapshot()==p.snapshot(),"save roundtrip")
	# Fourth chapter unlock, one-time rewards and old save compatibility.
	var chapter_profile=P.new()
	chapter_profile.setup(cards)
	check(not chapter_profile.adventure_unlocked("M13"),"chapter four locked before M12")
	for n in range(1,13):
		chapter_profile.award_adventure("M%02d"%n,win)
	check(chapter_profile.adventure_unlocked("M13") and not chapter_profile.adventure_unlocked("M14"),"chapter four sequential unlock")
	for n in range(13,17):
		var id="M%02d"%n
		var run=chapter_profile.begin_adventure(id)
		var reward=chapter_profile.award_adventure(id,win,run)
		check(reward.first and reward.goals.size()==3 and chapter_profile.award_adventure(id,win,run).is_empty(),"chapter four settlement "+id)
		var again=chapter_profile.award_adventure(id,win,chapter_profile.begin_adventure(id))
		check(not again.first and again.gold==int(A.get_stage(id).reward.gold),"chapter four repeat "+id)
	check(restored.restore(JSON.parse_string(JSON.stringify(chapter_profile.snapshot()))) and restored.adventure_clears.has("M16"),"chapter four save roundtrip")
	# Real scene routes and actual screen interactions.
	var scene=Scene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	scene._press(scene.HOME_ADVENTURE.get_center(),0)
	check(scene.adventure_open,"adventure entrance")
	scene._press(scene._adv_row(0).get_center(),0)
	check(scene.adventure_detail=="M01","main detail")
	scene._press(scene.ADV_FLOOR_NEXT.get_center(),0)
	check(scene.adventure_floor==1,"floor preview")
	scene._press(scene._adv_preset(1).get_center(),0)
	check(scene.profile.preset_index==1,"preset selection")
	scene._press(scene.ADV_START.get_center(),0)
	check(scene.adventure_id=="M01" and not scene.home_open and scene.battle.encounters.size()==3,"enter main")
	scene._press(scene._enemy_help_rect(0).get_center(),0)
	check(scene.enemy_help==0,"enemy details")
	scene._press(Vector2(270,680),0)
	check(scene.enemy_help==-1,"dismiss enemy details")
	scene._press(scene.HOME_RECT.get_center(),0)
	check(scene.adventure_open and scene.adventure_detail=="M01","return adventure")
	scene._press(scene.ADV_BACK.get_center(),0)
	scene._press(scene._adv_chapter_rect(3).get_center(),0)
	check(scene.adventure_chapter==3 and scene._adv_list().size()==4 and scene._adv_list()[0].id=="M13","chapter four touch tab")
	scene._press(scene._adv_row(0).get_center(),0)
	check(scene.adventure_detail=="M13","chapter four detail")
	scene._press(scene.ADV_START.get_center(),0)
	check(scene.adventure_open and scene.adventure_id=="M01","locked chapter four cannot enter")
	for n in range(1,13): scene.profile.award_adventure("M%02d"%n,win)
	scene._press(scene.ADV_START.get_center(),0)
	check(scene.adventure_id=="M13" and scene.battle.encounters.size()==5,"enter unlocked chapter four")
	scene.queue_free()
	await process_frame
	# Actual battle model on controlled matched boards for seven archetypes.
	var water=["W001","W002","W003","CE01","ME01","MY02"]
	var rainbow=["CE01","CE02","CE03","CE04","CE05","ME01"]
	var gods=["MY01","MY02","MY03","MY04","MY05","CE01"]
	var machine=["MC01","MC02","MC03","MC04","MC05","F002"]
	var beasts=["WB01","WB02","WB03","WB04","WB05","W003"]
	var black=["BG01","BG02","BG03","BG04","BG05","CE01"]
	check(simulate(A.get_stage("M01"),P.STARTERS,1,"rainbow","starter"),"initial team wins M01")
	check(simulate(A.get_stage("M02"),P.STARTERS,1,"rainbow","starter"),"initial team wins M02")
	check(simulate(A.get_stage("M03"),water,8,"element","mono"),"mono wins")
	for id in ["M03","M04","R01","R02","R03"]:
		check(simulate(A.get_stage(id),P.STARTERS,3,"rainbow","starter"),id+" starter win")
	check(simulate(A.get_stage("M08"),rainbow,25,"rainbow","five-color"),"five-color wins")
	check(simulate(A.get_stage("M09"),gods,35,"divine","god"),"god team wins")
	check(simulate(A.get_stage("M12"),black,50,"rainbow","black-gold"),"black gold wins")
	for id in ["M05","M06","M07","M10","M11"]:
		check(simulate(A.get_stage(id),rainbow,int(A.get_stage(id).recommended)+5,"rainbow","five-color"),id+" main win")
	for id in ["M13","M14","M15","M16"]:
		var level=int(A.get_stage(id).recommended)+5
		check(simulate(A.get_stage(id),rainbow,level,"rainbow","five-color"),id+" main rainbow")
		check(simulate(A.get_stage(id),machine,level,"machine","machine"),id+" main machine")
	for id in ["X01","X02","X03","X04","X05"]:
		var level=70 if id in ["X01","X02"] else (80 if id in ["X03","X04"] else 90)
		check(simulate(A.get_stage(id),machine,level,"machine","machine"),id+" machine strategy")
		check(simulate(A.get_stage(id),beasts,level,"beast","beast combo"),id+" beast strategy")
	# Stress random board/marks; full boards and thaw ensure no perpetual freeze.
	for seed in range(30):
		board.reset(seed)
		board.add_marks(Board.Mark.FROZEN,3)
		board.add_marks(Board.Mark.LOCKED,3)
		board.thaw()
		check(board.is_full() and board.marks.count(Board.Mark.FROZEN)==0,"random board thaw "+str(seed))
	print("PASS: %d adventure assertions; failures=%d" % [checks,failures])
	quit(1 if failures else 0)
