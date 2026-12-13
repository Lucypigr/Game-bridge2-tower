extends SceneTree
const Battle=preload("res://scripts/battle.gd")
const Board=preload("res://scripts/board.gd")
const Profile=preload("res://scripts/profile.gd")
const R=preload("res://scripts/resonance.gd")
const MainScene=preload("res://main.tscn")
const DUMMY={"id":"dummy","name":"Dummy","hp":99999999,"attack":1000,"period":99,"element":0,"skill":"","boss":false}
var cards:Array
var checks=0
var failed=false

func _initialize() -> void:
	call_deferred("_run")

func check(value: bool, label: String) -> void:
	if not value:
		push_error("FAIL: "+label)
		failed=true
		assert(value,label)
	checks+=1

func fight(ids: Array,rid: String="",enemy: Dictionary=DUMMY) -> Battle:
	var result=Battle.new()
	result.leader_enabled=false
	result.setup(cards,ids,[enemy,enemy],{}, {},rid)
	return result

func g(typ: int) -> Dictionary:
	return {"type":typ,"size":3}

func _run() -> void:
	cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	check(cards.size()==120,"120 cards")
	var teams={
		"element":["W001","W002","W003","CE01","ME01","MC01"],
		"rainbow":Profile.STARTERS,
		"divine":["MY01","MY02","MY03","MY04","MY05","CE01"],
		"demon":["DM01","DM02","DM03","DM04","DM05","BG05"],
		"dragon":["DR01","DR02","DR03","DR04","DR05","BG01"],
		"machine":["MC01","MC02","MC03","MC04","MC05","AS04"],
		"beast":["WB01","WB02","WB03","WB04","WB05","W003"],
		"tide":["CE01","ME01","W001","F001","G001","L001"],
		"forest":["CE03","ME03","W001","F001","G001","L001"],
		"circuit":["MC01","MC04","W001","F001","G001","L001"],
		"hunt":["WB01","WB04","W001","F001","G001","L001"]}
	for rid in teams:
		var b=fight(teams[rid],rid)
		check(b.resonance_id==rid,"eligible "+rid)
		var bad=teams[rid].duplicate()
		bad[0]=bad[1]
		check(fight(bad,rid).resonance_id=="","duplicate "+rid)
		check(fight(teams[rid].slice(0,5),rid).resonance_id=="","five members "+rid)
	var powers: Array[float]=[1.0,2.0,0.0,0.0,0.0,3.0]
	var e=Battle.echo_powers(powers,[{"type":"leader_orb_echo","source_orb":"heal","element":"water","fraction":0.4},{"type":"leader_orb_echo","source_orb":"heal","element":"water","fraction":0.5},{"type":"leader_orb_echo","source_orb":"water","target_orb":"heal","fraction":0.5},{"type":"leader_orb_echo","source_orb":"water","element":"wood","fraction":0.5}])
	check(e==[2.5,2.0,0.5,0.0,0.0,3.5] and powers[0]==1.0,"max ratio, recovery and no chain")
	var guard=DUMMY.duplicate()
	guard.element_guard=0
	var b=fight(teams.element,"element",guard)
	var result=b.resolve([g(5)])
	check(result.natural_combo==1 and result.natural_matched[0]==0 and b.energy[5]==0,"echo no match energy or combo")
	check(result.member_hits[0]==roundi(roundi(b.team[0].attack*0.5)*0.25),"echo cannot defeat elemental guard")
	b=fight(teams.element,"element")
	result=b.resolve([g(5)])
	check(result.member_hits[0]==roundi(b.team[0].attack*0.5),"heart attack")
	var base=fight(teams.rainbow)
	b=fight(teams.rainbow,"rainbow")
	var groups=[g(0),g(1),g(2),g(3)]
	var plain=base.resolve(groups)
	result=b.resolve(groups)
	check(result.member_hits[0]==roundi(b.team[0].attack*1.6*1.25),"rainbow attack exact")
	check(result.damage>plain.damage,"rainbow increase")
	b.reset()
	base.reset()
	check(b.resolve([g(0),g(1),g(2)]).damage==base.resolve([g(0),g(1),g(2)]).damage,"rainbow threshold")
	b=fight(teams.divine,"divine")
	b.skill_cd.assign([4,1,0,2,3,0])
	b.outcome="floor_clear"
	check(b.advance_floor() and b.skill_cd==[3,0,0,1,2,0],"divine cooldown exact")
	b=fight(teams.dragon,"dragon")
	base=fight(teams.dragon)
	check(b.max_hp==roundi(base.max_hp*1.2) and b.hp==b.max_hp,"dragon HP")
	b=fight(teams.demon,"demon")
	base=fight(teams.demon)
	b.hp=ceili(b.max_hp*0.5)
	base.hp=b.hp
	check(b.resolve([g(4)]).damage==base.resolve([g(4)]).damage,"demon strict threshold")
	b.hp=floori(b.max_hp*0.5)-1
	base.hp=b.hp
	check(b.resolve([g(4)]).damage>base.resolve([g(4)]).damage,"demon low HP")
	b=fight(teams.tide,"tide")
	base=fight(teams.tide)
	check(b.resolve([g(0)]).damage==base.resolve([g(0)]).damage,"tide one group no bonus")
	b.reset()
	base.reset()
	result=b.resolve([g(0),g(0)])
	plain=base.resolve([g(0),g(0)])
	check(result.member_hits[0]==roundi(b.team[0].attack*2.0*1.2*1.3) and result.damage>plain.damage,"tide two groups")
	b=fight(teams.forest,"forest")
	base=fight(teams.forest)
	b.cooldown=1
	base.cooldown=1
	result=b.resolve([g(2),g(5)])
	plain=base.resolve([g(2),g(5)])
	check(result.resonance_guard==roundi(b.max_hp*0.1) and result.resonance_absorbed==mini(result.resonance_guard,plain.received) and result.received==plain.received-result.resonance_absorbed,"forest shield")
	b.cooldown=1
	check(b.resolve([g(2)]).resonance_guard==0,"forest shield expires")
	var board=Board.new()
	board.reset(42)
	b=fight(teams.machine,"machine")
	b.energy[1]=3
	b.skill_cd[0]=1
	check(b.cast_skill(0,board).is_empty() and not b.resonance_cast_used,"failed cast no consume")
	b.skill_cd[0]=0
	check(not b.cast_skill(0,board).is_empty() and b.energy[0]==2 and b.energy[1]==3 and b.energy[2]==1,"machine first cast cap")
	var energy_before=b.energy.duplicate()
	b.skill_cd[3]=0 # Ready-skill fixture.
	check(not b.cast_skill(3,board).is_empty() and b.energy[2]==energy_before[2] and b.energy[3]==energy_before[3]+1,"machine no second award")
	b.reset()
	check(not b.resonance_cast_used and b.energy[0]==0,"machine reset")
	b=fight(teams.circuit,"circuit")
	base=fight(teams.circuit)
	b.skill_cd[1]=6
	base.skill_cd[1]=6
	board.reset(42)
	var other_board=Board.new()
	other_board.reset(42)
	b.skill_cd[0]=0
	base.skill_cd[0]=0 # Ready-skill fixture.
	check(not b.cast_skill(0,board).is_empty() and not base.cast_skill(0,other_board).is_empty() and b.skill_cd[1]==base.skill_cd[1]-2,"circuit first cast extra recharge")
	b.skill_cd[0]=6
	b.skill_cd[1]=0
	check(not b.cast_skill(1,board).is_empty() and b.skill_cd[0]==4,"circuit second cast ordinary only")
	b=fight(teams.beast,"beast")
	base=fight(teams.beast)
	result=b.resolve([g(0),g(0)])
	plain=base.resolve([g(0),g(0)])
	check(result.member_hits[0]-plain.member_hits[0]==roundi(roundi(b.team[0].attack*2*1.2)*0.35),"beast independent followup")
	b=fight(teams.hunt,"hunt")
	base=fight(teams.hunt)
	groups=[g(0),g(1),g(2),g(3),g(4)]
	result=b.resolve(groups)
	plain=base.resolve(groups)
	check(result.member_hits[0]-plain.member_hits[0]==roundi(plain.member_hits[0]*0.4) and result.member_hits[1]-plain.member_hits[1]==roundi(plain.member_hits[1]*0.4),"hunt two exact followups")
	b.reset()
	check(b.resolve([g(1),g(2),g(4),g(4),g(5)]).resonance_followup==0,"hunt needs own effective damage")
	var profile=Profile.new()
	profile.setup(cards)
	var legacy=profile.snapshot()
	legacy.version=2
	legacy.erase("presets")
	legacy.erase("preset_index")
	legacy.gold=777
	check(profile.restore(legacy) and profile.presets.size()==5 and profile.gold==777,"legacy migration")
	for card in cards:
		if not card.id in profile.owned:
			profile.owned.append(card.id)
			profile.growth[card.id]=Profile.default_growth()
	profile.team_ids.assign(teams.tide)
	profile.leader_id="CE01"
	check(profile.choose_resonance("tide") and profile.rename_preset("潮汐隊"),"select and name")
	check(profile.switch_preset(1) and profile.resonance_id=="" and profile.switch_preset(0) and profile.resonance_id=="tide","preset independent")
	var reload=Profile.new()
	reload.setup(cards)
	check(reload.restore(JSON.parse_string(JSON.stringify(profile.snapshot()))) and reload.snapshot()==profile.snapshot(),"five presets JSON roundtrip")
	check(profile.equip(0,"D001") and profile.resonance_id=="" and not profile.resonance_notice.is_empty(),"invalid resonance auto off")
	var scene=MainScene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	scene.profile=reload
	scene._load_team()
	scene._press(scene.HOME_BAG.get_center(),0)
	scene._press(scene.TEAM_BUTTON.get_center(),0)
	check(scene.team_open and scene.team_summary.resonance_id=="tide","team page entry")
	scene._press(scene._team_rule(7).get_center(),0)
	check(scene.resonance_detail=="tide","resonance detail")
	scene._press(scene.TEAM_DETAIL_CLOSE.get_center(),0)
	scene._press(scene._team_tab(1).get_center(),0)
	check(scene.profile.preset_index==1,"touch switch")
	scene._press(scene.TEAM_RENAME.get_center(),0)
	scene.name_editor.text="第二隊"
	scene._press(scene.TEAM_NAME_SAVE.get_center(),0)
	check(scene.profile.presets[1].name=="第二隊","touch rename")
	scene.battle.encounter_started=true
	var saved=scene.profile.snapshot()
	scene._press(scene._team_tab(0).get_center(),0)
	scene._press(scene.TEAM_NONE.get_center(),0)
	scene._press(scene._team_card(1).position+Vector2(30,75),0)
	check(scene.profile.snapshot()==saved,"battle editing locked")
	print("PASS: %d resonance, echo, save and touch assertions" % checks)
	scene.queue_free()
	await process_frame
	quit(1 if failed else 0)
