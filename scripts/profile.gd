extends RefCounted

const Stages=preload("res://scripts/stages.gd")
const STARTERS=["W001","F001","G001","L001","D001","W002"]
const SAVE_PATH="user://astral_relics_profile.json"
# The repository Pages releases share an origin even when their paths change.
const WEB_KEY="astral-relics-game-bridge2-profile-v1"
var catalog: Dictionary={}
var owned: Array[String]=[]
var team_ids: Array[String]=[]
var leader_id="W001"
var gold=0
var clears=0
var free_summon_used=false
var stage_clears: Dictionary={}
var skill_levels: Dictionary={}
const SKILL_MAX=5
const SKILL_COST=80
const SUMMON_COST=100
const BLACK_SUMMON_COST=500
const SUMMON_POOLS=["全部","中國","日本","魔族","龍族","黑金","希臘","埃及","北歐","旅者","凱爾特","美索不達米亞","星界機械","荒野獸靈"]
var summon_rng=RandomNumberGenerator.new()
var growth: Dictionary={}
const TRAIN_COST=25
const TRAIN_XP=120
const CLEAR_XP=120
const EVOLVE_COST=500
const EVOLVE_BONUS=1.20

func setup(cards: Array) -> void:
	catalog.clear()
	for card in cards:
		catalog[str(card.id)]=card
	owned.assign(STARTERS)
	team_ids.assign(STARTERS)
	leader_id=team_ids[0]
	gold=0
	clears=0
	free_summon_used=false
	stage_clears.clear()
	skill_levels.clear()
	summon_rng.randomize()
	growth.clear()
	for id in owned:
		growth[id]=default_growth()

static func default_growth() -> Dictionary:
	return {"level":1,"xp":0,"evolved":false}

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
		stats[key]=floori((base+(maximum-base)*ratio)*bonus+0.00001)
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

func snapshot() -> Dictionary:
	return {"version":2,"owned":owned.duplicate(),"team":team_ids.duplicate(),"leader":leader_id,"gold":gold,"clears":clears,"growth":growth.duplicate(true),"free_summon_used":free_summon_used,"stage_clears":stage_clears.duplicate(true),"skill_levels":skill_levels.duplicate(true)}

func restore(raw) -> bool:
	if not raw is Dictionary or (raw.get("version",0)!=1 and raw.get("version",0)!=2):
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
		if int(raw.version)==2:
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
	skill_levels=new_skills
	owned.assign(new_owned)
	growth=new_growth
	team_ids.assign(new_team)
	leader_id=new_leader
	gold=int(money)
	clears=int(wins)
	free_summon_used=free_used
	stage_clears=valid_clears
	return true

func choose_leader(id: String) -> bool:
	if not id in team_ids or leader_id==id:
		return false
	leader_id=id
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
	return true

func series_for(id: String) -> String:
	return str(catalog[id].get("series","旅者"))

func acquisition_for(id: String) -> String:
	if catalog[id].get("trial_exclusive",false):
		return Stages.NAMES[Stages.ASCENSION_REWARDS.find(id)]+" 星界級首通"
	if catalog[id].get("black_gold",false):
		return "黑金召喚／"+Stages.NAMES[Stages.BLACK_REWARDS.find(id)]+" 地獄級首通"
	var result="普通召喚（"+series_for(id)+"）／教學通關"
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
		if not id in owned and not catalog[id].get("trial_exclusive",false) and ((pool=="黑金" and catalog[id].get("black_gold",false)) or (pool!="黑金" and not catalog[id].get("black_gold",false) and (pool=="全部" or series_for(id)==pool))):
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
	var candidates: Array=catalog.keys().filter(func(id): return not catalog[id].get("black_gold",false) and not catalog[id].get("trial_exclusive",false))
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
	gold+=money
	clears+=1
	for member in team_ids:
		add_xp(member,CLEAR_XP)
	return {"first":first,"gold":money,"card":drop}

func load_progress(path: String=SAVE_PATH) -> bool:
	var contents=""
	if OS.has_feature("web") and path==SAVE_PATH:
		var result=JavaScriptBridge.eval("try { localStorage.getItem("+JSON.stringify(WEB_KEY)+") || '' } catch(e) { '' }",true)
		if result is String:
			contents=result
	elif FileAccess.file_exists(path):
		contents=FileAccess.get_file_as_string(path)
	if contents.is_empty():
		return false
	return restore(JSON.parse_string(contents))

func save_progress(path: String=SAVE_PATH) -> bool:
	var contents=JSON.stringify(snapshot())
	if OS.has_feature("web") and path==SAVE_PATH:
		return JavaScriptBridge.eval("try { localStorage.setItem("+JSON.stringify(WEB_KEY)+","+JSON.stringify(contents)+"); true } catch(e) { false }",true)==true
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if file==null:
		return false
	file.store_string(contents)
	file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK
