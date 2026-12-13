extends RefCounted
const Artifact=preload("res://scripts/artifact.gd")
var artifact: Dictionary={}
var artifact_energy=0
var artifact_used=false
var artifact_shield=false
const Growth=preload("res://scripts/growth.gd")
const Resonance=preload("res://scripts/resonance.gd")
const CardProfile=preload("res://scripts/profile.gd")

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
const Law=preload("res://scripts/law.gd")
const Board=preload("res://scripts/board.gd")
var enemies: Array[Dictionary]=[]
var target_index=0
var pending_skills: Array[Dictionary]=[]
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
var energy: Array[int]=[]
var shield_turns=0
var shield_fraction=0.0
var buffs: Array[Dictionary]=[]
var leader_index=0
# Consecutive completed turns that clear a given orb color; reset with each run.
var match_streaks: Array[int]=[0,0,0,0,0,0]
# The selected leader is set before combat; all other leader skills are inactive.
var leader_enabled=true
var leader_charge=0
var charge_burst=false
var encounter_started=false
var resonance_id=""
var resonance_event=""
var resonance_cast_used=false
var resonance_effects: Array=[]
var turn_data: Dictionary={}
var casts_this_turn=0
var growth_ward_used=false
var growth_spent: Array=[]
var growth_barrier=0
var run_turns=0
var run_max_combo=0
var phase_event=""
var phase_changed=false
var law_prepared_turn=-1
const ORBS=["water","fire","wood","light","dark","heal"]

func setup(cards: Array, team_ids: Array=STARTERS, stages: Array=ENCOUNTERS, growth: Dictionary={}, skill_levels: Dictionary={}, selected_resonance: String="", selected_artifact: Dictionary={}) -> void:
	artifact=selected_artifact.duplicate(true)
	encounters=stages.duplicate(true) if not stages.is_empty() else ENCOUNTERS.duplicate(true)
	team.clear()
	leader_index=0
	for id in team_ids:
		for card in cards:
			if card.id==id:
				var stats: Dictionary=CardProfile.card_stats(card,growth.get(id,{}))
				team.append({"id":id,"element":ELEMENTS.find(card.element),"attack":int(stats.attack),"hp":int(stats.hp),"recovery":int(stats.recovery),"race":str(card.get("race","")),"name":str(card.name),"skill":card.get("active_skill",{}).duplicate(true),"skill_level":int(skill_levels.get(id,1)),"leader":card.get("leader_skill",{}),"passive":card.get("passive_skill",{}),"level":int(growth.get(id,{}).get("level",1)),"evolved":bool(growth.get(id,{}).get("evolved",false))})
				break
	for member in team:
		var state: Dictionary=growth.get(member.id,{})
		member.ascension=int(state.get("ascension",0))
		member.asc_ability=Growth.ability(member.id,state)
		member.potential_branch=Growth.branch(member.id,state)
		member.skill.effects=Growth.effects(member.id,state,member.skill.get("effects",[]))
		member.skill.cooldown_turns=CardProfile.skill_cooldown(int(member.skill.cooldown_turns),int(member.skill_level))
	# Gentle scaling only after enhancement; level-one and custom tests keep the original curve.
	var level_total=0
	for member in team:
		level_total+=maxi(0,int(member.level)-1)
	var levels=float(level_total)/maxi(1,team.size())
	for encounter in encounters:
		if encounter.get("fixed_stats",false):
			continue
		encounter.hp=roundi(int(encounter.hp)*minf(2.5,1.0+levels*0.025))
		encounter.attack=roundi(int(encounter.attack)*minf(1.8,1.0+levels*0.012))
		for ally in encounter.get("allies",[]):
			ally.hp=roundi(int(ally.hp)*minf(2.5,1.0+levels*0.025))
			ally.attack=roundi(int(ally.attack)*minf(1.8,1.0+levels*0.012))
	resonance_id=selected_resonance if Resonance.eligible(selected_resonance,team) else ""
	resonance_effects=Resonance.effects(resonance_id,team)
	reset()

func leader_effects() -> Array:
	if not leader_enabled or leader_index<0 or leader_index>=team.size():
		return []
	var skill: Dictionary=team[leader_index].leader
	return skill.get("effects",[])

func _matches_target(effect: Dictionary, member: Dictionary) -> bool:
	var target=effect.get("target","team")
	if target is String and target=="team":
		return true
	if target is Dictionary:
		if target.has("ids"):
			return member.id in target.ids
		if target.has("element"):
			return member.element==ELEMENTS.find(target.element)
		if target.has("race"):
			return member.get("race","")==target.race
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
		var recovery_multiplier=_stat_multiplier("recovery_multiplier",member)
		for effect in member.passive.get("effects",[]):
			if effect.type=="passive_recovery":
				recovery_multiplier*=float(effect.multiplier)
		recovery+=roundi(member.recovery*recovery_multiplier)

	for effect in resonance_effects:
		if effect.type=="hp":
			max_hp=roundi(max_hp*float(effect.multiplier))

func set_leader(index: int) -> bool:
	if not leader_enabled or encounter_started or outcome!="active" or index<0 or index>=team.size():
		return false
	leader_index=index
	_recalculate_stats()
	hp=max_hp
	return true

func _condition_met(condition: Dictionary, matched: Array[int], combos: int, pattern: Dictionary={}) -> bool:
	if condition.has("below_hp_fraction") and hp>=max_hp*float(condition.below_hp_fraction):
		return false
	# Natural groups are measured from actual cleared orbs (including cascades),
	# never from virtual extra-combo buffs.
	if condition.has("min_natural_combo") and int(pattern.get("natural_combo",0))<int(condition.min_natural_combo):
		return false
	for key in ["min_groups","min_enhanced"]:
		if condition.has(key):
			var counts: Array=pattern.get(key,[])
			for element in condition[key]:
				var typ=ORBS.find(element)
				if typ<0 or typ>=counts.size() or int(counts[typ])<int(condition[key][element]):
					return false
	if condition.has("all_team_race"):
		if team.size()!=6 or not team.all(func(member): return member.race==condition.all_team_race):
			return false
	if condition.has("min_team_elements"):
		for element in condition.min_team_elements:
			var typ=ELEMENTS.find(element)
			var count=team.filter(func(member): return member.element==typ).size()
			if typ<0 or count<int(condition.min_team_elements[element]):
				return false
	if condition.has("min_match_streak"):
		for element in condition.min_match_streak:
			var typ=ORBS.find(element)
			if typ<0 or matched[typ]<=0 or match_streaks[typ]<int(condition.min_match_streak[element]):
				return false
	if condition.has("min_distinct_matched_elements"):
		var distinct=0
		for typ in range(5):
			if matched[typ]>0:
				distinct+=1
		if distinct<int(condition.min_distinct_matched_elements):
			return false
	if condition.has("enemy_elements") and not ELEMENTS[int(enemy.element)] in condition.enemy_elements:
		return false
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

