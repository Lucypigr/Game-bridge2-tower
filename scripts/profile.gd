extends RefCounted

const Artifact=preload("res://scripts/artifact.gd")
var artifact_owned: Array[String]=[]
const Growth=preload("res://scripts/growth.gd")
const Challenge=preload("res://scripts/challenge.gd")
var challenge_run: Dictionary={}
var challenge_records: Dictionary={}
const Resonance=preload("res://scripts/resonance.gd")
const Adventure=preload("res://scripts/adventure.gd")
const Stages=preload("res://scripts/stages.gd")
const STARTERS=["W001","F001","G001","L001","D001","W002"]
const SAVE_PATH="user://astral_relics_profile.json"
# The repository Pages releases share an origin even when their paths change.
const WEB_KEY="astral-relics-game-bridge2-profile-v1"
var catalog: Dictionary={}
var owned: Array[String]=[]
var team_ids: Array[String]=[]
var leader_id="W001"
var resonance_id=""
var presets: Array[Dictionary]=[]
var preset_index=0
var resonance_notice=""
var gold=0
var clears=0
var free_summon_used=false
var stage_clears: Dictionary={}
var adventure_clears: Dictionary={}
var adventure_goals: Dictionary={}
var legacy_pity: Dictionary={}
var adventure_serial=0
var adventure_settled=0
var adventure_pending=""
var skill_levels: Dictionary={}
const SKILL_MAX=5
const SKILL_COST=80
const SUMMON_COST=100
const BLACK_SUMMON_COST=500
const SUMMON_POOLS=["全部","中國","日本","魔族","龍族","黑金","希臘","埃及","北歐","旅者","凱爾特","美索不達米亞","星界機械","荒野獸靈","印度","人族遠征軍","原初龍裔","深淵契約","幻境妖靈"]
var summon_rng=RandomNumberGenerator.new()
var growth: Dictionary={}
const TRAIN_COST=25
const TRAIN_XP=120
const CLEAR_XP=120
const EVOLVE_COST=500
const EVOLVE_BONUS=1.20

func setup(cards: Array) -> void:
	challenge_run.clear()
	challenge_records.clear()
	artifact_owned.clear()
	catalog.clear()
	for card in cards:
		catalog[str(card.id)]=card
	owned.assign(STARTERS)
	team_ids.assign(STARTERS)
	leader_id=team_ids[0]
	resonance_id=""
	preset_index=0
	presets=_default_presets(team_ids,leader_id)
	resonance_notice=""
	gold=0
	clears=0
	free_summon_used=false
	stage_clears.clear()
	adventure_clears.clear()
	adventure_goals.clear()
	legacy_pity.clear()
	adventure_serial=0
	adventure_settled=0
	adventure_pending=""
	skill_levels.clear()
	summon_rng.randomize()
	growth.clear()
	for id in owned:
		growth[id]=default_growth()

static func default_growth() -> Dictionary:
	return {"level":1,"xp":0,"evolved":false,"ascension":0,"valid_clears":0,"awakened_trial":false,"potential":false,"branch":-1}

static func xp_needed(level: int) -> int:
	return 40+level*10

static func card_stats(card: Dictionary, state: Dictionary={}) -> Dictionary:
	var cap=int(card.max_level)
	var level=clampi(int(state.get("level",1)),1,cap)
	var ratio=float(level-1)/maxi(1,cap-1)
	var bonus=EVOLVE_BONUS if state.get("evolved",false) else 1.0
	var stats={}
	for key in ["hp","attack","recovery"]:
		var base=int(card.stats.level_1[key])
		var maximum=int(card.stats.max_level[key])
		var asc_bonus=1.05 if int(state.get("ascension",0)) >= ["hp","attack","recovery"].find(key)+1 else 1.0
		stats[key]=floori((base+(maximum-base)*ratio)*bonus*asc_bonus+0.00001)
	return stats

func stats_for(id: String) -> Dictionary:
	return card_stats(catalog[id],growth.get(id,{}))

func state_for(id: String) -> Dictionary:
	return growth.get(id,default_growth())

func level_cap(id: String) -> int:
	return int(catalog[id].max_level)

func rarity_for(id: String) -> int:
	return int(catalog[id].rarity)+(1 if state_for(id).evolved else 0)

func add_xp(id: String, amount: int) -> int:
	if not id in owned or amount<=0:
		return 0
	var state: Dictionary=growth[id]
	var old_level=int(state.level)
	var cap=level_cap(id)
	if state.level>=cap:
		return 0
	state.xp+=amount
	while state.level<cap and state.xp>=xp_needed(state.level):
		state.xp-=xp_needed(state.level)
		state.level+=1
	if state.level>=cap:
		state.xp=0
	return int(state.level)-old_level

func training_reason(id: String) -> String:
	if not id in owned:
		return "尚未取得"
	if state_for(id).level>=level_cap(id):
		return "已達等級上限"
	if gold<TRAIN_COST:
		return "金幣不足"
	return ""

func train(id: String) -> bool:
	if not training_reason(id).is_empty():
		return false
	gold-=TRAIN_COST
	add_xp(id,TRAIN_XP)
	return true

func evolution_reason(id: String) -> String:
	if not id in owned:
		return "尚未取得"
	var state=state_for(id)
	if state.evolved:
		return "已完成進化"
	if state.level<level_cap(id):
		return "需達到最高等級"
	if gold<EVOLVE_COST:
		return "金幣不足"
	return ""

func evolve(id: String) -> bool:
	if not evolution_reason(id).is_empty():
		return false
	gold-=EVOLVE_COST
	growth[id].evolved=true
	return true

static func skill_cooldown(base: int,level: int) -> int:
	return maxi(1,base-mini(maxi(0,base-1),level-1))

func skill_level(id: String) -> int:
	return int(skill_levels.get(id,1))

func skill_upgrade_reason(id: String) -> String:
	if not id in owned:
		return "尚未取得"
	var base=int(catalog[id].active_skill.cooldown_turns)
	if skill_level(id)>=mini(SKILL_MAX,base):
		return "技能已滿級"
	if gold<SKILL_COST:
		return "金幣不足"
	return ""

func upgrade_skill(id: String) -> bool:
	if not skill_upgrade_reason(id).is_empty():
		return false
	gold-=SKILL_COST
	skill_levels[id]=skill_level(id)+1
	return true

func team_members(ids: Array=[]) -> Array:
	if ids.is_empty():
		ids=team_ids
	var result=[]
	for id in ids:
		if catalog.has(id):
			result.append(catalog[id])
	return result

func _default_presets(ids: Array, leader: String) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for i in range(5):
		var members: Array[String]=[]
		members.assign(ids if i==0 else STARTERS)
		result.append({"name":"隊伍 %d" % (i+1),"team":members,"leader":leader if i==0 else STARTERS[0],"resonance":"","artifact":""})
	return result

func _sync_preset() -> void:
	if presets.size()==5:
		presets[preset_index].team=team_ids.duplicate()
		presets[preset_index].leader=leader_id
		presets[preset_index].resonance=resonance_id

func recheck_resonance() -> void:
	if not resonance_id.is_empty() and not Resonance.eligible(resonance_id,team_members()):
		resonance_notice=Resonance.get_rule(resonance_id).get("name","共鳴")+" 已停用：條件不足"
		resonance_id=""
	_sync_preset()

func choose_resonance(id: String) -> bool:
	if not id.is_empty() and not Resonance.eligible(id,team_members()):
		return false
	resonance_id=id
	resonance_notice=""
	_sync_preset()
	return true

func switch_preset(index: int) -> bool:
	if index<0 or index>=presets.size():
		return false
	_sync_preset()
	preset_index=index
	var selected_preset=presets[index]
	team_ids.assign(selected_preset.team)
	leader_id=selected_preset.leader
	resonance_id=selected_preset.resonance
	resonance_notice=""
	recheck_resonance()
	return true

func rename_preset(name_text: String) -> bool:
	var cleaned=name_text.strip_edges().substr(0,16)
	if cleaned.is_empty():
		return false
	presets[preset_index].name=cleaned
	return true

