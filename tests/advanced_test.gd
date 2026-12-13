extends SceneTree
const Board=preload("res://scripts/board.gd")
const Battle=preload("res://scripts/battle.gd")
const Profile=preload("res://scripts/profile.gd")
const Stages=preload("res://scripts/stages.gd")
const MainScene=preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var board=Board.new()
	board.reset(42)
	board.set_mark(1,Board.Mark.LOCKED)
	board.set_mark(2,Board.Mark.FROZEN)
	assert(not board.swap(1,2) and not board.can_convert(1))
	assert(board.swap(0,1) and board.mark_at(0)==Board.Mark.LOCKED)
	board.set_mark(1,Board.Mark.BURNING)
	assert(board.swap(0,1) and board.burn_touches==1)
	board.thaw()
	assert(board.mark_at(2)==Board.Mark.NORMAL)
	board.set_mark(18,Board.Mark.ENHANCED)
	board.clear_groups([[24]])
	board.refill()
	assert(board.mark_at(24)==Board.Mark.ENHANCED and board.mark_at(0)==Board.Mark.NORMAL)
	print("PASS: orb marks travel with swaps and gravity, freeze and burn rules")
	var cards=JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json")).cards
	var fight=Battle.new()
	fight.leader_enabled=false
	fight.setup(cards,Profile.STARTERS,Stages.encounters(0,0))
	assert(fight.enemies.size()==2 and fight.select_target(1))
	var before=fight.enemy_states()
	var result=fight.resolve([{"type":0,"size":3,"enhanced":3}])
	var after=fight.enemy_states()
	assert(result.damage>0 and result.hit_targets[0]==1 and after[1].hp<before[1].hp and after[0].hp==before[0].hp)
	fight.reset()
	fight.select_target(1)
	fight.enemy_hp=1
	result=fight.resolve([{"type":0,"size":3},{"type":1,"size":3}])
	assert(fight.outcome=="active" and fight.target_index==0 and fight.enemy_states()[1].hp==0 and fight.enemy_states()[0].hp<fight.enemy_states()[0].data.hp)
	assert(not fight.select_target(1))
	fight.reset()
	fight.cooldown=1
	fight.select_target(1)
	fight.cooldown=1
	var hp_start=fight.hp
	result=fight.resolve([],25)
	assert(result.counter_targets.size()==2 and fight.hp==hp_start-result.received and result.received>25)
	fight.reset()
	fight.select_target(1)
	fight.enemy_hp=1
	fight.resolve([{"type":0,"size":3}])
	assert(fight.outcome=="active")
	fight.enemy_hp=1
	fight.resolve([{"type":0,"size":3}])
	assert(fight.outcome=="floor_clear" and fight.advance_floor())
	print("PASS: select target, independent countdowns, auto retarget and all-enemy floor clear")
	fight.setup(cards,Profile.STARTERS,[Stages.encounters(1,2)[2]])
	var start_attack=int(fight.enemy.attack)
	fight.enemy_hp=int(fight.enemy.hp)/2+1
	fight.cooldown=2
	result=fight.resolve([{"type":0,"size":3}])
	assert(fight.enemy.phase_two and fight.enemy.art==fight.enemy.phase_art and fight.enemy.attack>start_attack and fight.enemy.element_guard==1)
	fight.cooldown=99
	var shielded=fight.resolve([{"type":0,"size":3}]).damage
	fight.enemy.erase("element_guard")
	var unshielded=fight.resolve([{"type":0,"size":3}]).damage
	assert(shielded<unshielded)
	fight.reset()
	assert(not fight.enemy.get("phase_two",false))
	fight.setup(cards,Profile.STARTERS)
	board.reset(42)
	board.cells.fill(1)
	for i in range(30):
		board.set_mark(i,Board.Mark.LOCKED)
	assert(fight.skill_reason(0,board)!="")
	board.set_mark(0,Board.Mark.NORMAL)
	fight.skill_cd[0]=0 # Ready-skill fixture.
	assert(not fight.cast_skill(0,board).is_empty() and board.cells[1]==1)
	print("PASS: boss phase, elemental guard and locked conversion")
	fight.leader_enabled=true
	var immortal=[{"id":"test","name":"test","hp":999999,"attack":200,"period":1,"element":1,"skill":""}]
	fight.setup(cards,["BG01"],immortal)
	fight.hp=fight.max_hp/2
	result=fight.resolve([{"type":5,"size":3}])
	assert(result.damage>0 and result.heal>0 and result.effective_combo==1)
	fight.leader_enabled=false
	fight.reset()
	assert(fight.resolve([{"type":5,"size":3}]).damage==0)
	fight.leader_enabled=true
	fight.setup(cards,["BG02"],immortal)
	fight.cooldown=99
	assert(not fight.resolve([{"type":1,"size":3},{"type":1,"size":3}]).charge_burst and fight.leader_charge==1)
	fight.resolve([])
	assert(fight.leader_charge==1)
	fight.resolve([{"type":1,"size":3}])
	assert(fight.leader_streak_progress().current==2)
	result=fight.resolve([{"type":1,"size":3}])
	assert(result.charge_burst and fight.leader_charge==0 and absf(result.leader_multipliers[0]-3.23)<0.01)
	assert(not fight.resolve([{"type":1,"size":3}]).charge_burst)
	fight.reset()
	assert(fight.leader_charge==0)
	fight.setup(cards,["BG03"],immortal)
	result=fight.resolve([{"type":5,"size":3}])
	assert(result.heal==0 and result.overheal_absorbed>0 and result.received<200)
	result=fight.resolve([])
	assert(result.overheal_absorbed==0 and result.received==200)
	fight.setup(cards,["BG04"],immortal)
	board.reset(42)
	board.cells.fill(4)
	board.set_mark(0,Board.Mark.LOCKED)
	board.set_mark(1,Board.Mark.FROZEN)
	fight.skill_cd[0]=0 # Ready-skill fixture.
	assert(not fight.cast_skill(0,board).is_empty() and board.cells[0]==4 and board.cells[1]==4 and board.cells[2]==0 and board.cells[3]==1 and board.cells[15]==5)
	result=fight.resolve([{"type":0,"size":3},{"type":1,"size":3},{"type":2,"size":3},{"type":3,"size":3}])
	assert(result.effective_combo==8)
	fight.setup(cards,["BG05"],immortal)
	board.reset(42)
	fight.skill_cd[0]=0 # Ready-skill fixture.
	result=fight.cast_skill(0,board)
	assert(result.sacrifice>0 and fight.hp>0 and float(fight.hp)/fight.max_hp<=0.4 and fight.skill_cd[0]==9)
	fight.reset()
	fight.hp=1
	fight.skill_cd[0]=0 # Ready-skill fixture.
	assert(not fight.cast_skill(0,board).is_empty() and fight.hp==1)
	print("PASS: black gold heart echo, accumulated burst, overheal guard, fixed board and blood pact")
	var profile=Profile.new()
	profile.setup(cards)
	profile.gold=160
	assert(profile.upgrade_skill("W001") and profile.skill_level("W001")==2 and profile.gold==80)
	assert(not profile.upgrade_skill("BG01"))
	var cd=Profile.skill_cooldown(int(profile.catalog.W001.active_skill.cooldown_turns),2)
	fight.setup(cards,profile.team_ids,Battle.ENCOUNTERS,profile.growth,profile.skill_levels)
	assert(fight.team[0].skill.cooldown_turns==cd)
	var saved=profile.snapshot()
	var restored=Profile.new()
	restored.setup(cards)
	assert(restored.restore(saved) and restored.skill_level("W001")==2)
	saved.erase("skill_levels")
	assert(restored.restore(saved) and restored.skill_level("W001")==1)
	saved.skill_levels={"W001":99}
	assert(not restored.restore(saved))
	print("PASS: skill upgrades, cooldown and legacy save migration")
	var scene=MainScene.instantiate()
	scene.save_enabled=false
	root.add_child(scene)
	scene._press(scene.HOME_TRIALS.get_center(),0)
	scene._press(scene._trial_region_rect(1).get_center(),0)
	scene._press(scene.TRIAL_START.get_center(),0)
	assert(scene.battle.enemies.size()==2 and scene.model.marks.count(Board.Mark.BURNING)==3)
	scene._press(scene._enemy_area(1).get_center(),0)
	assert(scene.battle.target_index==1)
	scene._press(scene.INVENTORY_RECT.get_center(),0)
	scene._press(scene.INVENTORY_GROWTH.get_center(),0)
	scene.profile.gold=80
	scene._press(scene.GROWTH_SKILL.get_center(),0)
	assert(scene.profile.skill_level("W001")==2 and scene.profile.gold==0)
	scene._press(scene.GROWTH_CLOSE.get_center(),0)
	scene._press(scene.INVENTORY_CLOSE.get_center(),0)
	print("PASS: actual trial targeting and skill upgrade UI")
	scene.queue_free()
	await process_frame
	quit(0)