# Norse rune blessing adds power only for truly cleared enhanced orbs.
func _rune_power_bonus(typ: int) -> float:
	var bonus=0.0
	for effect in leader_effects():
		if effect.type=="leader_rune_power" and ELEMENTS.find(effect.element)==typ:
			bonus=maxf(bonus,clampf(float(effect.bonus),0.0,0.3))
	return bonus

func leader_streak_progress() -> Dictionary:
	for effect in leader_effects():
		if effect.type=="leader_charge":
			return {"type":ORBS.find(effect.element),"current":int(effect.needed) if charge_burst else leader_charge,"needed":int(effect.needed)}
		var requirements: Dictionary=effect.get("condition",{}).get("min_match_streak",{})
		for element in requirements:
			var typ=ORBS.find(element)
			if typ>=0:
				return {"type":typ,"current":mini(match_streaks[typ],int(requirements[element])),"needed":int(requirements[element])}
	return {}

func attack_multiplier(member: Dictionary, matched: Array[int], combos: int, pattern: Dictionary={}) -> float:
	var value=_stat_multiplier("attack_multiplier",member)
	for effect in leader_effects():
		if effect.type=="conditional_attack_multiplier" and _matches_target(effect,member) and _condition_met(effect.get("condition",{}),matched,combos,pattern):
			value*=float(effect.multiplier)
		if effect.type=="leader_charge" and charge_burst and member.element==ELEMENTS.find(effect.element):
			value*=float(effect.multiplier)
	return value

func _save_target() -> void:
	if not enemies.is_empty():
		enemies[target_index]={"data":enemy,"hp":enemy_hp,"cd":cooldown,"enraged":enraged}

func _use_target(index: int) -> void:
	target_index=index
	var state: Dictionary=enemies[index]
	enemy=state.data
	enemy_hp=int(state.hp)
	cooldown=int(state.cd)
	enraged=bool(state.enraged)

func select_target(index: int) -> bool:
	if outcome!="active" or index<0 or index>=enemies.size():
		return false
	_save_target()
	if enemies[index].hp<=0:
		return false
	_use_target(index)
	return true

func enemy_states() -> Array:
	_save_target()
	return enemies.duplicate(true)

func _next_live() -> bool:
	_save_target()
	if enemy_hp>0:
		return true
	for i in range(enemies.size()):
		if enemies[i].hp>0:
			_use_target(i)
			return true
	return false

func _load_floor(index: int) -> void:
	floor_index=index
	enemies.clear()
	var units=[encounters[index]]
	units.append_array(encounters[index].get("allies",[]))
	for unit in units:
		var data: Dictionary=unit.duplicate(true)
		data.erase("allies")
		if data.get("law",false) or data.get("guards",[]).any(func(g):return g.type=="alternate"): data.law_turn=0
		data.valid_turns=0
		if data.has("phases"):
			data.phase_total=data.phases.size()+1
			data.phase_index=1
		enemies.append({"data":data,"hp":int(data.hp),"cd":int(data.period),"enraged":false})
	_use_target(0)
	casts_this_turn=0
	phase_event=""
	pending_skills.clear()
	enemy_skill_pending=false
	buffs=buffs.filter(func(buff): return not buff.type in ["enemy_defense_reduction","armor_break"])

# Independent health bars. The triggering attack cannot spill into a later bar.
# Further damage in the same turn is blocked until the new phase has acted.
func _apply_damage(amount: int) -> int:
	if enemy.get("phase_locked",false) or amount<=0:
		return 0
	var before=enemy_hp
	var threshold=0
	if not enemy.get("phases",[]).is_empty() and enemy.get("half_transition",false):
		threshold=ceili(int(enemy.hp)*0.5)
	enemy_hp=maxi(threshold,enemy_hp-amount)
	if enemy_hp<=threshold and not enemy.get("phases",[]).is_empty():
		var next: Dictionary=enemy.phases.pop_front()
		enemy.phase_index=int(enemy.get("phase_index",1))+1
		enemy.half_transition=false
		for key in next:
			enemy[key]=next[key]
		enemy_hp=int(enemy.hp)
		cooldown=int(enemy.period)
		enraged=bool(enemy.get("phase_rage",false))
		enemy.phase_locked=true
		if enemy.has("law_turn"): enemy.law_turn=0
		phase_changed=true
		phase_event="%s · 第%d階段" % [enemy.name,enemy.phase_index]
		return before-threshold
	return before-enemy_hp

static func summarize_turn(groups: Array, casts: int=0) -> Dictionary:
	var data={"first_combo":0,"cascade_combo":0,"natural_combo":0,"extra_combo":0,"matched":[0,0,0,0,0,0],"first_matched":[0,0,0,0,0,0],"enhanced":[0,0,0,0,0,0],"casts":casts}
	for g in groups:
		var t=int(g.type)
		var n=int(g.size)
		if t<0 or t>=6 or n<3: continue
		data.natural_combo+=1
		data.matched[t]+=n
		data.enhanced[t]+=clampi(int(g.get("enhanced",0)),0,n)
		if int(g.get("wave",0))==0:
			data.first_combo+=1
			data.first_matched[t]+=n
		else:
			data.cascade_combo+=1
	Law.record(data,groups)
	return data

func _adventure_shield(source: String, data: Dictionary={}, damage_element: int=-1) -> float:
	if enemy.get("phase_locked",false):
		return 0.0
	var factor=1.0
	for guard in Law.guards(enemy):
		var reduction=clampf(float(guard.get("reduction",0.20)),0.05,1.0)
		var ok=false
		match str(guard.type):
			"direct_resist": ok=source!="active"
			"damage_element": ok=damage_element==int(guard.value)
			_: ok=source!="active" and not data.is_empty() and Law.met(guard,data)
		if not ok: factor=minf(factor,reduction)
	return factor

func _defended_damage(amount: int, source: String, data: Dictionary={}, damage_element: int=-1) -> int:
	if amount<=0: return 0
	var reduced=roundi(amount*_adventure_shield(source,data,damage_element))
	if reduced<=0: return 0
	var armor_fraction=0.0
	for buff in buffs:
		if buff.type=="armor_break": armor_fraction=maxf(armor_fraction,float(buff.fraction))
	return maxi(1,reduced-roundi(float(enemy.get("defense",0))*(1.0-clampf(armor_fraction,0,1))))

func _entry_interference() -> void:
	var increase=0
	for state in enemies:
		increase=maxi(increase,int(state.data.get("entry_cd",0)))
	for i in range(skill_cd.size()):
		skill_cd[i]+=increase

func active_limit() -> int:
	var limit=999
	for state in enemy_states():
		var cap=int(state.data.get("skill_limit",0))
		if state.hp>0 and cap>0: limit=mini(limit,cap)
	return limit

