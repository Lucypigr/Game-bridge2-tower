extends RefCounted
const Board=preload("res://scripts/board.gd")
const MODES=["tower","infinite"]
const TITLES={"tower":{"10":"星塔探險者","30":"元素征服者","50":"終焉挑戰者"},"infinite":{"30":"虛空行者","100":"無盡之冠"}}
const MAX_FLOOR=100000000
const HP_CAP=8000000
const ATK_CAP=18000
const DEF_CAP=5000
static var data: Dictionary={}
static func config() -> Dictionary:
	if data.is_empty(): data=JSON.parse_string(FileAccess.get_file_as_string("res://data/challenge_tower.json"))
	return data
static func title(mode: String) -> String:
	return "星辰試煉塔" if mode=="tower" else "無限迴廊"
static func region(floor: int) -> String:
	return config().regions[clampi((floor-1)/5,0,9)]
static func floor_config(mode: String, floor: int, seed_value: int) -> Dictionary:
	if mode=="tower":
		var f=config().floors[clampi(floor-1,0,49)].duplicate(true)
		return _scale_health(f,1.2+1.5*float(floor-1)/49.0)
	# Per-floor deterministic random stream: independent of fight RNG and prior generations.
	var rng=RandomNumberGenerator.new()
	rng.seed=hash("%d:%d" % [seed_value,floor])
	var tier=mini(9,(floor-1)/5)
	if floor>50: tier=rng.randi_range(6,9)
	var slot=4 if floor%5==0 else (3 if floor%5==4 else rng.randi_range(0,2))
	var f: Dictionary=config().floors[tier*5+slot].duplicate(true)
	f.id="I%d" % floor
	var scale=(1.0+log(1.0+maxi(0,floor-50)/15.0)*0.85)*(1.0 if floor<=50 else 1.0+float(9-tier)*0.13)
	for unit in [f]+f.get("allies",[])+f.get("phases",[]):
		unit.hp=clampi(roundi(float(unit.hp)*scale),1,2000000)
		unit.attack=clampi(roundi(float(unit.attack)*scale),1,ATK_CAP)
		unit.defense=clampi(roundi(float(unit.get("defense",0))*scale),0,DEF_CAP)
		unit.element=rng.randi_range(0,4)
		if unit.has("id") and unit!=f: unit.id=f.id+"A"
	if floor%5==0 and floor%10!=0: f.erase("phases")
	if floor%10==0 and floor>=30 and not f.has("phases"):
		var phase=f.duplicate(true)
		for key in ["id","name","boss","fixed_stats","drop","allies","phases"]: phase.erase(key)
		phase.guards=[{"type":"natural","value":4}]
		phase.hp=mini(HP_CAP,roundi(f.hp*1.1))
		f.phases=[phase]
	f.name="迴廊 · "+str(f.name)
	return _scale_health(f,1.2+1.5*minf(1.0,float(floor-1)/49.0)+minf(1.3,log(1.0+maxi(0,floor-50)/50.0)*0.4))
static func _scale_health(f: Dictionary,factor: float) -> Dictionary:
	for unit in [f]+f.get("allies",[])+f.get("phases",[]):
		unit.hp=clampi(roundi(float(unit.hp)*factor),1,HP_CAP)
	return f
static func capture(b, board) -> Dictionary:
	var state={}
	for key in ["hp","skill_cd","energy","shield_turns","shield_fraction","buffs","match_streaks","leader_charge","charge_burst","encounter_started","resonance_cast_used","run_turns","run_max_combo","casts_this_turn","growth_ward_used","growth_spent","growth_barrier","artifact_energy","artifact_used","artifact_shield"]:
		state[key]=b.get(key)
	state=state.duplicate(true)
	state.cells=board.cells.duplicate()
	state.marks=board.marks.duplicate()
	state.races=board.races.duplicate()
	state.terrain=board.terrain.duplicate()
	state.law_route=board.law_route.duplicate()
	if b.enemy.get("law",false):
		state.law_enemies=b.enemy_states().duplicate(true)
		state.law_target=b.target_index
		state.law_prepared_turn=b.law_prepared_turn
	state.rng=str(board.rng.state)
	return state
static func restore_state(b, board, state: Dictionary) -> void:
	for key in ["hp","shield_turns","leader_charge","run_turns","run_max_combo","casts_this_turn"]: b.set(key,int(state[key]))
	for key in ["charge_burst","encounter_started","resonance_cast_used"]: b.set(key,bool(state[key]))
	b.growth_ward_used=bool(state.get("growth_ward_used",false))
	b.growth_spent.assign(state.get("growth_spent",[]))
	b.growth_barrier=int(state.get("growth_barrier",0))
	b.artifact_energy=clampi(int(state.get("artifact_energy",0)),0,10) if not b.artifact.is_empty() else 0
	b.artifact_used=bool(state.get("artifact_used",false)) if not b.artifact.is_empty() else false
	b.artifact_shield=bool(state.get("artifact_shield",false)) if not b.artifact.is_empty() else false
	b.shield_fraction=float(state.shield_fraction)
	b.skill_cd.assign(state.skill_cd)
	b.energy.assign(state.energy)
	b.buffs.assign(state.buffs)
	b.match_streaks.assign(state.match_streaks)
	board.cells.assign(state.cells)
	board.marks.assign(state.marks)
	board.races.assign(state.get("races",[]))
	board.terrain.assign(state.get("terrain",[]))
	board.ensure_layers()
	board.law_route.assign(state.get("law_route",[]))
	if b.enemy.get("law",false) and state.get("law_enemies",[]) is Array and not state.get("law_enemies",[]).is_empty():
		b.law_prepared_turn=int(state.get("law_prepared_turn",b.run_turns))
		b.enemies.assign(state.law_enemies)
		b._use_target(clampi(int(state.get("law_target",0)),0,b.enemies.size()-1))
	board.rng.state=str(state.rng).to_int()
	board.burn_touches=0