func snapshot() -> Dictionary:
	recheck_resonance()
	return {"artifact_owned":artifact_owned.duplicate(),"challenge_run":challenge_run.duplicate(true),"challenge_records":challenge_records.duplicate(true),"version":3,"presets":presets.duplicate(true),"preset_index":preset_index,"resonance":resonance_id,"owned":owned.duplicate(),"team":team_ids.duplicate(),"leader":leader_id,"gold":gold,"clears":clears,"growth":growth.duplicate(true),"free_summon_used":free_summon_used,"adventure_clears":adventure_clears.duplicate(true),"adventure_goals":adventure_goals.duplicate(true),"legacy_pity":legacy_pity.duplicate(true),"adventure_serial":adventure_serial,"adventure_settled":adventure_settled,"stage_clears":stage_clears.duplicate(true),"skill_levels":skill_levels.duplicate(true)}

func restore(raw) -> bool:
	if not raw is Dictionary or (raw.get("version",0)!=1 and raw.get("version",0)!=2 and raw.get("version",0)!=3):
		return false
	if not raw.get("owned") is Array or not raw.get("team") is Array:
		return false
	var new_owned: Array[String]=[]
	for id in raw.owned:
		if not id is String or not catalog.has(id) or id in new_owned:
			return false
		new_owned.append(id)
	for id in STARTERS:
		if not id in new_owned:
			return false
	var new_team: Array[String]=[]
	for id in raw.team:
		if not id is String or not id in new_owned or id in new_team:
			return false
		new_team.append(id)
	var new_leader=raw.get("leader","")
	if new_team.size()!=6 or not new_leader is String or not new_leader in new_team:
		return false
	var free_used=raw.get("free_summon_used",false)
	if not free_used is bool:
		return false
	var raw_stages=raw.get("stage_clears",{})
	if not raw_stages is Dictionary:
		return false
	var valid_clears={}
	for region in range(Stages.IDS.size()):
		for difficulty in range(Stages.DIFFICULTIES.size()):
			var stage_key=Stages.key(region,difficulty)
			if raw_stages.has(stage_key):
				if raw_stages[stage_key]!=true:
					return false
				if difficulty>0 and not valid_clears.has(Stages.key(region,difficulty-1)):
					return false
				valid_clears[stage_key]=true
	if valid_clears.size()!=raw_stages.size():
		return false
	var money=raw.get("gold",0)
	var wins=raw.get("clears",0)
	if not (money is int or money is float) or not (wins is int or wins is float):
		return false
	if money<0 or wins<0 or money>1000000000 or wins>10000000:
		return false
	var new_growth={}
	var saved=raw.get("growth",{})
	if not saved is Dictionary:
		return false
	for id in new_owned:
		var state=default_growth()
		if int(raw.version)>=2:
			if not saved.has(id) or not saved[id] is Dictionary:
				return false
			var value: Dictionary=saved[id]
			var level=value.get("level",0)
			var xp=value.get("xp",-1)
			var evolved=value.get("evolved",null)
			if not (level is int or level is float) or not (xp is int or xp is float) or not evolved is bool:
				return false
			if level<1 or level>level_cap(id) or xp<0 or xp>=xp_needed(int(level)) or int(level)!=level or int(xp)!=xp:
				return false
			if (level==level_cap(id) and xp!=0) or (evolved and level!=level_cap(id)):
				return false
			state={"level":int(level),"xp":int(xp),"evolved":evolved}
			var asc=int(value.get("ascension",0))
			var count=int(value.get("valid_clears",0))
			var trial=bool(value.get("awakened_trial",false))
			var potential=bool(value.get("potential",false))
			var branch_id=int(value.get("branch",-1))
			if asc<0 or asc>4 or count<0 or count>10000000: return false
			if asc>0 and (count<Growth.CLEARS[asc-1] or level<Growth.level_required(level_cap(id),asc) or (asc==4 and not evolved)): return false
			if (trial or potential) and (asc!=4 or not Growth.rules().branches.has(id)): return false
			if potential and (not trial or not branch_id in [0,1]): return false
			state.merge({"ascension":asc,"valid_clears":count,"awakened_trial":trial,"potential":potential,"branch":branch_id if potential else -1})
		new_growth[id]=state
	var saved_skills=raw.get("skill_levels",{})
	if not saved_skills is Dictionary:
		return false
	var new_skills={}
	for id in saved_skills:
		var level=saved_skills[id]
		if not id in new_owned or not (level is int or level is float) or int(level)!=level or level<1 or level>mini(SKILL_MAX,int(catalog[id].active_skill.cooldown_turns)):
			return false
		new_skills[id]=int(level)
	var new_presets=_default_presets(new_team,new_leader)
	var new_index=0
	if int(raw.version)==3:
		var saved_presets=raw.get("presets",[])
		var saved_index=raw.get("preset_index",-1)
		if not saved_presets is Array or saved_presets.size()!=5 or not (saved_index is int or saved_index is float) or int(saved_index)!=saved_index or saved_index<0 or saved_index>=5:
			return false
		new_index=int(saved_index)
		for i in range(5):
			var entry=saved_presets[i]
			if not entry is Dictionary or not entry.get("team") is Array or entry.team.size()!=6 or not entry.get("name") is String or entry.name.strip_edges().is_empty() or entry.name.length()>16 or not entry.get("resonance","") is String:
				return false
			var members: Array[String]=[]
			for id in entry.team:
				if not id in new_owned or id in members:
					return false
				members.append(id)
			if not entry.get("leader","") in members:
				return false
			var rid: String=entry.get("resonance","")
			if not rid.is_empty() and not Resonance.eligible(rid,team_members(members)):
				rid=""
			new_presets[i]={"name":entry.name,"team":members,"leader":entry.leader,"resonance":rid,"artifact":str(entry.get("artifact",""))}
		if new_presets[new_index].team!=new_team or new_presets[new_index].leader!=new_leader:
			return false
	var new_adventure={}
	var new_goals={}
	var saved_adventure=raw.get("adventure_clears",{})
	var saved_goals=raw.get("adventure_goals",{})
	if not saved_adventure is Dictionary or not saved_goals is Dictionary: return false
	for stage in Adventure.all():
		if saved_adventure.has(stage.id):
			if saved_adventure[stage.id]!=true or not Adventure.requirements_met(stage,new_adventure): return false
			new_adventure[stage.id]=true
		if saved_goals.has(stage.id):
			if not new_adventure.has(stage.id) or not saved_goals[stage.id] is Array: return false
			var goals: Array[int]=[]
			for value in saved_goals[stage.id]:
				if not (value is int or value is float) or int(value)!=value or value<0 or value>=3 or int(value) in goals: return false
				goals.append(int(value))
			new_goals[stage.id]=goals
	if new_adventure.size()!=saved_adventure.size() or new_goals.size()!=saved_goals.size(): return false
	var pity=raw.get("legacy_pity",{})
	var serial=raw.get("adventure_serial",0)
	var settled=raw.get("adventure_settled",0)
	if not pity is Dictionary or not (serial is int or serial is float) or not (settled is int or settled is float) or int(serial)!=serial or int(settled)!=settled or settled<0 or serial<settled or serial>100000000: return false
	var new_pity={}
	for key in pity:
		var stage=Adventure.get_stage(str(key))
		var rule=stage.get("card_reward",{})
		var count=pity[key]
		if rule.is_empty() or not new_adventure.has(key) or not (count is int or count is float) or count!=int(count) or count<1 or count>=int(rule.pity) or rule.id in new_owned: return false
		new_pity[key]=int(count)
	legacy_pity=new_pity
	adventure_serial=int(serial)
	adventure_settled=int(settled)
	adventure_pending=""
	adventure_clears=new_adventure
	adventure_goals=new_goals
	presets=new_presets
	preset_index=new_index
	resonance_id=presets[preset_index].resonance
	resonance_notice=""
	skill_levels=new_skills
	owned.assign(new_owned)
	growth=new_growth
	team_ids.assign(new_team)
	leader_id=new_leader
	gold=int(money)
	clears=int(wins)
	free_summon_used=free_used
	stage_clears=valid_clears
	refresh_artifacts()
	for entry in presets:
		if not str(entry.get("artifact","")) in artifact_owned: entry.artifact=""
	var saved_records=raw.get("challenge_records",{})
	challenge_records=Challenge.validated_records(saved_records)
	var saved_run=raw.get("challenge_run",{})
	# Invalid optional challenge data must not erase the player's original profile.
	challenge_run=saved_run.duplicate(true) if saved_run is Dictionary and Challenge.valid_run(saved_run,owned) else {}
	return true

