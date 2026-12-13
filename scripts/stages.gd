extends RefCounted
const Board=preload("res://scripts/board.gd")
# Original independent elemental trials. Tutorial remains the original three-floor run.
const IDS=["water","fire","wood","light","dark"]
const NAMES=["滄海神殿","熔岩王城","森羅遺跡","星光聖域","幽冥深淵"]
const DIFFICULTIES=["普通","困難","地獄級","星界級"]
const SKILLS=["shift","enrage","corrupt","combo_guard","drain"]
const SKILL_NAMES=["轉化心符石","半血狂暴","腐蝕心符石","少於4 Combo普攻減傷","攻擊後回復"]
const REWARDS=["W003","F003","G003","L003","D003"]
const BLACK_REWARDS=["BG01","BG02","BG03","BG04","BG05"]
const ART_IDS=[
	["MY02","DR01","BG01"],["DM01","DR02","BG02"],["DM04","DR03","BG03"],["DM05","DR04","BG04"],["DM02","DR05","BG05"]
]
const ENEMY_NAMES=[
	["潮衛","蒼海巨龍","滄海皇龍"],["焰魔","熔岩翼龍","赤墟炎帝"],["荊棘魔后","森靈古龍","森羅神主"],["墮光騎士","金曜天龍","星耀天君"],["永夜魔君","深淵冥龍","幽冥魔帝"]
]
const BASE_GOLD=[120,200,320,480]
const FIRST_BONUS=[100,180,300,520]
const ASCENSION_REWARDS=["AS01","AS02","AS03","AS04","AS05"]
const ASCENSION_HINTS=["自然連擊盾 · 冰珠","屬性盾 · 燃珠","自然連擊盾 · 鎖珠","自然連擊盾 · 強化珠","屬性盾 · 鎖珠"]
static func key(region: int,difficulty: int) -> String:
	return IDS[region]+":"+str(difficulty)
static func valid(region: int,difficulty: int) -> bool:
	return region>=0 and region<IDS.size() and difficulty>=0 and difficulty<DIFFICULTIES.size()
static func reward_id(region: int,difficulty: int) -> String:
	if difficulty==3:
		return ASCENSION_REWARDS[region]
	return BLACK_REWARDS[region] if difficulty==2 else REWARDS[region]

static func floor_count(difficulty: int) -> int:
	return 5 if difficulty==3 else 3

static func encounters(region: int,difficulty: int,balanced: bool=true) -> Array:
	if not valid(region,difficulty):
		return []
	if difficulty==3:
		return _scale_hp(_ascension(region),3.0) if balanced else _ascension(region)
	var factor: float=[1.0,1.65,2.6][difficulty]
	var out=[]
	for floor_index in range(3):
		var hp: int=[1200,1550,2100][floor_index]
		var atk: int=[200,250,310][floor_index]
		var period=2 if difficulty<2 else (2 if floor_index<2 else 1)
		out.append({"id":IDS[region]+"_"+str(floor_index),"name":ENEMY_NAMES[region][floor_index],"hp":roundi(hp*factor),"attack":roundi(atk*factor),"period":period,"element":region,"skill":SKILLS[region] if floor_index==2 else (SKILLS[region] if floor_index==1 and difficulty>=1 and SKILLS[region] in ["shift","corrupt"] else ""),"boss":floor_index==2,"art":ART_IDS[region][floor_index]})
		var unit: Dictionary=out[-1]
		if floor_index<2:
			var ally_element=(region+1)%5
			unit.hp=roundi(unit.hp*0.62)
			unit.attack=roundi(unit.attack*0.65)
			unit.allies=[{"id":unit.id+"_ally","name":"元素護衛","hp":roundi(hp*factor*0.48),"attack":roundi(atk*factor*0.52),"period":3,"element":ally_element,"skill":"","boss":false,"art":ART_IDS[ally_element][floor_index]}]
			unit.entry_mark=[Board.Mark.FROZEN,Board.Mark.BURNING,Board.Mark.LOCKED,Board.Mark.ENHANCED,Board.Mark.LOCKED][region]
			unit.entry_enhanced=true
			if difficulty>=1:
				unit.hazard=unit.entry_mark
		elif difficulty==2:
			unit.phase_art=ART_IDS[region][1]
			unit.phase_element=region
			unit.hazard=[Board.Mark.FROZEN,Board.Mark.BURNING,Board.Mark.LOCKED,Board.Mark.ENHANCED,Board.Mark.LOCKED][region]
	return _scale_hp(out,[2.2,3.0,4.0][difficulty]) if balanced else out

static func _scale_hp(out: Array, factor: float) -> Array:
	for f in out:
		f.hp=roundi(f.hp*factor*(1.15 if f.get("boss",false) else 1.0))
		for a in f.get("allies",[]): a.hp=roundi(a.hp*factor)
	return out

# Endgame gauntlet: two guard floors, a recovery window, a shield duel and a
# two-form boss. The existing 15 stages and their save keys are unchanged.
static func _ascension(region: int) -> Array:
	var mark: int=[Board.Mark.FROZEN,Board.Mark.BURNING,Board.Mark.LOCKED,Board.Mark.ENHANCED,Board.Mark.LOCKED][region]
	var out=encounters(region,2,false).duplicate(true)
	var scout: Dictionary=out[0]
	var guardian: Dictionary=out[1]
	var boss: Dictionary=out[2]
	scout.hp=roundi(scout.hp*1.2)
	scout.natural_guard=4
	guardian.hp=roundi(guardian.hp*1.25)
	guardian.element_guard=(region+1)%5
	var respite={"id":IDS[region]+"_ascension_2","name":"星界守衛","hp":4200,"attack":380,"period":3,"element":region,"skill":"","boss":false,"art":ART_IDS[region][0],"entry_enhanced":true}
	var duel={"id":IDS[region]+"_ascension_3","name":"星界神龍","hp":6800,"attack":630,"period":2,"element":region,"skill":SKILLS[region],"boss":false,"art":ART_IDS[region][1],"entry_mark":mark,"hazard":mark}
	if region in [1,4]:
		duel.element_guard=(region+2)%5
	else:
		duel.natural_guard=5
	boss.hp=roundi(boss.hp*1.8)
	boss.attack=roundi(boss.attack*1.2)
	boss.period=2
	boss.natural_guard=5
	boss.entry_mark=mark
	boss.entry_enhanced=true
	return [scout,guardian,respite,duel,boss]
