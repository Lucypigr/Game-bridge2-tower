extends RefCounted

const ELEMENTS = ["water","fire","wood","light","dark"]
const STARTERS = ["W001","F001","G001","L001","D001","W002"]
const ENEMY_MAX = 1500
const ENEMY_ATK = 260
const ENEMY_PERIOD = 2
const ENEMY_ELEMENT = 1
# Original encounter definitions; all progression uses this data instead of fixed enemy constants.
const ENCOUNTERS = [
	{"id":"ember_guard","name":"焰角守衛","hp":1500,"attack":260,"period":2,"element":1,"skill":"","boss":false},
	{"id":"thorn_sentinel","name":"荊棘魔衛","hp":1100,"attack":230,"period":2,"element":2,"skill":"corrupt","boss":false},
	{"id":"eclipse_drake","name":"蝕月巨龍","hp":1800,"attack":300,"period":2,"element":4,"skill":"enrage","boss":true}
]
var encounters: Array = ENCOUNTERS.duplicate(true)
var floor_index=0
var enemy: Dictionary=ENCOUNTERS[0].duplicate(true)
var enraged=false
var enemy_skill_pending=false
var team: Array[Dictionary] = []
var max_hp: int = 0
var recovery: int = 0
var hp: int = 0
var enemy_hp: int = ENEMY_MAX
var cooldown: int = ENEMY_PERIOD
var outcome: String = "active"
var last: Dictionary = {}
var skill_cd: Array[int] = []
var shield_turns=0
var shield_fraction=0.0
var leader_index=0
var encounter_started=false
const ORBS=["water","fire","wood","light","dark","heal"]

func setup(cards: Array, team_ids: Array=STARTERS, stages: Array=ENCOUNTERS) -> void:
	encounters=stages.duplicate(true) if not stages.is_empty() else ENCOUNTERS.duplicate(true)
	team.clear()
	leader_index=0
	for id in team_ids:
		for card in cards:
			if card.id==id:
				var stats: Dictionary=card.stats.level_1
				team.append({"id":id,"element":ELEMENTS.find(card.element),"attack":int(stats.attack),"hp":int(stats.hp),"recovery":int(stats.recovery),"name":str(card.name),"skill":card.get("active_skill",{}),"leader":card.get("leader_skill",{})})
				break
	reset()

func leader_effects() -> Array:
	if leader_index<0 or leader_index>=team.size():
		return []
	var skill: Dictionary=team[leader_index].leader
	return skill.get("effects",[])

func _matches_target(effect: Dictionary, member: Dictionary) -> bool:
	var target=effect.get("target","team")
	if target is String and target=="team":
		return true
	if target is Dictionary and target.has("element"):
		return member.element==ELEMENTS.find(target.element)
	return false

func _stat_multiplier(type: String, member: Dictionary) -> float:
	var value=1.0
	for effect in leader_effects():
		if effect.type==type and _matches_target(effect,member):
			value*=float(effect.multiplier)
	return value

func _recalculate_stats() -> void:
	max_hp=0
	recovery=0
	for member in team:
		max_hp+=roundi(member.hp*_stat_multiplier("hp_multiplier",member))
		recovery+=roundi(member.recovery*_stat_multiplier("recovery_multiplier",member))

func set_leader(index: int) -> bool:
	if encounter_started or outcome!="active" or index<0 or index>=team.size():
		return false
	leader_index=index
	_recalculate_stats()
	hp=max_hp
	return true

func _condition_met(condition: Dictionary, matched: Array[int], combos: int) -> bool:
	if condition.has("min_combo") and combos<int(condition.min_combo):
		return false
	if condition.has("min_matched_orbs"):
		for element in condition.min_matched_orbs:
			var typ=ORBS.find(element)
			if typ<0 or matched[typ]<int(condition.min_matched_orbs[element]):
				return false
	if condition.has("min_distinct_attack_elements"):
		var distinct=0
		for typ in range(5):
			if matched[typ]>0 and team.any(func(member): return member.element==typ):
				distinct+=1
		if distinct<int(condition.min_distinct_attack_elements):
			return false
	if condition.has("max_hp_fraction") and float(hp)/maxi(1,max_hp)>float(condition.max_hp_fraction):
		return false
	return true

func attack_multiplier(member: Dictionary, matched: Array[int], combos: int) -> float:
	var value=_stat_multiplier("attack_multiplier",member)
	for effect in leader_effects():
		if effect.type=="conditional_attack_multiplier" and _matches_target(effect,member) and _condition_met(effect.get("condition",{}),matched,combos):
			value*=float(effect.multiplier)
	return value

func _load_floor(index: int) -> void:
	floor_index=index
	enemy=encounters[index].duplicate(true)
	enemy_hp=int(enemy.hp)
	cooldown=int(enemy.period)
	enraged=false
	enemy_skill_pending=false

func advance_floor() -> bool:
	if outcome!="floor_clear" or floor_index+1>=encounters.size():
		return false
	_load_floor(floor_index+1)
	outcome="active"
	return true

# An enemy conversion is applied once, after the counterattack has been animated.
func apply_enemy_skill(board) -> Array[int]:
	var changed: Array[int]=[]
	if not enemy_skill_pending:
		return changed
	enemy_skill_pending=false
	if outcome!="active" or enemy.skill!="corrupt":
		return changed
	var candidates: Array[int]=[]
	for i in range(board.cells.size()):
		if board.cells[i]==5:
			candidates.append(i)
	for j in range(mini(3,candidates.size())):
		var cell: int=candidates.pop_at(board.rng.randi_range(0,candidates.size()-1))
		board.cells[cell]=2
		changed.append(cell)
	return changed