func choose_leader(id: String) -> bool:
	if not id in team_ids or leader_id==id:
		return false
	leader_id=id
	_sync_preset()
	return true

func equip(slot: int, id: String) -> bool:
	if slot<0 or slot>=team_ids.size() or not id in owned:
		return false
	var previous=team_ids[slot]
	if previous==id:
		return false
	var existing=team_ids.find(id)
	if existing>=0:
		team_ids[existing]=previous
	else:
		if leader_id==previous:
			leader_id=id
	team_ids[slot]=id
	recheck_resonance()
	return true

func series_for(id: String) -> String:
	return str(catalog[id].get("series","旅者"))

func summon_pool_for(id: String) -> String:
	var series=series_for(id)
	return "希臘" if series=="希臘第二篇" else series

func acquisition_for(id: String) -> String:
	if catalog[id].has("adventure_exclusive"):
		return "傳承秘境 · "+Adventure.get_stage(catalog[id].adventure_exclusive).name+" 限定"
	if catalog[id].get("trial_exclusive",false):
		return Stages.NAMES[Stages.ASCENSION_REWARDS.find(id)]+" 星界級首通"
	if catalog[id].get("black_gold",false):
		return "黑金召喚／"+Stages.NAMES[Stages.BLACK_REWARDS.find(id)]+" 地獄級首通"
	var result="普通召喚（"+summon_pool_for(id)+"）／教學通關"
	if id in STARTERS:
		result="初始角色／"+result
	elif id in Stages.REWARDS:
		result+="／"+Stages.NAMES[Stages.REWARDS.find(id)]+" 試煉首通"
	return result

