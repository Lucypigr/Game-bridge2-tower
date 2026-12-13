extends SceneTree
const Scene=preload("res://main.tscn")
const B=preload("res://scripts/battle.gd")
const P=preload("res://scripts/profile.gd")
const G=preload("res://scripts/growth.gd")
const C=preload("res://scripts/challenge.gd")
var checks=0
var failures=0
func check(value: bool,label: String) -> void:
	checks+=1
	if not value:
		failures+=1
		push_error(label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var s=Scene.instantiate()
	s.save_enabled=false
	root.add_child(s)
	s.sound_enabled=false
	s._press(s.HOME_CHALLENGE.get_center(),0)
	var b=s.battle
	var cards=s.catalog_cards
	var board=s.model
	check(b.skill_cd==b.team.map(func(card): return int(card.skill.cooldown_turns)),"starter CD")
	var initial=b.skill_cd.duplicate()
	check(b.cast_skill(0,board).is_empty(),"opening cast blocked")
	for i in range(3): b.resolve([{"type":5,"size":3}])
	check(b.skill_cd[0]==initial[0]-3,"turn countdown")
	var f=B.ENCOUNTERS[0].duplicate(true)
	f.hp=999999
	f.attack=1
	f.period=99
	f.entry_cd=2
	var cid=""
	for card in cards:
		if G.rules().abilities[card.id].type=="cooldown":
			cid=card.id
			break
	b.setup(cards,[cid],[f,f],{cid:{"ascension":4}},{cid:3})
	var effective=int(b.team[0].skill.cooldown_turns)
	check(b.skill_cd[0]==effective+1,"skill upgrade ascension interference")
	for i in range(effective+1): b.resolve([{"type":5,"size":3}])
	check(b.skill_cd[0]==0,"ready exactly at zero")
	b.hp=1
	board.reset(42)
	check(not b.cast_skill(0,board).is_empty() and b.skill_cd[0]==effective,"no first-cast discount")
	b.outcome="floor_clear"
	var cd=b.skill_cd[0]
	check(b.advance_floor() and b.skill_cd[0]==cd+2,"floor keeps CD plus entry")
	var gods=["MY01","MY02","MY03","MY04","MY05","CE01"]
	b.setup(cards,gods,[f,f],{},{},"divine")
	check(b.skill_cd==b.team.map(func(card): return int(card.skill.cooldown_turns)+1),"divine + interference")
	s._reset_run()
	b=s.battle
	var timing_start=Time.get_ticks_msec()
	b.last={"member_hits":[11,12,13,14,15,16],"hit_targets":[0,0,0,0,0,0]}
	await s._animate_combat()
	var attack_time=Time.get_ticks_msec()-timing_start
	check(attack_time<1596 and s.shown_damage==81,"six attack timing and displayed damage")
	b.outcome="floor_clear"
	timing_start=Time.get_ticks_msec()
	await s._finish_encounter()
	var floor_time=Time.get_ticks_msec()-timing_start
	check(floor_time<650 and b.floor_index==1,"ordinary floor timing")
	print("TIMING six attack ms=",attack_time," old fixed=2280; floor ms=",floor_time," old fixed=1350")
	# Each real encounter including phase artwork fits its reserved geometry.
	for stage in s.Adventure.all():
		b.setup(cards,P.STARTERS,stage.floors)
		for idx in range(stage.floors.size()):
			b._load_floor(idx)
			for equip in [false,true]:
				b.artifact={"id":"AR01"} if equip else {}
				for i in range(b.enemies.size()):
					var art=s._enemy_art_rect(i,b.enemies[i].data)
					check(not art.intersects(s._enemy_help_rect(i)) and art.position.y>=60 and art.end.y<= (318 if equip else 352),"enemy art bounds "+stage.id)
	s._reset_run()
	# Cancelling the animation epoch prevents delayed state changes.
	b.last={"member_hits":[10,10,10,10,10,10]}
	s._animate_combat()
	s._reset_run()
	await create_timer(0.25).timeout
	check(s.shown_damage==0 and s.active_attacker==-1,"stale animation")
	# Native settlement route for every mode and both outcomes.
	for category in ["main","resource","extreme","legacy","awakening"]:
		var sample={}
		for stage in s.Adventure.all():
			if stage.category==category:
				sample=stage
				break
		if sample.is_empty(): continue
		for stage in s.Adventure.all(): s.profile.adventure_clears[stage.id]=true
		s.adventure_id=sample.id
		s.home_open=false
		s._reset_run()
		b._load_floor(b.encounters.size()-1)
		b.outcome="won"
		b.run_turns=12
		b.run_max_combo=6
		var before=s.profile.gold
		await s._finish_encounter()
		check(s.result_data.won and s.result_data.gold==s.profile.gold-before and s.result_data.cleared==b.encounters.size(),"win "+category)
		before=s.profile.gold
		await s._finish_encounter()
		check(s.profile.gold==before,"idempotent "+category)
		s._press(s.RESULT_CONFIRM.get_center(),0)
		check(s.home_open and s.result_data.is_empty() and not s.adventure_open,"home "+category)
		s._press(s.HOME_CHALLENGE.get_center(),0)
		check(s.home_open,"rapid tap blocked")
		s.home_input_unlock=0
		s.adventure_id=sample.id
		s._reset_run()
		b.outcome="lost"
		await s._finish_encounter()
		check(not s.result_data.won and s.result_data.gold==0 and s.profile.gold==before,"loss "+category)
		s._confirm_settlement()
		s.home_input_unlock=0
	# Authentic first-clear acquisition, not a synthetic result rewards list.
	s.profile.setup(cards)
	for i in range(1,4): s.profile.award_adventure("M%02d"%i,{"won":true})
	s.adventure_id="M04"
	s._reset_run()
	b.outcome="won"
	await s._finish_encounter()
	check(s.result_data.artifacts.size()==5 and s.result_data.first and s.result_data.first_gold>0,"first chapter artifact reward")
	check(s.result_data.xp>0 and s.result_data.levels.size()>0,"actual XP and levels")
	s._confirm_settlement()
	s.home_input_unlock=0
	for i in range(1,9): s.profile.award_adventure("M%02d"%i,{"won":true})
	s.stage_region=0
	s.stage_difficulty=0
	s._reset_run()
	b.outcome="won"
	await s._finish_encounter()
	check(s.result_data.won and s.result_data.first and s.result_data.gold>0,"trial win")
	s._confirm_settlement()
	s.home_input_unlock=0
	s._start_long("tower")
	var r=s.profile.challenge_run
	check(not r.is_empty() and b.skill_cd[0]>0,"tower fresh cooldown")
	r.state.skill_cd=[0,1,2,3,4,5]
	s._resume_long()
	check(b.skill_cd==[0,1,2,3,4,5],"old snapshot exact CD")
	b.outcome="lost"
	s._finish_long_floor()
	check(not s.result_data.won and s.profile.challenge_run.is_empty(),"tower loss")
	s._confirm_settlement()
	s.home_input_unlock=0
	s._start_long("tower")
	r=s.profile.challenge_run
	r.floor=50
	r.cleared=49
	b.outcome="won"
	s._finish_long_floor()
	check(s.result_data.won and s.result_data.cleared==50 and s.result_data.gold>0 and s.profile.challenge_run.is_empty(),"tower final victory")
	check("終焉挑戰者" in s.result_data.goals,"tower title reward")
	s._confirm_settlement()
	s.home_input_unlock=0
	s.profile.challenge_records.tower={"highest":30,"turns":50,"combo":7,"milestones":[],"titles":[]}
	s._start_long("infinite")
	b.outcome="lost"
	s._finish_long_floor()
	check(not s.result_data.won and s.result_data.name=="無限迴廊","infinite loss")
	print("POLISH: ",checks," checks; ",failures," failures")
	s.queue_free()
	await process_frame
	quit(1 if failures else 0)