func run_result() -> Dictionary:
	return {"won":outcome=="won","turns":run_turns,"hp_fraction":float(hp)/maxi(1,max_hp),"max_combo":run_max_combo}

func _phase_check() -> bool:
	if enemy_hp<=0 or enemy_hp*2>int(enemy.hp):
		return false
	if enemy.has("phase_art") and not enemy.get("phase_two",false):
		enemy.phase_two=true
		enemy.art=enemy.phase_art
		enemy.element_guard=int(enemy.get("phase_element",enemy.element))
		enemy.attack=roundi(enemy.attack*1.25)
		return true
	if enemy.skill=="enrage" and not enraged:
		enraged=true
		return true
	return false

func _shield_multiplier(typ: int, combos: int, direct: bool=false,natural_combo: int=-1, natural_element: bool=true) -> float:
	if enemy.has("element_guard") and (typ!=int(enemy.element_guard) or not natural_element):
		return 0.25
	if enemy.has("natural_guard") and (direct or natural_combo<int(enemy.natural_guard)):
		return 0.25
	if not direct and enemy.skill=="combo_guard" and combos<4:
		return 0.25
	return 1.0

# Penetration restores a fraction of damage that the existing shield blocked.
# A partial pierce cannot exceed full unshielded damage; overlapping buffs use max.
func _pierced_shield(base: float, fraction: float) -> float:
	return base+(1.0-base)*clampf(fraction,0.0,0.8)

func _normal_shield_multiplier(typ: int, combos: int, member: Dictionary,natural_combo: int=-1,natural_element: bool=true) -> float:
	var fraction=0.0
	for buff in buffs:
		if buff.type=="guard_pierce" and _matches_target(buff,member):
			fraction=maxf(fraction,float(buff.fraction))
	return _pierced_shield(_shield_multiplier(typ,combos,false,natural_combo,natural_element),fraction)

func prepare_law_turn(board,matched: bool) -> void:
	if enemy.get("law",false) and law_prepared_turn!=run_turns:
		Law.prepare(self,board,false,matched)
		law_prepared_turn=run_turns

func entry_marks(board) -> void:
	Law.prepare(self,board,true,false)
	law_prepared_turn=run_turns
	for guard in Law.guards(enemy):
		if guard.type=="first_turn" and guard.condition.type=="first" and int(guard.condition.value)>=7:
			var variants=JSON.parse_string(FileAccess.get_file_as_string("res://data/first_turn_puzzles.json"))[str(int(guard.condition.value))]
			var puzzle: Dictionary=variants[board.rng.randi_range(0,variants.size()-1)]
			board.cells.assign(puzzle.cells)
			board.law_route.assign(puzzle.route)
			board.law_notice="首回合試煉 · 可查看拖曳路線"
	var mark=int(encounters[floor_index].get("entry_mark",0))
	if mark>0:
		board.add_marks(mark,3)
	# First-turn challenge routes must remain physically draggable. Relocate
	# frozen cells off the provided route instead of removing their hazard.
	if not enemy.get("law",false) and not board.law_route.is_empty():
		var blocked: Array=range(30).filter(func(i): return i in board.law_route and board.mark_at(i)==Board.Mark.FROZEN)
		var available=range(30).filter(func(i):return not i in board.law_route and board.mark_at(i)==Board.Mark.NORMAL)
		for i in blocked:
			board.set_mark(i,Board.Mark.NORMAL)
			if not available.is_empty():
				var target: int=available.pop_at(board.rng.randi_range(0,available.size()-1))
				board.set_mark(target,Board.Mark.FROZEN)
	if encounters[floor_index].get("entry_enhanced",false):
		board.add_marks(Board.Mark.ENHANCED,4)
	for guard in Law.guards(enemy):
		if guard.type=="enhanced_element":
			var available=range(30).filter(func(i):return board.cells[i]==int(guard.element) and board.mark_at(i) in [Board.Mark.NORMAL,Board.Mark.ENHANCED])
			for i in available.slice(0,3): board.set_mark(i,Board.Mark.ENHANCED)

func phase_entry_marks(board) -> void:
	if enemy.get("law",false):
		Law.prepare(self,board,true,false,true)
		law_prepared_turn=run_turns
	for state in enemies:
		var data: Dictionary=state.data
		if state.hp>0 and data.get("phase_index",1)>1:
			var mark=int(data.get("entry_mark",0))
			if mark>0: board.add_marks(mark,3)
			if data.get("entry_enhanced",false): board.add_marks(Board.Mark.ENHANCED,4)

func advance_floor() -> bool:
	if outcome!="floor_clear" or floor_index+1>=encounters.size():
		return false
	_load_floor(floor_index+1)
	_entry_interference()
	resonance_event=""
	_resonance_entry()
	outcome="active"
	return true

# An enemy conversion is applied once, after the counterattack has been animated.
func apply_enemy_skill(board) -> Array[int]:
	var changed: Array[int]=[]
	if not enemy_skill_pending:
		return changed
	enemy_skill_pending=false
	if outcome!="active":
		pending_skills.clear()
		return changed
	for spec in pending_skills:
		var candidates: Array[int]=[]
		if spec.skill in ["corrupt","shift"]:
			for i in range(board.cells.size()):
				if board.cells[i]==5 and board.can_convert(i):
					candidates.append(i)
			for j in range(mini(5 if spec.skill=="shift" else 3,candidates.size())):
				var cell: int=candidates.pop_at(board.rng.randi_range(0,candidates.size()-1))
				board.cells[cell]=int(spec.element)
				changed.append(cell)
		if spec.get("hazard",0)>0:
			changed.append_array(board.add_marks(int(spec.hazard),2))
	pending_skills.clear()
	return changed

func reset() -> void:
	artifact_energy=0
	artifact_used=false
	artifact_shield=false
	_recalculate_stats()
	encounter_started=false
	hp=max_hp
	_load_floor(0)
	outcome="active"
	last={}
	skill_cd.clear()
	energy.clear()
	run_turns=0
	run_max_combo=0
	turn_data={}
	phase_changed=false
	for card in team:
		skill_cd.append(int(card.skill.cooldown_turns))
		energy.append(0)
	growth_ward_used=false
	growth_spent.clear()
	growth_barrier=0
	shield_turns=0
	shield_fraction=0.0
	buffs.clear()
	match_streaks.fill(0)
	leader_charge=0
	charge_burst=false
	resonance_cast_used=false
	resonance_event=""
	_entry_interference()
	for i in range(team.size()):
		if team[i].get("asc_ability","")=="cooldown":
			skill_cd[i]=maxi(0,skill_cd[i]-1)
			growth_spent.append("cd:"+team[i].id)
	_resonance_entry()

func energy_effect(index: int) -> Dictionary:
	for effect in team[index].passive.get("effects",[]):
		if effect.type=="passive_energy":
			return effect
	return {}

func _charge_energy(index: int) -> void:
	var effect=energy_effect(index)
	if not effect.is_empty():
		energy[index]=mini(int(effect.cap),energy[index]+1)

func _resonance_feedback(message: String) -> void:
	var label=str(Resonance.get_rule(resonance_id).get("name",""))
	resonance_event=label+" · "+message

func _resonance_entry() -> void:
	for effect in resonance_effects:
		if effect.type=="entry_recharge":
			var reduced=0
			for i in range(skill_cd.size()):
				var before=skill_cd[i]
				skill_cd[i]=maxi(0,before-int(effect.amount))
				reduced+=before-skill_cd[i]
			if reduced>0:
				_resonance_feedback("冷卻 -%d" % reduced)
		elif effect.type=="hp" and floor_index==0:
			_resonance_feedback("最大生命 +20%")

func _resonance_cast(index: int) -> void:
	resonance_event=""
	if resonance_cast_used:
		return
	for effect in resonance_effects:
		if effect.type=="first_cast_energy":
			resonance_cast_used=true
			var gained=0
			for i in range(team.size()):
				if team[i].race==effect.race:
					var before=energy[i]
					for j in range(int(effect.amount)):
						_charge_energy(i)
					gained+=energy[i]-before
			_resonance_feedback("蓄能 +%d" % gained)
		elif effect.type=="first_pair_recharge" and team[index].id in effect.ids:
			resonance_cast_used=true
			for i in range(team.size()):
				if i!=index and team[i].id in effect.ids:
					var before=skill_cd[i]
					skill_cd[i]=maxi(0,before-int(effect.amount))
					_resonance_feedback("冷卻 -%d" % (before-skill_cd[i]))

# Virtual powers are derived once from immutable natural powers; no cascaded echo.
static func echo_powers(raw: Array[float], effects: Array) -> Array[float]:
	var result: Array[float]=raw.duplicate()
	var ratios={}
	for effect in effects:
		if effect.type!="leader_orb_echo":
			continue
		var source=ORBS.find(effect.get("source_orb",""))
		var target=ORBS.find(effect.get("target_orb",effect.get("element","")))
		if source<0 or target<0 or source==target:
			continue
		var key=Vector2i(source,target)
		ratios[key]=maxf(float(ratios.get(key,0.0)),float(effect.get("fraction",0.0)))
	for key in ratios:
		result[key.y]+=raw[key.x]*ratios[key]
	return result

func move_limit() -> float:
	var limit=5.0
	for effect in leader_effects():
		if effect.type=="leader_time":
			limit+=float(effect.seconds)
	for member in team:
		for effect in member.passive.get("effects",[]):
			if effect.type=="passive_time":
				limit+=float(effect.seconds)
	for buff in buffs:
		if buff.type=="extend_move_time":
			limit+=float(buff.seconds)
	return limit

# Greek oracle: only new drops are weighted; existing cells, hazards and
# starting boards are untouched. A hard two/three-wave budget limits cascades.
func skyfall_weights(wave: int, groups: Array) -> Array[float]:
	var weights: Array[float]=[1.0,1.0,1.0,1.0,1.0,1.0]
	var changed=false
	for effect in leader_effects():
		if effect.type!="leader_skyfall" or wave<1 or wave>int(effect.waves):
			continue
		var typ=ORBS.find(effect.element)
		if typ>=0 and groups.any(func(g): return int(g.type)==typ and int(g.size)>=3):
			weights[typ]=minf(4.0,weights[typ]*float(effect.weight))
			changed=true
	for buff in buffs:
		if buff.type!="skyfall_buff" or wave<1 or wave>int(buff.waves):
			continue
		var typ=ORBS.find(buff.element)
		if typ>=0:
			weights[typ]=minf(4.0,weights[typ]*float(buff.weight))
			changed=true
	# Godot 4.4.1 does not infer a typed empty array in a ternary.
	if not changed:
		weights.clear()
	return weights

func _vulnerability() -> float:
	var value=1.0
	for buff in buffs:
		if buff.type=="enemy_defense_reduction":
			value*=1.0+float(buff.fraction)
	return value

# Each effect must have a useful target before cooldown is spent.
func skill_reason(index: int, board) -> String:
	if outcome!="active" or index<0 or index>=team.size():
		return "不可使用"
	if casts_this_turn>=active_limit():
		return "本回合技能次數已滿"
	if skill_cd[index]>0:
		return "冷卻中"
	if team[index].skill.get("once_per_turn",false) and buffs.any(func(b): return b.type=="new_cast_lock" and int(b.source)==index):
		return "本回合已使用"
	var effects: Array=team[index].skill.get("effects",[])
	var reason="無技能"
	var useful=false
	for effect in effects:
		match effect.type:
			"convert_orbs":
				var from=ORBS.find(effect.from)
				var to=ORBS.find(effect.to)
				if from<0 or to<0 or from==to or not range(board.cells.size()).any(func(i): return board.cells[i]==from and board.can_convert(i)):
					reason="無對應符石"
				else:
					useful=true
			"create_orbs":
				var typ=ORBS.find(effect.element)
				if typ>=0 and range(board.cells.size()).any(func(i): return board.cells[i]!=typ and board.can_convert(i)):
					useful=true
				else:
					reason="無對應符石"
			"heal":
				if hp>=max_hp:
					reason="生命已滿"
				else:
					useful=true
			"damage_reduction":
				if shield_turns>0:
					reason="屏障使用中"
				else:
					useful=true
			"recharge_allies":
				for i in range(skill_cd.size()):
					if i!=index and skill_cd[i]>0:
						useful=true
			"cleanse_marks":
				if range(board.cells.size()).any(func(i): return effect.get("marks",[Board.Mark.LOCKED,Board.Mark.FROZEN,Board.Mark.BURNING]).any(func(mark): return int(mark)==board.mark_at(i))):
					useful=true
				else:
					reason="無異常符石"
			"enhance_orbs":
				var typ=ORBS.find(effect.element)
				if range(board.cells.size()).any(func(i): return board.cells[i]==typ and board.mark_at(i)==Board.Mark.NORMAL):
					useful=true
				else:
					reason="無可強化符石"
			"pattern_board":
				if effect.layout.size()==board.cells.size() and range(board.cells.size()).any(func(i): return board.can_convert(i) and board.cells[i]!=ORBS.find(effect.layout[i])):
					useful=true
			"sacrifice_hp":
				if hp<=1: return "生命不足"
				useful=true
			"blood_pact":
				if hp>maxi(1,roundi(max_hp*float(effect.fraction))):
					useful=true
			"enemy_delay":
				if not effect.get("limited",false) or _can_limited_delay(): useful=true
			"direct_damage","recovery_buff","attack_buff","extend_move_time","extra_combo","extra_attack","enemy_defense_reduction","skyfall_buff","guard_pierce","regen","armor_break":
				useful=true
			_:
				return "尚未開放"
	return "" if useful else reason

func cast_skill(index: int, board) -> Dictionary:
	if not skill_reason(index,board).is_empty():
		return {}
	casts_this_turn+=1
	phase_changed=false
	phase_event=""
	var skill: Dictionary=team[index].skill
	if skill.get("once_per_turn",false):
		buffs.append({"type":"new_cast_lock","turns":1,"source":index})
	var result={"changed":[],"heal":0,"shield":0,"damage":0,"target":target_index,"sacrifice":0}
	for effect in skill.effects:
		_apply_player_effect(effect,board,result,index)
	if team[index].get("asc_ability","")=="orb" and not result.changed.is_empty() and skill.effects.any(func(e): return e.type in ["convert_orbs","create_orbs","enhance_orbs","pattern_board"]):
		var enhanced=0
		for cell in range(board.cells.size()):
			if board.cells[cell]==team[index].element and board.mark_at(cell)==Board.Mark.NORMAL:
				board.set_mark(cell,Board.Mark.ENHANCED)
				if not cell in result.changed: result.changed.append(cell)
				enhanced+=1
				if enhanced==2: break
	if team[index].get("potential_branch",{}).get("type","")=="barrier":
		growth_barrier=maxi(growth_barrier,roundi(max_hp*0.1))
	encounter_started=true
	skill_cd[index]=int(skill.cooldown_turns)
	_charge_energy(index)
	_resonance_cast(index)
	result["resonance_event"]=resonance_event
	result["phase_event"]=phase_event
	if not _next_live():
		outcome="won" if floor_index+1>=encounters.size() else "floor_clear"
	else:
		_phase_check()
	_save_target()
	return result

# Shared player effect executor: artifacts pass source -1 and never call
# character cast hooks or modify a character cooldown (except explicit recharge).
func _apply_player_effect(effect: Dictionary, board, result: Dictionary, index: int) -> void:
	match effect.type:
		"convert_orbs":
			var candidates: Array[int]=[]
			for i in range(board.cells.size()):
				if board.cells[i]==ORBS.find(effect.from) and board.can_convert(i):
					candidates.append(i)
			for j in range(mini(int(effect.count),candidates.size())):
				var cell: int=candidates.pop_at(board.rng.randi_range(0,candidates.size()-1))
				board.cells[cell]=ORBS.find(effect.to)
				result.changed.append(cell)
		"create_orbs":
			var typ=ORBS.find(effect.element)
			var choices: Array[int]=[]
			for i in range(board.cells.size()):
				if board.cells[i]!=typ and board.can_convert(i):
					choices.append(i)
			for j in range(mini(int(effect.count),choices.size())):
				var cell: int=choices.pop_at(board.rng.randi_range(0,choices.size()-1))
				board.cells[cell]=typ
				result.changed.append(cell)
		"cleanse_marks","enhance_orbs":
			var choices: Array[int]=[]
			for i in range(board.cells.size()):
				if effect.type=="cleanse_marks" and effect.get("marks",[Board.Mark.LOCKED,Board.Mark.FROZEN,Board.Mark.BURNING]).any(func(mark): return int(mark)==board.mark_at(i)):
					choices.append(i)
				elif effect.type=="enhance_orbs" and (not effect.has("element") or board.cells[i]==ORBS.find(effect.element)) and board.cells[i]>=0 and board.mark_at(i)==Board.Mark.NORMAL:
					choices.append(i)
			for j in range(mini(int(effect.count),choices.size())):
				var cell: int=choices.pop_at(board.rng.randi_range(0,choices.size()-1))
				board.set_mark(cell,Board.Mark.NORMAL if effect.type=="cleanse_marks" else Board.Mark.ENHANCED)
				if not cell in result.changed:
					result.changed.append(cell)
		"pattern_board":
			if effect.layout.size()==board.cells.size():
				for cell in range(board.cells.size()):
					var typ=ORBS.find(effect.layout[cell])
					if typ>=0 and board.can_convert(cell) and board.cells[cell]!=typ:
						board.cells[cell]=typ
						result.changed.append(cell)
		"sacrifice_hp":
			var cost=mini(hp-1,maxi(1,roundi(hp*clampf(float(effect.fraction),0.0,1.0))))
			hp-=cost
			result.sacrifice+=cost
		"blood_pact":
			var new_hp=mini(hp,maxi(1,int(floor(max_hp*float(effect.fraction)))))
			result.sacrifice+=hp-new_hp
			hp=new_hp
		"heal":
			var gain=mini(max_hp-hp,roundi(max_hp*float(effect.fraction)))
			hp+=gain
			result.heal+=gain
		"damage_reduction":
			if shield_turns==0:
				shield_fraction=clampf(float(effect.fraction),0,1)
				shield_turns=int(effect.turns)
				result.shield=shield_turns
				artifact_shield=index<0
		"enemy_delay":
			if effect.get("limited",false):
				if _can_limited_delay():
					cooldown+=int(effect.turns)
					buffs.append({"type":"new_delay_lock","turns":3,"source":index})
				return
			if effect.get("all_enemies",false):
				_save_target()
				var saved_target=target_index
				for i in range(enemies.size()):
					_use_target(i)
					if _artifact_delay_target(enemies[i]): cooldown+=int(effect.turns)
					_save_target()
				_use_target(saved_target)
			else:
				cooldown+=int(effect.turns)
		"shuffle_orbs":
			for cell in range(board.cells.size()):
				if board.cells[cell]>=0 and board.can_convert(cell):
					# Select a different type deterministically via the board RNG.
					board.cells[cell]=(board.cells[cell]+board.rng.randi_range(1,5))%6
					result.changed.append(cell)
		"direct_damage":
			var typ=ELEMENTS.find(effect.element)
			var shield=_pierced_shield(_shield_multiplier(typ,0,true),float(effect.get("pierce_fraction",0.0)))
			var hit=roundi(team[index].attack*float(effect.multiplier)*affinity(typ,int(enemy.element))*_vulnerability()*shield)
			if enemy.get("fixed_stats",false):
				hit=_apply_damage(_defended_damage(hit,"active",{},typ))
			else:
				enemy_hp=maxi(0,enemy_hp-hit)
			result.damage+=hit
		"recharge_allies":
			for i in range(skill_cd.size()):
				if i!=index:
					skill_cd[i]=maxi(0,skill_cd[i]-int(effect.amount))
		"recovery_buff","attack_buff","extend_move_time","extra_combo","extra_attack","enemy_defense_reduction","skyfall_buff","guard_pierce","regen","armor_break":
			var buff: Dictionary=effect.duplicate(true)
			buff.source=index
			buffs.append(buff)