func summon_candidates(pool: String) -> Array[String]:
	var result: Array[String]=[]
	if not pool in SUMMON_POOLS:
		return result
	for id in catalog:
		if not id in owned and not catalog[id].get("trial_exclusive",false) and not catalog[id].has("adventure_exclusive") and ((pool=="黑金" and catalog[id].get("black_gold",false)) or (pool!="黑金" and not catalog[id].get("black_gold",false) and (pool=="全部" or summon_pool_for(id)==pool))):
			result.append(id)
	return result

func summon_price(pool: String="全部") -> int:
	return BLACK_SUMMON_COST if pool=="黑金" else (SUMMON_COST if free_summon_used else 0)

func summon_reason(pool: String) -> String:
	if summon_candidates(pool).is_empty():
		return "卡池已收集完成"
	if gold<summon_price(pool):
		return "金幣不足"
	return ""

# Uniform selection among unowned cards, never removes gold on a rejected request.
func summon(pool: String) -> String:
	if not summon_reason(pool).is_empty():
		return ""
	var choices=summon_candidates(pool)
	var id=choices[summon_rng.randi_range(0,choices.size()-1)]
	gold-=summon_price(pool)
	if pool!="黑金":
		free_summon_used=true
	owned.append(id)
	growth[id]=default_growth()
	return id

func award_clear() -> String:
	clears+=1
	gold+=100
	for id in team_ids:
		add_xp(id,CLEAR_XP)
	# Alternate the original collection and mythology pool, then exhaust remaining cards.
	var candidates: Array=catalog.keys().filter(func(id): return not catalog[id].get("black_gold",false) and not catalog[id].get("trial_exclusive",false) and not catalog[id].has("adventure_exclusive"))
	if clears%2==0:
		candidates=candidates.filter(func(id): return catalog[id].has("series"))+candidates.filter(func(id): return not catalog[id].has("series"))
	for id in candidates:
		if not id in owned:
			owned.append(id)
			growth[id]=default_growth()
			return id
	return ""

func stage_unlocked(region: int,difficulty: int) -> bool:
	return Stages.valid(region,difficulty) and (difficulty==0 or stage_clears.has(Stages.key(region,difficulty-1)))

func stage_completed(region: int,difficulty: int) -> bool:
	return Stages.valid(region,difficulty) and stage_clears.has(Stages.key(region,difficulty))

