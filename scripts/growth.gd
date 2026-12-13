extends RefCounted
const COSTS=[100,200,400,600]
const CLEARS=[3,6,10,15]
const LABELS={"attack":"實消自身屬性時個人攻擊 +8%","recovery":"消心珠時個人回復 +10%","orb":"成功轉珠或強化技能後強化2粒自身符石","ward":"首次有效敵攻減傷8%（全隊一次）","cooldown":"首次進場冷卻 -1；若已就緒首次施技冷卻 -1"}
static var data: Dictionary={}
static func rules() -> Dictionary:
	if data.is_empty(): data=JSON.parse_string(FileAccess.get_file_as_string("res://data/growth.json"))
	return data
static func ability(id: String, state: Dictionary) -> String:
	return str(rules().abilities.get(id,{}).get("type","")) if int(state.get("ascension",0))==4 else ""
static func branch(id: String, state: Dictionary) -> Dictionary:
	var n=int(state.get("branch",-1))
	if not state.get("potential",false) or n<0 or n>1: return {}
	return rules().branches.get(id,[{},{}])[n]
static func effects(id: String,state: Dictionary,base: Array) -> Array:
	var result=base.duplicate(true)
	var rule=branch(id,state)
	match rule.get("type",""):
		"modify":
			for e in result:
				if e.type==rule.effect:
					e[rule.key]=e[rule.key]+rule.value if rule.add else rule.value
					break
		"append": result.append(rule.effect.duplicate(true))
	return result
static func level_required(cap: int,stage: int) -> int:
	return ceili(cap*float(stage)/4.0)