func _can_limited_delay() -> bool:
	return enemy_hp>0 and not enemy.get("delay_immune",false) and not enemy.get("control_immune",false) and not enemy.get("phase_locked",false) and not buffs.any(func(b): return b.type=="new_delay_lock")

func _artifact_delay_target(state: Dictionary) -> bool:
	return int(state.hp)>0 and not state.data.get("delay_immune",false) and not state.data.get("control_immune",false) and not state.data.get("phase_locked",false)

func artifact_reason(board) -> String:
	if artifact.is_empty() or outcome!="active" or not board.is_full(): return "不可使用"
	if artifact_used: return "本回合已使用"
	if casts_this_turn>=active_limit(): return "本回合技能次數已滿"
	if artifact_energy<int(artifact.cost): return "能量不足"
	for effect in artifact.effects:
		match str(effect.type):
			"create_orbs":
				if range(board.cells.size()).any(func(i): return board.cells[i]!=ORBS.find(effect.element) and board.can_convert(i)): return ""
			"enhance_orbs":
				if range(board.cells.size()).any(func(i): return board.cells[i]>=0 and board.mark_at(i)==Board.Mark.NORMAL and (not effect.has("element") or board.cells[i]==ORBS.find(effect.element))): return ""
			"cleanse_marks":
				if range(board.cells.size()).any(func(i): return effect.marks.any(func(mark): return int(mark)==board.mark_at(i))): return ""
			"heal":
				if hp<max_hp: return ""
			"regen":
				if not buffs.any(func(buff): return buff.type=="regen" and float(buff.fraction)>=float(effect.fraction) and int(buff.turns)>=int(effect.turns)): return ""
			"attack_buff":
				if team.any(func(m): return _matches_target(effect,m)): return ""
			"damage_reduction":
				if shield_turns==0: return ""
			"enemy_delay":
				if enemy_states().any(func(state): return _artifact_delay_target(state)): return ""
			"recharge_allies":
				if skill_cd.any(func(cd): return cd>0): return ""
			"shuffle_orbs":
				if range(board.cells.size()).any(func(i): return board.can_convert(i)): return ""
	return "無合法目標或效果已存在"

func cast_artifact(board) -> Dictionary:
	if not artifact_reason(board).is_empty(): return {}
	var result={"changed":[],"heal":0,"shield":0,"damage":0,"sacrifice":0}
	for effect in artifact.effects:
		# A fire cleanse is still useful without a fire member; do not create
		# an irrelevant attack buff when the target set is empty.
		if effect.type=="attack_buff" and not team.any(func(m): return _matches_target(effect,m)): continue
		_apply_player_effect(effect,board,result,-1)
	artifact_energy-=int(artifact.cost)
	artifact_used=true
	casts_this_turn+=1
	encounter_started=true
	_save_target()
	return result

static func affinity(attacker: int, defender: int) -> float:
	if (attacker==0 and defender==1) or (attacker==1 and defender==2) or (attacker==2 and defender==0) or (attacker==3 and defender==4) or (attacker==4 and defender==3):
		return 1.5
	if (attacker==1 and defender==0) or (attacker==2 and defender==1) or (attacker==0 and defender==2):
		return 0.75
	return 1.0

static func combo_multiplier(effective: int) -> float:
	return 1.0+0.2*maxi(0,effective-1)

func combo_breakdown(groups: Array) -> Dictionary:
	var data=summarize_turn(groups,casts_this_turn)
	var matched: Array[int]=[]
	matched.assign(data.matched)
	var counts: Array[int]=[0,0,0,0,0,0]
	var enhanced: Array[int]=[]
	enhanced.assign(data.enhanced)
	for g in groups:
		var t=int(g.type)
		if t>=0 and t<6 and int(g.size)>=3: counts[t]+=1
	var natural=int(data.natural_combo)
	var pattern={"natural_combo":natural,"min_groups":counts,"min_enhanced":enhanced}
	var extra=0
	for effect in leader_effects():
		if effect.type=="leader_combo_bonus" and _condition_met(effect.condition,matched,natural,pattern):
			extra+=int(effect.amount)
	if natural>0:
		for buff in buffs:
			if buff.type=="extra_combo": extra+=int(buff.amount)
	return {"natural":natural,"first":int(data.first_combo),"extra":extra,"effective":natural+extra,"bonus_percent":roundi((combo_multiplier(natural+extra)-1.0)*100)}