func award_stage(region: int,difficulty: int) -> Dictionary:
	if not stage_unlocked(region,difficulty):
		return {}
	var first=not stage_completed(region,difficulty)
	var money: int=Stages.BASE_GOLD[difficulty]+(Stages.FIRST_BONUS[difficulty] if first else 0)
	var id: String=Stages.reward_id(region,difficulty)
	var drop=""
	if first and catalog.has(id) and not id in owned:
		owned.append(id)
		growth[id]=default_growth()
		drop=id
	stage_clears[Stages.key(region,difficulty)]=true
	refresh_artifacts()
	gold+=money
	clears+=1
	for member in team_ids:
		add_xp(member,CLEAR_XP)
	return {"first":first,"gold":money,"xp":CLEAR_XP,"first_gold":Stages.FIRST_BONUS[difficulty] if first else 0,"card":drop}

func adventure_unlocked(id: String) -> bool:
	var stage=Adventure.get_stage(id)
	return not stage.is_empty() and Adventure.requirements_met(stage,adventure_clears)

func begin_adventure(id: String) -> int:
	if not adventure_unlocked(id): return 0
	adventure_serial+=1
	adventure_pending=id
	return adventure_serial

func award_adventure(id: String, result: Dictionary, run_id: int=0, members: Array=[]) -> Dictionary:
	if not adventure_unlocked(id) or not result.get("won",false):
		return {}
	var stage=Adventure.get_stage(id)
	var rule: Dictionary=stage.get("card_reward",{})
	if run_id>0:
		if run_id!=adventure_serial or run_id<=adventure_settled or adventure_pending!=id: return {}
	elif not rule.is_empty(): return {}
	if run_id>0:
		adventure_settled=run_id
		adventure_pending=""
	if run_id>0: record_growth_clear(members,int(stage.get("awakening_element",-1)))
	var first=not adventure_clears.has(id)
	var reward=stage.reward
	var drops=Adventure.drops(stage)
	var money=int(drops.gold)+(int(reward.first_gold) if first else 0)
	var claimed: Array=adventure_goals.get(id,[])
	var newly=[]
	for i in range(stage.objectives.size()):
		if not i in claimed and Adventure.achieved(stage.objectives[i],result):
			claimed.append(i)
			newly.append(i)
			money+=int(reward.objective_gold)
	adventure_clears[id]=true
	refresh_artifacts()
	adventure_goals[id]=claimed
	gold+=money
	clears+=1
	for member in team_ids:
		add_xp(member,int(drops.xp))
	var card=""
	if not rule.is_empty() and not rule.id in owned:
		var count=int(legacy_pity.get(id,0))+1
		if count>=int(rule.pity) or summon_rng.randf()<float(rule.chance):
			card=rule.id
			owned.append(card)
			growth[card]=default_growth()
			legacy_pity.erase(id)
		else:
			legacy_pity[id]=count
	return {"first":first,"gold":money,"xp":int(drops.xp),"first_gold":int(reward.first_gold) if first else 0,"objective_gold":newly.size()*int(reward.objective_gold),"goals":newly,"card":card,"pity":int(legacy_pity.get(id,0))}

func load_progress(path: String=SAVE_PATH) -> bool:
	var contents=""
	if OS.has_feature("web") and path==SAVE_PATH:
		var result=JavaScriptBridge.eval("(function(){try { return localStorage.getItem("+JSON.stringify(WEB_KEY)+") || ''; } catch(e) { return ''; }})()",true)
		if result is String:
			contents=result
	elif FileAccess.file_exists(path):
		contents=FileAccess.get_file_as_string(path)
	if contents.is_empty():
		return false
	var raw=JSON.parse_string(contents)
	if not restore(raw): return false
	# Persist legacy entitlement backfill once; never re-run rewards.
	if raw.get("artifact_owned",[])!=artifact_owned and not artifact_owned.is_empty(): save_progress(path)
	return true