func reset() -> void:
	_recalculate_stats()
	encounter_started=false
	hp=max_hp
	_load_floor(0)
	outcome="active"
	last={}
	skill_cd.clear()
	for card in team:
		skill_cd.append(0)
	shield_turns=0
	shield_fraction=0.0

# Each effect must have a useful target before cooldown is spent.
func skill_reason(index: int, board) -> String:
	if outcome!="active" or index<0 or index>=team.size():
		return "不可使用"
	if skill_cd[index]>0:
		return "冷卻中"
	var skill: Dictionary=team[index].skill
	var effects: Array=skill.get("effects",[])
	if effects.is_empty():
		return "無技能"
	for effect in effects:
		match effect.type:
			"convert_orbs":
				var from=ORBS.find(effect.from)
				var to=ORBS.find(effect.to)
				if from<0 or to<0 or from==to:
					return "不可使用"
				if not board.cells.has(from):
					return "無對應符石"
			"heal":
				if hp>=max_hp:
					return "生命已滿"
			"damage_reduction":
				if shield_turns>0:
					return "屏障使用中"
			_:
				return "尚未開放"
	return ""

func cast_skill(index: int, board) -> Dictionary:
	if not skill_reason(index,board).is_empty():
		return {}
	var skill: Dictionary=team[index].skill
	var result={"changed":[],"heal":0,"shield":0}
	for effect in skill.effects:
		match effect.type:
			"convert_orbs":
				var candidates: Array[int]=[]
				for i in range(board.cells.size()):
					if board.cells[i]==ORBS.find(effect.from):
						candidates.append(i)
				for j in range(mini(int(effect.count),candidates.size())):
					var chosen: int=board.rng.randi_range(0,candidates.size()-1)
					var cell: int=candidates.pop_at(chosen)
					board.cells[cell]=ORBS.find(effect.to)
					result.changed.append(cell)
			"heal":
				var gain=mini(max_hp-hp,roundi(max_hp*float(effect.fraction)))
				hp+=gain
				result.heal+=gain
			"damage_reduction":
				shield_fraction=clampf(float(effect.fraction),0,1)
				shield_turns=int(effect.turns)
				result.shield=shield_turns
	encounter_started=true
	skill_cd[index]=int(skill.cooldown_turns)
	return result

static func affinity(attacker: int, defender: int) -> float:
	if (attacker==0 and defender==1) or (attacker==1 and defender==2) or (attacker==2 and defender==0) or (attacker==3 and defender==4) or (attacker==4 and defender==3):
		return 1.5
	if (attacker==1 and defender==0) or (attacker==2 and defender==1) or (attacker==0 and defender==2):
		return 0.75
	return 1.0

func resolve(groups: Array) -> Dictionary:
	if outcome!="active":
		return {}
	encounter_started=true
	var matched: Array[int]=[0,0,0,0,0,0]
	var valid_combos=0
	var powers: Array[float]=[0.0,0.0,0.0,0.0,0.0,0.0]
	for g in groups:
		var typ: int=g.type
		var size: int=g.size
		if typ>=0 and typ<6 and size>=3:
			powers[typ]+=1.0+0.25*(size-3)
			matched[typ]+=size
			valid_combos+=1
	var multiplier=1.0+0.2*maxi(0,valid_combos-1)
	var damage=0
	var attacks: Array[int]=[0,0,0,0,0]
	var member_hits: Array[int]=[]
	var leader_multipliers: Array[float]=[]
	for card in team:
		var typ: int=card.element
		if typ>=0 and typ<5:
			var bonus=attack_multiplier(card,matched,valid_combos)
			leader_multipliers.append(bonus)
			var hit=roundi(card.attack*powers[typ]*multiplier*affinity(typ,int(enemy.element))*bonus)
			attacks[typ]+=hit
			damage+=hit
			member_hits.append(hit)
		else:
			member_hits.append(0)
			leader_multipliers.append(1.0)
	var heal=mini(max_hp-hp,roundi(recovery*powers[5]*multiplier))
	hp+=heal
	enemy_hp=maxi(0,enemy_hp-damage)
	var received=0
	var newly_enraged=false
	enemy_skill_pending=false
	if enemy_hp==0:
		outcome="won" if floor_index+1>=encounters.size() else "floor_clear"
	else:
		if enemy.skill=="enrage" and not enraged and enemy_hp*2<=int(enemy.hp):
			enraged=true
			newly_enraged=true
		cooldown-=1
		if cooldown==0:
			var strength=float(enemy.attack)*(1.5 if enraged else 1.0)
			received=mini(hp,roundi(strength*(1.0-shield_fraction)))
			hp-=received
			cooldown=int(enemy.period)
			if hp==0:
				outcome="lost"
			elif enemy.skill=="corrupt":
				enemy_skill_pending=true
	for i in range(skill_cd.size()):
		skill_cd[i]=maxi(0,skill_cd[i]-1)
	shield_turns=maxi(0,shield_turns-1)
	if shield_turns==0:
		shield_fraction=0.0
	last={"damage":damage,"heal":heal,"received":received,"attacks":attacks,"member_hits":member_hits,"leader_multipliers":leader_multipliers,"enemy_skill":enemy_skill_pending,"newly_enraged":newly_enraged}
	return last
