extends "res://tests/law_test.gd"
const Theme20=preload("res://scripts/fantasy_theme.gd")
const Stages20=preload("res://scripts/stages.gd")

func _run():
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var baseline=JSON.parse_string(FileAccess.get_file_as_string("res://tests/balance20_baseline.json"))
	check(FileAccess.get_sha256("res://data/cards.json")==baseline.cards_sha,"original 120 card file byte-identical")
	var stats={}
	for stage in A.all():
		var units=[]
		for f in stage.floors:
			units.append_array([f]+f.get("allies",[])+f.get("phases",[]))
		var old=baseline[stage.id]
		check(old.size()==units.size(),"floor and phase count "+stage.id)
		var total_old=0
		var total_new=0
		for i in range(units.size()):
			var u=units[i]
			var a=old[i]
			check(int(u.hp)>=int(a[0]) and int(u.attack)==int(a[1]) and int(u.period)==int(a[2]) and int(u.get("defense",0))==int(a[3]),"HP only "+stage.id+" unit "+str(i))
			total_old+=int(a[0])
			total_new+=int(u.hp)
		stats[stage.id]=[total_old,total_new]
		print("HP ",stage.id," ",total_old," -> ",total_new)
	for i in range(5):
		var b=fight(P.STARTERS,[dummy([{"type":"damage_element","value":i}])])
		var d=B.summarize_turn([g((i+1)%5)])
		check(b._adventure_shield("normal",d,i)==1.0 and b._adventure_shield("normal",d,(i+1)%5)==0.2,"damage type independent of matched rune "+str(i))
		check(b._adventure_shield("active",{},i)==1.0,"direct typed packet")
	for n in range(1,11):
		check(is_equal_approx(B.combo_multiplier(n),1.0+0.2*(n-1)),"preserve formula "+str(n))
	var a=fight(["BG04","BG01","BG02","BG03","BG05","CE01"],[dummy()],70)
	a.buffs.append({"type":"extra_combo","amount":2,"turns":1})
	var groups=[g(0),g(1),g(2),g(3,1)]
	var preview=a.combo_breakdown(groups)
	var r=a.resolve(groups)
	check(preview.first==3 and preview.natural==4 and preview.extra==4 and preview.effective==r.effective_combo and preview.bonus_percent==140,"preview uses actual effective multiplier")
	var guards=[{"type":"elements","value":2,"elements":[0,1]},{"type":"enhanced_element","value":1,"element":0}]
	var b=fight(P.STARTERS,[dummy(guards)])
	check(b._adventure_shield("normal",B.summarize_turn([g(0,0,1),g(1,1)]))==1.0,"specified two elements and enhanced")
	check(b._adventure_shield("normal",B.summarize_turn([g(0),g(1,0,2)]))==0.2,"other enhanced color cannot substitute")
	b=fight(P.STARTERS,[dummy([{"type":"total_combo","value":5}])])
	var summary=B.summarize_turn([g(0),g(1,1)])
	summary.extra_combo=3
	check(b._adventure_shield("normal",summary)==1.0,"effective combo guard")
	b=fight(P.STARTERS,[dummy([{"type":"first","value":5}])])
	check(b._adventure_shield("normal",summary)==0.2,"virtual combo cannot satisfy first")
	var board=Board.new()
	board.reset(10)
	for threshold in [7,8]:
		var config=dummy([{"type":"first_turn","value":0,"condition":{"type":"first","value":threshold},"reduction":0.2}])
		b=fight(P.STARTERS,[config])
		b.entry_marks(board)
		check(board.matches().is_empty() and board.law_route.size()>1,"initial first-turn puzzle")
		var turn=Law.simulate(board,board.law_route)
		check(turn.data.first_combo>=threshold,"legal first-turn route")
		var old_route=board.law_route.duplicate()
		b.resolve([])
		check(b.enemy.valid_turns==0 and Law.guards(b.enemy).size()==1,"no match does not spend first trial")
		b.resolve([g(0)])
		check(b.enemy.valid_turns==1 and Law.guards(b.enemy).is_empty(),"failed first turn expires")
		b=fight(P.STARTERS,[config])
		b.entry_marks(board)
		var records=actual(board,board.law_route)
		var good=B.summarize_turn(records)
		check(good.first_combo>=threshold and b._adventure_shield("normal",good)==1.0,"actual first turn success")
		b.resolve(records)
		check(Law.guards(b.enemy).is_empty(),"successful trial expires")
	# Real extreme-stage configuration includes freezing. Verify many RNG states,
	# not just a dummy without its entry marks.
	for stage_id in ["X03","X04"]:
		var stage=A.get_stage(stage_id)
		for seed in range(80):
			b=fight(P.STARTERS,stage.floors)
			board.reset(seed)
			b.entry_marks(board)
			check(not Law.candidate(board,Law.guards(b.enemy),board.law_route).is_empty(),"real first-turn floor route "+stage_id+" seed "+str(seed))
			if stage_id=="X04":
				check(board.marks.count(Board.Mark.FROZEN)==3,"three frozen marks preserved")
	var phases={"type":"alternate","value":0,"options":[{"type":"first_exact","value":3},{"type":"colors","value":3}]}
	b=fight(P.STARTERS,[dummy([phases])])
	check(Law.guards(b.enemy)[0].type=="first_exact","initial alternate")
	b.resolve([g(0),g(1),g(2)])
	check(Law.guards(b.enemy)[0].type=="colors","alternate next turn")
	b=fight(P.STARTERS,[dummy([{"type":"direct_resist","value":0,"reduction":0.1}])])
	check(b._adventure_shield("active",{})==0.1 and b._adventure_shield("normal",B.summarize_turn([g(0)]))==1.0,"direct only resistance")
	for difficulty in range(4):
		for region in range(5):
			var old=Stages20.encounters(region,difficulty,false)
			var new=Stages20.encounters(region,difficulty)
			for i in range(old.size()):
				check(new[i].hp>old[i].hp and new[i].attack==old[i].attack and new[i].period==old[i].period,"elemental HP only")
	for i in range(1,51):
		var old=C.config().floors[i-1]
		var new=C.floor_config("tower",i,42)
		check(new.hp>old.hp and new.attack==old.attack and new.period==old.period and new.defense==old.defense,"tower HP only")
	for n in ["panel_iron_dark","panel_stone_ornate","btn_primary_normal","rarity_rare","boss_bar_frame","cooldown_overlay_radial","magic-shield","iconCheck_bronze"]:
		check(Theme20.tex(n)!=null and Theme20.tex(n).get_width()>0,"external art loaded "+n)
	check(FileAccess.file_exists("res://assets/licenses/fantasy120/Amompharetus_README.txt") and FileAccess.file_exists("res://assets/licenses/fantasy120/GameIcons_license.txt") and FileAccess.file_exists("res://assets/licenses/fantasy120/Kenney_license.txt"),"licenses exist")
	print("BALANCE20 ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