func save_progress(path: String=SAVE_PATH) -> bool:
	var contents=JSON.stringify(snapshot())
	if OS.has_feature("web") and path==SAVE_PATH:
		var result=JavaScriptBridge.eval("(function(){try { const key="+JSON.stringify(WEB_KEY)+", value="+JSON.stringify(contents)+"; localStorage.setItem(key,value); return localStorage.getItem(key)===value ? 'saved' : 'failed'; } catch(e) { return 'failed'; }})()",true)
		return str(result)=="saved"
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(contents)
	file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

func challenge_unlocked(mode: String) -> bool:
	if mode=="tower": return adventure_clears.has("M08")
	return mode=="infinite" and int(challenge_records.get("tower",{}).get("highest",0))>=30

func begin_long_challenge(mode: String, seed_value: int) -> bool:
	if not challenge_unlocked(mode) or not challenge_run.is_empty(): return false
	var locked_growth={}
	var locked_skills={}
	for id in team_ids:
		locked_growth[id]=growth[id].duplicate(true)
		locked_skills[id]=skill_level(id)
	challenge_run={"mode":mode,"seed":str(seed_value),"floor":1,"cleared":0,"phase":"battle","team":team_ids.duplicate(),"leader":leader_id,"resonance":resonance_id,"growth":locked_growth,"skills":locked_skills,"rests":[],"gold":0,"xp":0,"pending_gold":0,"pending_xp":0,"record":false}
	challenge_run.artifact=Artifact.get_rule(equipped_artifact())
	challenge_run.config=Challenge.floor_config(mode,1,seed_value)
	return true

# One atomic profile snapshot contains the cleared-floor ledger and reward balance.
# A repeated win callback cannot pass the phase/cleared check.
func settle_long_floor(b, board) -> bool:
	var r=challenge_run
	if r.is_empty() or r.phase!="battle" or b.outcome!="won" or int(r.cleared)!=int(r.floor)-1: return false
	var floor=int(r.floor)
	r.cleared=floor
	r.state=Challenge.capture(b,board)
	var record: Dictionary=challenge_records.get(r.mode,{"highest":0,"turns":0,"combo":0,"milestones":[],"titles":[]})
	var old=int(record.highest)
	if floor>old or (floor==old and b.run_turns<int(record.turns)):
		record.highest=floor
		record.turns=b.run_turns
		record.team=r.team.duplicate()
		record.leader=r.leader
		record.resonance=r.resonance
		r.record=r.record or floor>old
	record.combo=maxi(int(record.combo),b.run_max_combo)
	for unit in [r.config]+r.config.get("allies",[]):
		r.pending_gold=int(r.get("pending_gold",0))+int(unit.get("drop",{}).get("gold",0))
		r.pending_xp=int(r.get("pending_xp",0))+int(unit.get("drop",{}).get("xp",0))
	var step=5 if r.mode=="tower" else 10
	var limit=50 if r.mode=="tower" else 100
	# General repeat rewards only after actual cleared blocks, never upon entry.
	if floor%step==0:
		var coins=int(r.pending_gold)
		var xp=int(r.pending_xp)
		r.pending_gold=0
		r.pending_xp=0
		if floor<=limit and not floor in record.milestones:
			record.milestones.append(floor)
			if not r.has("new_milestones"): r.new_milestones=[]
			r.new_milestones.append(floor)
			coins+=120+floor*3
			xp+=floor*4
			var name_text=Challenge.TITLES[r.mode].get(str(floor),"")
			if not name_text.is_empty():
				record.titles.append(name_text)
				if not r.has("new_titles"): r.new_titles=[]
				r.new_titles.append(name_text)
		var previous_gold=gold
		gold=mini(1000000000,gold+coins)
		if not r.has("xp_actual"):
			r.legacy_xp=int(r.xp)
			r.xp_actual=0
		if not r.has("level_changes"): r.level_changes=[]
		for id in r.team:
			var before=state_for(id).duplicate(true)
			add_xp(id,xp)
			var after=state_for(id)
			var gained=int(after.xp)-int(before.xp)
			for lv in range(int(before.level),int(after.level)): gained+=xp_needed(lv)
			r.xp_actual+=maxi(0,gained)
			if int(after.level)>int(before.level):
				var prefix=str(catalog[id].name)+" "
				var initial=int(before.level)
				for i in range(r.level_changes.size()-1,-1,-1):
					if str(r.level_changes[i]).begins_with(prefix):
						initial=int(str(r.level_changes[i]).get_slice("Lv",1).get_slice(" ",0))
						r.level_changes.remove_at(i)
				r.level_changes.append("%sLv%d → %d" % [prefix,initial,after.level])
		record_growth_clear(b.team)
		r.gold+=gold-previous_gold
		r.xp+=xp
	challenge_records[r.mode]=record
	r.phase="rest" if floor%10==0 and not (r.mode=="tower" and floor==50) else "next"
	return true