func resolve(groups: Array,burn_damage: int=0) -> Dictionary:
	if outcome!="active":
		return {}
	encounter_started=true
	phase_changed=false
	phase_event=""
	run_turns+=1
	turn_data=summarize_turn(groups,casts_this_turn)
	run_max_combo=maxi(run_max_combo,int(turn_data.natural_combo))
	if not artifact.is_empty() and int(turn_data.natural_combo)>0:
		artifact_energy=mini(Artifact.CAP,artifact_energy+(2 if int(turn_data.natural_combo)>=5 else 1))
	var matched: Array[int]=[0,0,0,0,0,0]
	var valid_combos=0
	var group_counts: Array[int]=[0,0,0,0,0,0]
	var enhanced_counts: Array[int]=[0,0,0,0,0,0]
	var powers: Array[float]=[0.0,0.0,0.0,0.0,0.0,0.0]
	for g in groups:
		var typ: int=g.type
		var size: int=g.size
		if typ>=0 and typ<6 and size>=3:
			var enhanced=clampi(int(g.get("enhanced",0)),0,size)
			powers[typ]+=1.0+0.25*(size-3)+(0.15+_rune_power_bonus(typ))*enhanced
			matched[typ]+=size
			group_counts[typ]+=1
			enhanced_counts[typ]+=enhanced
			valid_combos+=1
	# Count only actual clears once per completed turn, not each cascade or cast.
	for typ in range(6):
		match_streaks[typ]=mini(99,match_streaks[typ]+1) if matched[typ]>0 else 0
	for i in range(team.size()):
		var own_type: int=team[i].element
		if own_type>=0 and matched[own_type]>0:
			_charge_energy(i)
	var race=Law.choose(self,turn_data)
	if race.code==1: skill_cd[race.index]=maxi(0,skill_cd[race.index]-1)
	if race.code==7: _charge_energy(race.index)
	var pattern={"natural_combo":valid_combos,"min_groups":group_counts,"min_enhanced":enhanced_counts}
	resonance_event=""
	var raw_powers: Array[float]=powers.duplicate()
	powers=echo_powers(raw_powers,leader_effects()+resonance_effects)
	for effect in resonance_effects:
		if effect.type=="leader_orb_echo" and raw_powers[ORBS.find(effect.source_orb)]>0:
			_resonance_feedback("符石兼具")
	var effective_combo=int(combo_breakdown(groups).effective)
	charge_burst=false
	for effect in leader_effects():
		match effect.type:
			"leader_charge":
				if matched[ORBS.find(effect.element)]>0:
					leader_charge+=1
					if leader_charge>=int(effect.needed):
						charge_burst=true
						leader_charge=0
				elif effect.get("consecutive",false):
					leader_charge=0
	turn_data.extra_combo=effective_combo-valid_combos
	var multiplier=combo_multiplier(effective_combo)
	turn_data.effective_combo=effective_combo
	var damage=0
	var hit_targets: Array[int]=[]
	var newly_enraged=false
	var multi=enemies.size()>1
	var new_stage=bool(encounters[floor_index].get("fixed_stats",false))
	var source_hits={"normal":0,"followup":0}
	var preferred_target=target_index
	var attacks: Array[int]=[0,0,0,0,0]
	var member_hits: Array[int]=[]
	var resonance_followup=0
	var resonance_guard=0
	var resonance_absorbed=0
	for effect in resonance_effects:
		if effect.type=="turn_guard" and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
			resonance_guard=roundi(max_hp*float(effect.fraction))
	var race_guard=roundi(max_hp*0.08) if race.code==4 else 0
	var race_remaining=maxi(0,race_guard-resonance_guard)
	var race_absorbed=0
	var race_followup=0
	var guard_remaining=resonance_guard
	var leader_multipliers: Array[float]=[]
	for member_index in range(team.size()):
		var card: Dictionary=team[member_index]
		var typ: int=card.element
		if typ>=0 and typ<5:
			var target_exists=_next_live() if multi or new_stage else true
			hit_targets.append(target_index)
			var bonus=attack_multiplier(card,matched,effective_combo,pattern)
			leader_multipliers.append(bonus)
			var active_bonus=1.0
			if race.code==2 and card.race=="god": active_bonus*=1.15
			if race.code==3 and card.race=="demon": active_bonus*=1.20
			for effect in card.passive.get("effects",[]):
				if effect.type=="passive_attack" and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
					active_bonus*=float(effect.multiplier)
			for buff in buffs:
				if buff.type=="attack_buff" and _matches_target(buff,card) and _condition_met(buff.get("condition",{}),matched,effective_combo,pattern):
					active_bonus*=float(buff.multiplier)
			for effect in resonance_effects:
				if effect.type=="attack" and powers[typ]>0 and _matches_target(effect,card) and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
					active_bonus*=float(effect.multiplier)
					_resonance_feedback("攻擊 +%d%%" % roundi((float(effect.multiplier)-1.0)*100))
			if card.get("asc_ability","")=="attack" and matched[typ]>0:
				active_bonus*=1.08
			var hit=roundi(card.attack*powers[typ]*multiplier*affinity(typ,int(enemy.element))*bonus*active_bonus*_vulnerability())
			var base_hit=hit
			for buff in buffs:
				if buff.type=="extra_attack" and buff.source==member_index and _condition_met(buff.get("condition",{}),matched,effective_combo,pattern):
					hit+=roundi(base_hit*float(buff.multiplier))*int(buff.hits)
			for effect in card.passive.get("effects",[]):
				if effect.type=="passive_followup" and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
					hit+=roundi(base_hit*float(effect.multiplier))*int(effect.hits)
				elif effect.type=="passive_energy" and target_exists and not enemy.get("phase_locked",false) and base_hit>0 and energy[member_index]>=int(effect.cap):
					hit+=roundi(base_hit*float(effect.multiplier))
					energy[member_index]=0
			var shield=_normal_shield_multiplier(typ,effective_combo,card,valid_combos,matched[typ]>0)
			var resonance_packet=0
			var branch_type=card.get("potential_branch",{}).get("type","")
			var follow_key="follow:"+card.id
			var extra_growth=0
			var effective=roundi(base_hit*shield)
			if new_stage: effective=_defended_damage(effective,"normal",turn_data,typ)
			if target_exists and not enemy.get("phase_locked",false) and effective>0 and matched[typ]>0:
				if branch_type=="followup" and not follow_key in growth_spent:
					extra_growth=roundi(base_hit*0.4)
				if branch_type=="heal_hit" and hp<=max_hp*0.5:
					hp=mini(max_hp,hp+roundi(max_hp*0.02))
			for effect in resonance_effects:
				if effect.type=="followup" and target_exists and not enemy.get("phase_locked",false) and roundi(base_hit*shield)>0 and _matches_target(effect,card) and group_counts[typ]>=int(effect.get("own_groups",0)) and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
					var extra=roundi(base_hit*float(effect.fraction))
					hit+=extra
					resonance_packet+=roundi(extra*shield)
					if not new_stage: resonance_followup+=roundi(extra*shield)
			hit=roundi(hit*shield) if target_exists else 0
			if new_stage and target_exists:
				# Separate packets: identical real-match eligibility, independent armor.
				var ordinary=roundi(base_hit*shield)
				var followup=maxi(0,hit-ordinary-resonance_packet)
				var ordinary_actual=_apply_damage(_defended_damage(ordinary,"normal",turn_data,typ))
				if race.code==5 and race.index==member_index and ordinary_actual>0:
					race_followup=_apply_damage(_defended_damage(roundi(base_hit*shield*0.20),"followup",turn_data,typ))
				if ordinary_actual>0 and extra_growth>0:
					followup+=roundi(extra_growth*shield)
					growth_spent.append(follow_key)
				var followup_actual=_apply_damage(_defended_damage(followup,"followup",turn_data,typ))
				source_hits.normal+=ordinary_actual
				var resonance_actual=_apply_damage(_defended_damage(resonance_packet,"followup",turn_data,typ))
				resonance_followup+=resonance_actual
				source_hits.followup+=followup_actual+resonance_actual+(race_followup if race.index==member_index else 0)
				hit=ordinary_actual+followup_actual+resonance_actual+(race_followup if race.index==member_index else 0)
				newly_enraged=_phase_check() or newly_enraged
			elif multi:
				if extra_growth>0:
					hit+=roundi(extra_growth*shield)
					growth_spent.append(follow_key)
				enemy_hp=maxi(0,enemy_hp-hit)
				newly_enraged=_phase_check() or newly_enraged
			elif not new_stage and extra_growth>0:
				hit+=roundi(extra_growth*shield)
				growth_spent.append(follow_key)
			attacks[typ]+=hit
			damage+=hit
			member_hits.append(hit)
		else:
			member_hits.append(0)
			hit_targets.append(target_index)
			leader_multipliers.append(1.0)
	var recovery_bonus=1.0
	for buff in buffs:
		if buff.type=="recovery_buff":
			recovery_bonus*=float(buff.multiplier)
	var personal_recovery=0.0
	if matched[5]>0:
		for member in team:
			if member.get("asc_ability","")=="recovery":
				var factor=_stat_multiplier("recovery_multiplier",member)
				for effect in member.passive.get("effects",[]):
					if effect.type=="passive_recovery": factor*=float(effect.multiplier)
				personal_recovery+=roundi(member.recovery*factor)*0.1
	var raw_heal=roundi((recovery+personal_recovery)*powers[5]*multiplier*recovery_bonus)
	var regen_fraction=0.0
	for buff in buffs:
		if buff.type=="regen": regen_fraction=maxf(regen_fraction,float(buff.fraction))
	raw_heal+=roundi(max_hp*clampf(regen_fraction,0,1))
	var heal=mini(max_hp-hp,raw_heal)
	var overguard=0
	for effect in leader_effects():
		if effect.type=="leader_overheal_guard":
			overguard=mini(maxi(0,raw_heal-heal),roundi(max_hp*float(effect.fraction)))
	var absorbed=0
	hp+=heal
	var race_heal=mini(max_hp-hp,roundi(max_hp*0.05)) if race.code==6 else 0
	hp+=race_heal
	var terrain_heal=mini(max_hp-hp,roundi(max_hp*0.03*mini(3,turn_data.stars.size())))
	hp+=terrain_heal
	var terrain_damage=mini(hp,roundi(max_hp*0.05*mini(2,turn_data.rifts.size())))
	hp-=terrain_damage
	heal+=race_heal+terrain_heal
	if not multi and not new_stage:
		enemy_hp=maxi(0,enemy_hp-damage)
		newly_enraged=_phase_check()
	_save_target()
	var burn_received=mini(hp,maxi(0,roundi(burn_damage*(1.0-shield_fraction)) if artifact_shield else burn_damage))
	var received=burn_received+terrain_damage
	hp-=burn_received
	var enemy_heal=0
	pending_skills.clear()
	enemy_skill_pending=false
	var counter_targets: Array[int]=[]
	var counter_hits: Array[Dictionary]=[]
	if hp<=0:
		outcome="lost"
	elif not _next_live():
		outcome="won" if floor_index+1>=encounters.size() else "floor_clear"
	else:
		for index in range(enemies.size()):
			_use_target(index)
			if enemy_hp<=0:
				continue
			cooldown-=1
			if cooldown<=0:
				counter_targets.append(index)
				var strength=float(enemy.attack)*(1.5 if enraged else 1.0)
				var guard_multiplier=1.0
				for effect in leader_effects():
					if effect.type=="leader_guard" and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
						guard_multiplier*=1.0-clampf(float(effect.fraction),0,0.9)
				for member in team:
					for effect in member.passive.get("effects",[]):
						if effect.type=="passive_guard" and _condition_met(effect.get("condition",{}),matched,effective_combo,pattern):
							guard_multiplier*=1.0-clampf(float(effect.fraction),0,0.9)
				var incoming=roundi(strength*(1.0-shield_fraction)*guard_multiplier)
				var blocked=mini(overguard,incoming)
				overguard-=blocked
				absorbed+=blocked
				var resonance_blocked=mini(guard_remaining,incoming-blocked)
				guard_remaining-=resonance_blocked
				resonance_absorbed+=resonance_blocked
				var ward=0
				var available=incoming-blocked-resonance_blocked
				var race_blocked=mini(race_remaining,available)
				race_remaining-=race_blocked
				race_absorbed+=race_blocked
				available-=race_blocked
				if available>0 and not growth_ward_used and team.any(func(m): return m.get("asc_ability","")=="ward"):
					ward=roundi(available*0.08)
					growth_ward_used=true
				var barrier_blocked=mini(growth_barrier,available-ward)
				growth_barrier-=barrier_blocked
				var hurt=mini(hp,available-ward-barrier_blocked)
				hp-=hurt
				received+=hurt
				counter_hits.append({"target":index,"damage":hurt})
				cooldown=int(enemy.period)
				if hp==0:
					outcome="lost"
				else:
					if enemy.skill in ["corrupt","shift"] or enemy.get("hazard",0)>0:
						pending_skills.append(enemy.duplicate(true))
						enemy_skill_pending=true
					if enemy.skill=="drain":
						var restored=mini(int(enemy.hp)-enemy_hp,roundi(float(enemy.hp)*0.08))
						enemy_hp+=restored
						enemy_heal+=restored
			_save_target()
			if outcome=="lost":
				break
		_use_target(preferred_target)
		_next_live()
	# Phase locks last through the triggering turn, not the next player action.
	_save_target()
	for state in enemies:
		if not state.data.get("phase_locked",false):
			if state.data.has("law_turn"): state.data.law_turn+=1
			if valid_combos>0: state.data.valid_turns=int(state.data.get("valid_turns",0))+1
		state.data.erase("phase_locked")
	_use_target(target_index)
	growth_barrier=0
	artifact_used=false
	casts_this_turn=0
	for i in range(skill_cd.size()):
		skill_cd[i]=maxi(0,skill_cd[i]-1)
	shield_turns=maxi(0,shield_turns-1)
	if shield_turns==0:
		shield_fraction=0.0
		artifact_shield=false
	for buff in buffs:
		buff.turns=int(buff.turns)-1
	buffs=buffs.filter(func(buff): return int(buff.turns)>0)
	if resonance_guard>0:
		_resonance_feedback("護盾 %d／吸收 %d" % [resonance_guard,resonance_absorbed])
	if resonance_followup>0:
		_resonance_feedback("追打 %d" % resonance_followup)
	last={"race_effect":race,"race_guard":race_guard,"race_absorbed":race_absorbed,"race_followup":race_followup,"race_heal":race_heal,"terrain_heal":terrain_heal,"terrain_damage":terrain_damage,"turn_data":turn_data.duplicate(true),"phase_event":phase_event,"source_hits":source_hits,"resonance_event":resonance_event,"resonance_absorbed":resonance_absorbed,"resonance_guard":resonance_guard,"resonance_followup":resonance_followup,"natural_combo":valid_combos,"natural_matched":matched,"overheal_absorbed":absorbed,"charge_burst":charge_burst,"effective_combo":effective_combo,"damage":damage,"heal":heal,"received":received,"attacks":attacks,"member_hits":member_hits,"leader_multipliers":leader_multipliers,"enemy_skill":enemy_skill_pending,"newly_enraged":newly_enraged,"enemy_heal":enemy_heal,"hit_targets":hit_targets,"counter_targets":counter_targets,"burn_damage":burn_received,"counter_hits":counter_hits}
	return last

func advance_challenge_floor(next_floor: Dictionary) -> bool:
	if outcome!="won": return false
	encounters=[next_floor.duplicate(true)]
	_load_floor(0)
	phase_changed=false
	_entry_interference()
	resonance_event=""
	_resonance_entry()
	outcome="active"
	return true