static func rest(b, board, choice: int) -> bool:
	match choice:
		0: b.hp=mini(b.max_hp,b.hp+roundi(b.max_hp*0.6))
		1:
			for i in range(b.skill_cd.size()): b.skill_cd[i]=maxi(0,b.skill_cd[i]-3)
		2:
			# Only board hazards are player-negative in the existing battle model;
			# existing buffs and enemy-targeted debuffs are beneficial to the team.
			for i in range(board.marks.size()):
				if board.marks[i] in [Board.Mark.FROZEN,Board.Mark.BURNING,Board.Mark.LOCKED]: board.marks[i]=Board.Mark.NORMAL
		_: return false
	return true
static func valid_run(run: Dictionary, owned: Array) -> bool:
	if run.is_empty(): return true
	if not run.get("mode") in MODES or not run.get("phase") in ["battle","rest","next"]: return false
	var f=int(run.get("floor",0))
	if f<1 or f>MAX_FLOOR or (run.mode=="tower" and f>50): return false
	if int(run.get("cleared",-1))!=(f-1 if run.phase=="battle" else f): return false
	if not run.get("team") is Array or run.team.size()!=6 or not run.get("leader") in run.team: return false
	var seen=[]
	for id in run.team:
		if not id in owned or id in seen: return false
		seen.append(id)
	if not run.get("growth") is Dictionary or not run.get("skills") is Dictionary or not run.get("state") is Dictionary or not run.get("config") is Dictionary: return false
	var s=run.state
	var equipped=run.get("artifact",{})
	if not equipped is Dictionary: return false
	if not equipped.is_empty():
		if not equipped.get("id","") in range(1,16).map(func(i): return "AR%02d"%i) or not int(equipped.get("cost",0)) in [6,8,10] or not equipped.get("effects") is Array: return false
	var ae=s.get("artifact_energy",0)
	if not (ae is int or ae is float) or int(ae)!=ae or ae<0 or ae>10: return false
	for key in ["artifact_used","artifact_shield"]:
		if not s.get(key,false) is bool: return false
	for key in ["skill_cd","energy","match_streaks"]:
		if not s.get(key) is Array or s[key].size()!=6: return false
	for key in ["cells","marks"]:
		if not s.get(key) is Array or s[key].size()!=30: return false
	for key in ["races","terrain"]:
		if s.has(key):
			if not s[key] is Array or s[key].size()!=30: return false
			for v in s[key]:
				if not (v is int or v is float) or int(v)!=v or int(v)<0 or int(v)>(7 if key=="races" else 2): return false
	if s.has("law_route"):
		if not s.law_route is Array or s.law_route.size()>30: return false
		for v in s.law_route:
			if not (v is int or v is float) or int(v)!=v or int(v)<0 or int(v)>29: return false
	for v in s.cells:
		if int(v)<0 or int(v)>5: return false
	for v in s.marks:
		if int(v)<0 or int(v)>4: return false
	for key in ["hp","shield_turns","shield_fraction","leader_charge","run_turns","run_max_combo","casts_this_turn","charge_burst","encounter_started","resonance_cast_used","buffs","rng"]:
		if not s.has(key): return false
	if not s.buffs is Array or not s.rng is String or not run.get("rests") is Array or not run.get("seed") is String: return false
	for key in ["gold","xp"]:
		if not run.get(key) is int and not run.get(key) is float: return false
	if not run.get("record") is bool or not run.get("resonance") is String: return false
	for id in run.team:
		if not run.growth.get(id) is Dictionary or not run.skills.has(id): return false
		var g: Dictionary=run.growth[id]
		if not g.has("level") or not g.has("evolved") or int(g.level)<1 or int(g.level)>99: return false
	for point in run.rests:
		if int(point)<10 or int(point)%10!=0 or int(point)>int(run.cleared): return false
	if run.phase=="rest" and (f%10!=0 or f in run.rests): return false
	var enemy: Dictionary=run.config
	for unit in [enemy]+enemy.get("allies",[])+enemy.get("phases",[]):
		if not unit is Dictionary: return false
		for key in ["hp","attack","period","element","art","guards","skill"]:
			if not unit.has(key): return false
		if int(unit.hp)<1 or int(unit.hp)>HP_CAP or int(unit.attack)<1 or int(unit.attack)>ATK_CAP or int(unit.period)<1 or int(unit.element)<0 or int(unit.element)>4: return false
	return true

static func validated_records(raw) -> Dictionary:
	var result={}
	if not raw is Dictionary: return result
	for mode in MODES:
		var r=raw.get(mode,{})
		if not r is Dictionary or not r.has("highest") or not r.has("turns") or not r.has("combo") or not r.get("milestones") is Array or not r.get("titles") is Array: continue
		if int(r.highest)<0 or int(r.highest)>(50 if mode=="tower" else MAX_FLOOR): continue
		var step=5 if mode=="tower" else 10
		var limit=50 if mode=="tower" else 100
		var milestones=[]
		var titles=[]
		for f in r.milestones:
			if int(f)>0 and int(f)<=mini(limit,int(r.highest)) and int(f)%step==0 and not int(f) in milestones:
				milestones.append(int(f))
				var name_text=TITLES[mode].get(str(int(f)),"")
				if not name_text.is_empty(): titles.append(name_text)
		var valid={"highest":int(r.highest),"turns":maxi(0,int(r.turns)),"combo":maxi(0,int(r.combo)),"milestones":milestones,"titles":titles}
		for k in ["team","leader","resonance"]:
			if r.has(k): valid[k]=r[k]
		result[mode]=valid
	return result