func training_preview(id: String, count: int) -> Dictionary:
	var state=state_for(id).duplicate(true)
	var cap=level_cap(id)
	var times=0
	while times<count and (times+1)*TRAIN_COST<=gold and int(state.level)<cap:
		times+=1
		state.xp+=TRAIN_XP
		while state.level<cap and state.xp>=xp_needed(state.level):
			state.xp-=xp_needed(state.level)
			state.level+=1
		if state.level==cap: state.xp=0
	return {"count":times,"cost":times*TRAIN_COST,"state":state,"stats":card_stats(catalog[id],state)}

func train_batch(id: String,count: int) -> int:
	if not id in owned: return 0
	var plan=training_preview(id,count)
	gold-=int(plan.cost)
	growth[id]=plan.state
	return int(plan.count)

func ascension_reason(id: String) -> String:
	if not id in owned: return "尚未取得"
	var state=state_for(id)
	var n=int(state.get("ascension",0))
	if n>=4: return "昇華已完成"
	if state.level<Growth.level_required(level_cap(id),n+1): return "等級不足"
	if int(state.get("valid_clears",0))<Growth.CLEARS[n]: return "通關次數不足"
	if n==3 and not state.evolved: return "需完成進化"
	if gold<Growth.COSTS[n]: return "金幣不足"
	return ""

func ascend(id: String) -> bool:
	if not ascension_reason(id).is_empty(): return false
	var n=int(growth[id].get("ascension",0))
	gold-=Growth.COSTS[n]
	growth[id].ascension=n+1
	return true

func potential_cost(id: String) -> int:
	return 1000 if id.begins_with("OL") else 600

func potential_reason(id: String) -> String:
	if not id in owned: return "尚未取得"
	if not Growth.rules().branches.has(id): return "尚未開放"
	var state=state_for(id)
	if state.get("potential",false): return "已解放"
	if int(state.get("ascension",0))!=4 or not state.evolved or state.level!=level_cap(id): return "需完成昇華 IV"
	if not state.get("awakened_trial",false): return "需上陣通過對應覺醒試煉"
	if gold<potential_cost(id): return "金幣不足"
	return ""

func unlock_potential(id: String) -> bool:
	if not potential_reason(id).is_empty(): return false
	gold-=potential_cost(id)
	growth[id].potential=true
	growth[id].branch=0
	return true

func choose_branch(id: String,index: int) -> bool:
	if not id in owned or not state_for(id).get("potential",false) or not index in [0,1]: return false
	growth[id].branch=index
	return true

func record_growth_clear(members: Array,trial_element: int=-1) -> void:
	var seen=[]
	for member in members:
		var id=str(member.id)
		if not id in owned or id in seen: continue
		seen.append(id)
		var state=growth[id]
		state.valid_clears=mini(10000000,int(state.get("valid_clears",0))+1)
		if trial_element>=0 and int(member.get("element",-1))==trial_element and Growth.rules().branches.has(id) and int(member.get("ascension",0))==4 and bool(member.get("evolved",false)) and int(member.get("level",0))==level_cap(id):
			state.awakened_trial=true

# Ownership is the deterministic entitlement ledger. Recomputing is idempotent
# and never calls reward functions (including during migration).
func refresh_artifacts() -> void:
	artifact_owned=Artifact.earned(stage_clears,adventure_clears)

func equipped_artifact() -> String:
	return str(presets[preset_index].get("artifact","")) if not presets.is_empty() else ""

func equip_artifact(id: String) -> bool:
	if not id.is_empty() and not id in artifact_owned: return false
	if presets.is_empty(): return false
	presets[preset_index].artifact=id
	return true
